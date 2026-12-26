// The Level Zero token embedding and output head against the CPU reference operations.
#include "format/q8_codec.hpp"
#include "reference/ops.hpp"
#include "layers/dense.hpp"
#include "layers/head.hpp"
#include "runner/test_support.hpp"

#include <algorithm>
#include <cstring>

int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc==2,"usage: qwen4_ze_head_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto head=test_value(Qwen4ZeHead::create(*context,argv[1]));
  auto hc=test_value(Qwen4ZeHc::create(*context,argv[1]));
  std::mt19937 rng(29);
  const Qwen4ZeHcShape s{2048,4,256,1e-6f};
  const uint32_t wide=s.width*s.streams, vocab=3000;
  const auto upload=[&](const auto& v) { return qwen4_test_upload(*context,v); };
  const auto zeros=[&](size_t n) { return upload(std::vector<float>(n)); };
  const auto table=qwen4_test_blocks(rng,size_t(vocab)*(s.width/256),176,{0,2},2e-3f);
  const auto down=qwen4_test_blocks(rng,size_t(s.rank)*(wide/32),34,{0},4e-4f);
  const auto up=qwen4_test_blocks(rng,size_t(wide)*(s.rank/32),34,{0},2e-4f);
  const auto out=qwen4_test_blocks(rng,size_t(vocab)*(s.width/256),210,{208},2e-5f);
  const auto norm=qwen4_test_noise(rng,wide,1.5f);
  std::vector<uint8_t> table_packed(table.size()), out_packed(size_t(vocab)*(s.width/256)*212);
  test_ok(qwen4_ze_pack(GgufType::Q5_K,table,table_packed));
  test_ok(qwen4_ze_pack(GgufType::Q6_K,out,out_packed));
  const auto pd=test_value(pack_q8_interleaved(down,wide)), pu=test_value(pack_q8_tiles(up,s.rank));
  const auto table_b=upload(table_packed), out_b=upload(out_packed), norm_b=upload(norm), dw=upload(pd.payload),
      ds=upload(pd.scales), uw=upload(pu.payload), us=upload(pu.scales), ids=upload(std::vector<uint32_t>{0});
  const auto residual=zeros(wide), normed=zeros(wide), low=zeros(s.rank+16), gate=zeros(wide), mixed=zeros(s.width),
      norms=zeros(16), logits=zeros(vocab), partials=zeros((vocab+1023)/1024*2), token=zeros(1);
  auto embed=test_value(ZeBatch::create(*context,2));
  const Qwen4ZeHc::Weights weights{norm_b,Qwen4ZeMatrix::q8(dw,ds),Qwen4ZeMatrix::q8(uw,us)};
  const Qwen4ZeHc::State state{normed,low,gate,mixed,norms};
  // Shapes and buffers the kernels would run past are refused before anything is recorded.
  {
    auto refused=test_value(ZeBatch::create(*context,10));
    test_require(!head.embed(refused,ids,table_b,residual,s.width,s.streams,0),"an empty vocabulary was accepted");
    test_require(!head.embed(refused,ids,table_b,residual,0,s.streams,vocab),"a width of nothing was accepted");
    test_require(!head.embed(refused,ids,table_b,residual,s.width,s.streams,vocab+1),"a short table was accepted");
    const auto record=[&](const Qwen4ZeHead::Output& to, const Qwen4ZeHcShape& shape) {
      return head.record(refused,hc,shape,residual,weights,state,to,vocab);
    };
    const auto little=zeros(1);
    test_require(!record({little,logits,partials,token},s),"a short output matrix was accepted");
    test_require(!record({out_b,little,partials,token},s),"a short logits buffer was accepted");
    test_require(!record({out_b,logits,little,token},s),"a short partials buffer was accepted");
    // The mixer refuses this rank: nothing of the head may be recorded ahead of it.
    test_require(!record({out_b,logits,partials,token},{s.width,s.streams,128,s.epsilon}),"a bad mixer was accepted");
    test_require(refused.size()==0,"a refused call recorded dispatches");
  }
  test_ok(head.embed(embed,ids,table_b,residual,s.width,s.streams,vocab));
  test_ok(embed.prepare());
  auto tail=test_value(ZeBatch::create(*context,10));
  test_ok(head.record(tail,hc,s,residual,weights,state,{out_b,logits,partials,token},vocab));
  // The paired head keeps its best score itself: cleared ahead of the mixer, read after the head, and no scan of the logits.
  test_require(tail.size()>=3 && tail.name(0)=="head_choice" && tail.name(tail.size()-2)=="dense_q6k_head" &&
               tail.name(tail.size()-1)=="head_choice","expected paired Q6_K blocks that keep the best score");
  auto uneven=test_value(ZeBatch::create(*context,10));
  test_ok(head.record(uneven,hc,s,residual,weights,state,{out_b,logits,partials,token},vocab-1));
  test_require(uneven.size()>=3 && uneven.name(uneven.size()-3)=="dense_q6k","expected a masked last group");
  auto paired=test_value(Qwen4ZeKernel::load(*context,argv[1],"dense_q6k_head"));
  const auto& info=paired.kernel.info();
  test_require(info.subgroup_size==8 && info.registers==256 && !info.spill_bytes && !info.private_bytes &&
               !info.local_bytes,"unexpected Q6_K head resources");
  test_ok(tail.prepare());
  test_ok(uneven.prepare());
  // Compare the same mixed input on both GPU paths. The CPU reference tolerates rounding differences.
  auto generic=test_value(Qwen4ZeKernel::load(*context,argv[1],"dense_q6k"));
  const auto original=zeros(vocab);
  auto projection=test_value(ZeBatch::create(*context,1));
  test_ok(qwen4_ze_dense(projection,generic.kernel,mixed,out_b,original,s.width,vocab));
  test_ok(projection.prepare());

  for (const uint32_t id:{0u,1234u,vocab-1}) {
    *ids.data<uint32_t>()=id;
    test_ok(embed.run());
    std::vector<float> row(s.width), streams;
    test_ok(gguf_decode_row(GgufType::Q5_K,std::span(table).subspan(size_t(id)*8*176,8*176),row));
    for (uint32_t i=0;i<s.streams;++i) streams.insert(streams.end(),row.begin(),row.end());
    qwen4_test_close("embedding",{residual.data<float>(),wide},streams);
    test_ok(tail.run());
    test_ok(projection.run());
    test_require(std::memcmp(logits.mapped(),original.mapped(),original.size())==0,"Q6_K head logits changed");
    auto n=streams;
    test_ok(qwen4_stream_norm(n,norm,s.streams,s.epsilon));
    auto l=qwen4_test_mul(GgufType::Q8_0,down,n,s.rank);
    for (float& v:l) { v/=float(s.streams); v/=1.f+std::exp(-v); }
    std::vector<float> m(s.width);
    test_ok(qwen4_hc_mix(n,qwen4_test_mul(GgufType::Q8_0,up,l,wide),m));
    const auto want=qwen4_test_mul(GgufType::Q6_K,out,m,vocab);
    qwen4_test_close("logits",{logits.data<float>(),vocab},want);
    const std::span<const float> got(logits.data<float>(),vocab);
    const auto best=std::ranges::max_element(got);
    test_require(token.data<uint32_t>()[0]==uint32_t(best-got.begin()),"greedy token differs");
    // The path for other vocabularies: the generic head, then the greedy scan over one row fewer.
    std::fill_n(logits.data<float>(),vocab,0.f);
    *token.data<uint32_t>()=UINT32_MAX;
    test_ok(uneven.run());
    test_require(std::memcmp(logits.mapped(),original.mapped(),(vocab-1)*4)==0,"masked head logits changed");
    const auto first=std::ranges::max_element(got.first(vocab-1));
    test_require(token.data<uint32_t>()[0]==uint32_t(first-got.begin()),"scanned greedy token differs");
  }
  // Equal scores give the lowest id. The earlier runs' higher scores must be gone.
  const std::vector<float> kept(norm_b.data<float>(),norm_b.data<float>()+wide);
  std::fill_n(norm_b.data<float>(),wide,0.f);
  test_ok(tail.run());
  test_require(token.data<uint32_t>()[0]==0,"equal logits must give the lowest id");
  test_ok(uneven.run());
  test_require(token.data<uint32_t>()[0]==0,"equal logits must give the lowest id of the scan");
  std::copy(kept.begin(),kept.end(),norm_b.data<float>());
  // A logit that is not a number leaves no choice.
  norm_b.data<float>()[0]=std::numeric_limits<float>::quiet_NaN();
  test_ok(tail.run());
  test_require(token.data<uint32_t>()[0]==UINT32_MAX,"a token was chosen from unusable logits");
  *token.data<uint32_t>()=0;
  test_ok(uneven.run());
  test_require(token.data<uint32_t>()[0]==UINT32_MAX,"the scan chose from unusable logits");
}
