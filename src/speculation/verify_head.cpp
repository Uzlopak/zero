// The head of the verify trunk and the sampler after it.
#include "speculation/verify.hpp"
#include "runner/model_sampler.hpp"

namespace zero {
Status Qwen4ZeVerify::record_head(ZeBatch& batch) {
  batch.set_section("head");
  const uint32_t m=width, hidden=c_.hidden, streams=c_.hc_count, wide=hidden*streams, rank=c_.hc_rank;
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto f=[](float v) { return ZeArg::f32(v); };
  const auto add=[&](const char* kernel, std::array<uint32_t,3> grid, std::initializer_list<ZeArg> args,
                     bool wait=true) { return dispatch(batch,kernel,grid,args,wait); };
  ZERO_ASSIGN(norm,w_.plain("output_hc_norm.weight",GgufType::F32,1,wide));
  ZERO_ASSIGN(down,w_.q8("output_hc_down.weight",rank,wide));
  ZERO_ASSIGN(up,w_.q8_tiled("output_hc_up.weight",wide,rank));
  ZERO_ASSIGN(output,w_.packed("output.weight",GgufType::Q6_K,c_.vocab,hidden));
  // The best scores lie in the front of the partials, 8 bytes a row; clearing them runs beside the mixer.
  const auto choice=[&](uint32_t mode,bool wait) {
    return batch.add("head_choice",kernels_.at("head_choice").kernel,{1,m,1},{8,1,1},{buffer("vocab_partials"),picks_,u(mode)},wait);
  };
  ZERO_CHECK(choice(0,false));
  // The head mixer as one-token decoding runs it (no inject rows, a Q8_0 up matrix and a separate mix).
  ZERO_CHECK(batch.add("hc_norm",kernels_.at("hc_norm").kernel,{streams*m,1,1},{32,1,1},
      {buffer("residual"),*norm,buffer("normed"),u(hidden),f(c_.epsilon),u(streams)},false));
  ZERO_CHECK(add("hc_down_verify",{(rank+15)/16,1,1},{buffer("residual"),*norm,*down.words,*down.scales,buffer("low"),
      buffer("norms"),u(hidden),u(rank),u(rank),f(1.f/float(streams)),f(c_.epsilon),u(m)}));
  ZERO_CHECK(batch.add("hc_up",kernels_.at("dense_proj_q8_m8").kernel,{(wide+7)/8,1,1},{128,1,1},
      {buffer("low"),*up.words,*up.scales,buffer("gate"),u(rank),u(wide),u(m)}));
  ZERO_CHECK(add("hc_mix",{m*hidden/128,1,1},{buffer("normed"),buffer("gate"),buffer("mixed"),u(hidden),u(streams)}));
  ZERO_CHECK(batch.add("output",kernels_.at("dense_q6k_m8").kernel,{(c_.vocab+15)/16,1,1},{128,1,1},
      {buffer("mixed"),*output,buffer("vocab_logits"),u(hidden),u(c_.vocab),u(m),buffer("vocab_partials")}));
  // The head raised each row's best score itself, so the logits need no second read. Grid Y selects a row.
  ZERO_CHECK(choice(1,true));
  // With draws (the gate open), each row samples after its greedy choice with the passes one-token decoding
  // uses for nucleus sampling: the row's logits, its state after the choice, its partials, its draw and its
  // token. The rows run each pass side by side.
  const uint32_t chunks=(c_.vocab+kSampleChunk-1)/kSampleChunk;
  const auto pass=[&](uint32_t mode, uint32_t groups)->Status {
    return add("sample",{groups,m,1},{buffer("vocab_logits"),picks_,buffer("sample_partials"),params_,
        sampled_,u(c_.vocab),u(mode)});
  };
  batch.set_gate(&*sample_gate_);
  ZERO_CHECK(pass(0,1));
  for (int narrowing=0;narrowing<6;++narrowing) { ZERO_CHECK(pass(1,chunks)); ZERO_CHECK(pass(2,1)); }
  ZERO_CHECK(pass(3,chunks)); ZERO_CHECK(pass(4,1)); ZERO_CHECK(pass(5,1));
  batch.set_gate(nullptr);
  return {};
}
}
