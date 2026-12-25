#include "layers/head.hpp"
#include "layers/dense.hpp"

namespace zero {
Result<Qwen4ZeHead> Qwen4ZeHead::create(ZeContext& context, const std::string& directory) {
  ZERO_ASSIGN(embed,Qwen4ZeKernel::load(context,directory,"embed_q5k"));
  ZERO_ASSIGN(dense,Qwen4ZeKernel::load(context,directory,"dense_q6k"));
  ZERO_ASSIGN(paired,Qwen4ZeKernel::load(context,directory,"dense_q6k_head"));
  ZERO_ASSIGN(greedy,Qwen4ZeKernel::load(context,directory,"greedy"));
  ZERO_ASSIGN(choice,Qwen4ZeKernel::load(context,directory,"head_choice"));
  return Qwen4ZeHead(std::move(embed),std::move(dense),std::move(paired),std::move(greedy),std::move(choice));
}

Status Qwen4ZeHead::embed(ZeBatch& batch, const ZeBuffer& ids, const ZeBuffer& table, const ZeBuffer& residual,
                          uint32_t hidden, uint32_t streams, uint32_t vocab) const {
  if (!hidden || hidden%256 || !streams || !vocab) return failure("Qwen4: unsupported embedding shape");
  ZERO_ASSIGN(block,qwen4_ze_block_bytes(GgufType::Q5_K));
  if (table.size()<size_t(vocab)*(hidden/256)*block) return failure("Qwen4: the embedding table is too short");
  return batch.add("embedding",embed_.kernel,{hidden/32,1,1},{32,1,1},
      {ids,ZeArg(table).reads(table.size()/vocab),residual,ZeArg::u32(hidden),ZeArg::u32(streams),ZeArg::u32(vocab)});
}

Status Qwen4ZeHead::record(ZeBatch& batch, const Qwen4ZeHc& hc, const Qwen4ZeHcShape& s, const ZeBuffer& residual,
                           const Qwen4ZeHc::Weights& w, const Qwen4ZeHc::State& state, const Output& out,
                           uint32_t vocab) const {
  if (!vocab) return failure("Qwen4: a head needs a vocabulary");
  const uint32_t tiles=(vocab+1023)/1024;
  ZERO_ASSIGN(block,qwen4_ze_block_bytes(GgufType::Q6_K));
  if (out.output.size()<size_t(vocab)*(s.width/256)*block || out.logits.size()<size_t(vocab)*4 ||
      out.partials.size()<size_t(tiles)*8 || out.token.size()<4) return failure("Qwen4: a head buffer is too short");
  // Four pairs of Q6_K blocks per row, eight whole rows per group, with 32-bit surface offsets. Its threads raise one
  // best score, so the logits need no second read. The clear runs beside the mixer.
  if (s.width==2048 && vocab%8==0 && state.mixed.size()<=UINT32_MAX &&
      out.output.size()<=UINT32_MAX && out.logits.size()<=UINT32_MAX) {
    const auto choice=[&](uint32_t mode, bool wait) {
      return batch.add("head_choice",choice_.kernel,{1,1,1},{8,1,1},{out.partials,out.token,ZeArg::u32(mode)},wait);
    };
    ZERO_CHECK(choice(0,false));
    ZERO_CHECK(hc.mix(batch,s,residual,w,state,false));
    ZERO_CHECK(batch.add("dense_q6k_head",paired_.kernel,{vocab/8,1,1},{64,1,1},
        {state.mixed,out.output,out.logits,ZeArg::u32(s.width),ZeArg::u32(vocab),out.partials}));
    return choice(1,true);
  }
  ZERO_CHECK(hc.mix(batch,s,residual,w,state,false));
  ZERO_CHECK(qwen4_ze_dense(batch,dense_.kernel,state.mixed,out.output,out.logits,s.width,vocab));
  const auto pass=[&](uint32_t mode, uint32_t groups) {
    return batch.add("greedy",greedy_.kernel,{groups,1,1},{8,1,1},
        {out.logits,out.partials,out.token,ZeArg::u32(vocab),ZeArg::u32(mode),ZeArg::u32(tiles)});
  };
  ZERO_CHECK(pass(0,tiles));
  return pass(1,1);
}
}
