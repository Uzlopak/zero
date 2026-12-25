// Batch the engram pointwise stages, then commit its causal convolution history.
#include "reference/ops.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <array>
#include <cstring>

int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc==2,"usage: qwen4_ze_ple_batch_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto load=[&](const char* name) { return test_value(Qwen4ZeKernel::load(*context,argv[1],name)); };
  const auto gate=load("ple_gate"), conv=load("ple_conv_decode");
  const auto conv_m=load("ple_conv_batch"), accept=load("ple_accept");
  // The gate of long prompt pieces: the same bits with four threads a row (groups of 32) and 256 registers.
  const auto gate_long=load("ple_gate_prefill");
  test_require(gate.kernel.info().subgroup_size==8 && gate.kernel.info().registers==128 && !gate.kernel.info().spill_bytes,
      "PLE gate must run eight lanes in 128 registers and have no spills");
  test_require(gate_long.kernel.info().subgroup_size==8 && gate_long.kernel.info().registers==256 &&
      !gate_long.kernel.info().spill_bytes,"PLE prompt gate must run eight lanes in 256 registers and have no spills");
  constexpr uint32_t streams=4, taps=4, dilation=3, rows=(taps-1)*dilation, guard=32;
  constexpr float epsilon=1e-6f, sentinel=99.25f;
  enum Field { gated,normed,residual,history,fields };
  const auto u=[](uint32_t value) { return ZeArg::u32(value); };
  std::mt19937 rng(89);
  const std::array cases{std::pair{256u,1u},std::pair{2048u,1u},std::pair{2048u,8u},
                         std::pair{2048u,64u},std::pair{256u,512u},std::pair{256u,1024u}};
  for (const auto& [hidden,m]:cases) {
    const uint32_t wide=hidden*streams;
    const auto noise=[&](size_t n) { return qwen4_test_noise(rng,n,1.f); };
    const auto upload=[&](const auto& values) { return qwen4_test_upload(*context,values); };
    auto key=upload(noise(size_t(m)*wide)), value=upload(noise(size_t(m)*hidden));
    const auto nk_v=noise(wide), nq_v=noise(wide), nc_v=noise(wide), conv_v=noise(size_t(wide)*taps);
    const auto nk=upload(nk_v), nq=upload(nq_v), nc=upload(nc_v), weights=upload(conv_v);
    std::array<ZeBuffer,fields> scalar, batched;
    for (uint32_t f=0;f<fields;++f) {
      const size_t count=size_t(f==history?rows:m)*wide;
      scalar[f]=upload(std::vector<float>(count+2*guard,sentinel));
      batched[f]=upload(std::vector<float>(count+2*guard,sentinel));
    }
    auto past=noise(size_t(rows)*wide);
    for (auto* scratch:{&scalar,&batched})
      std::memcpy((*scratch)[history].data<float>()+guard,past.data(),past.size()*4);
    const auto arg=[&](const auto& scratch, Field f, uint32_t t=0) {
      return ZeArg(scratch[f],(guard+size_t(t)*wide)*4);
    };
    const auto add_gate=[&](ZeBatch& batch,const ZeArg& keys,const ZeArg& input,const ZeArg& values,const ZeArg& g,
                            const ZeArg& n,uint32_t tokens) {
      return batch.add("ple_gate",gate.kernel,{streams,tokens,1},{64,1,1},
          {keys,input,values,g,n,nk,nq,nc,u(hidden),ZeArg::f32(epsilon),u(streams)});
    };
    auto individual=test_value(ZeBatch::create(*context,2*m));
    for (uint32_t t=0;t<m;++t) {
      test_ok(add_gate(individual,ZeArg(key,size_t(t)*wide*4),arg(scalar,residual,t),ZeArg(value,size_t(t)*hidden*4),
          arg(scalar,gated,t),arg(scalar,normed,t),1));
      test_ok(individual.add("ple_conv_decode",conv.kernel,{wide/128,1,1},{128,1,1},
          {arg(scalar,normed,t),arg(scalar,gated,t),weights,arg(scalar,history),arg(scalar,residual,t),
           u(wide),u(taps),u(dilation)}));
    }
    test_ok(individual.prepare());
    const auto step=upload(std::vector<uint32_t>{0,m,0,0});
    auto together=test_value(ZeBatch::create(*context,3));
    test_ok(add_gate(together,key,arg(batched,residual),value,arg(batched,gated),arg(batched,normed),m));
    test_ok(together.add("ple_conv_batch",conv_m.kernel,{wide/256,m,1},{128,1,1},
        {arg(batched,normed),arg(batched,gated),weights,arg(batched,history),arg(batched,residual),
         u(wide),u(taps),u(dilation),u(m)}));
    test_ok(together.add("ple_accept",accept.kernel,{wide/128,1,1},{128,1,1},
        {arg(batched,normed),arg(batched,history),step,u(wide),u(taps),u(dilation)}));
    test_ok(together.prepare());
    // The engine gives the normed rows the raw key's memory.
    auto shared=upload(std::vector<float>(size_t(m)*wide)), before=upload(std::vector<float>(size_t(m)*wide));
    auto spare=upload(std::vector<float>(size_t(m)*wide));
    auto aliased=test_value(ZeBatch::create(*context,1));
    test_ok(add_gate(aliased,shared,before,value,spare,shared,m));
    test_ok(aliased.prepare());
    // The prompt gate, its normed rows over their own key as well.
    auto shared_long=upload(std::vector<float>(size_t(m)*wide)), spare_long=upload(std::vector<float>(size_t(m)*wide));
    auto prompt=test_value(ZeBatch::create(*context,1));
    test_ok(prompt.add("ple_gate_prefill",gate_long.kernel,{streams,m,1},{32,1,1},
        {shared_long,before,value,spare_long,shared_long,nk,nq,nc,u(hidden),ZeArg::f32(epsilon),u(streams)}));
    test_ok(prompt.prepare());
    // Replay with changed inputs and the preceding chunk's nonzero history.
    for (uint32_t round=0;round<2;++round) {
      auto keys=noise(size_t(m)*wide), values=noise(size_t(m)*hidden), input=noise(size_t(m)*wide);
      std::fill_n(keys.begin(),wide,0.f);  // the gate's exact-zero dot-product branch
      std::memcpy(key.mapped(),keys.data(),keys.size()*4);
      std::memcpy(value.mapped(),values.data(),values.size()*4);
      for (auto* scratch:{&scalar,&batched})
        std::memcpy((*scratch)[residual].data<float>()+guard,input.data(),input.size()*4);
      std::memcpy(shared.mapped(),keys.data(),keys.size()*4);
      std::memcpy(before.mapped(),input.data(),input.size()*4);
      test_ok(individual.run());
      test_ok(together.run());
      test_ok(aliased.run());
      test_require(!std::memcmp(shared.mapped(),batched[normed].data<float>()+guard,shared.size()) &&
                   !std::memcmp(spare.mapped(),batched[gated].data<float>()+guard,spare.size()),
                   "normed rows over their own key changed bits");
      std::memcpy(shared_long.mapped(),keys.data(),keys.size()*4);
      test_ok(prompt.run());
      test_require(!std::memcmp(shared_long.mapped(),shared.mapped(),shared.size()) &&
                   !std::memcmp(spare_long.mapped(),spare.mapped(),spare.size()),
                   "ple_gate_prefill changed bits at width "+std::to_string(m));
      for (uint32_t f=0;f<fields;++f) {
        const auto* a=scalar[f].data<float>();
        const auto* b=batched[f].data<float>();
        const auto at=std::mismatch(a,a+scalar[f].size()/4,b).first-a;
        test_require(std::memcmp(scalar[f].mapped(),batched[f].mapped(),scalar[f].size())==0,
            "batched PLE changed bits at width "+std::to_string(m)+", field "+std::to_string(f)+
            ", element "+std::to_string(at));
        const auto* data=batched[f].data<float>();
        for (size_t g=0;g<guard;++g)
          test_require(data[g]==sentinel && data[batched[f].size()/4-1-g]==sentinel,"PLE crossed an output guard");
      }
      for (uint32_t t=0;t<m;++t) {
        auto k=std::span(keys).subspan(size_t(t)*wide,wide);
        const auto v=std::span(values).subspan(size_t(t)*hidden,hidden);
        const auto in=std::span(input).subspan(size_t(t)*wide,wide);
        auto q=std::vector<float>(in.begin(),in.end());
        test_ok(qwen4_stream_norm(k,nk_v,streams,epsilon));
        test_ok(qwen4_stream_norm(q,nq_v,streams,epsilon));
        std::vector<float> g(wide), n, c(wide);
        test_ok(qwen4_ple_gate(k,q,v,g));
        n=g;
        test_ok(qwen4_stream_norm(n,nc_v,streams,epsilon));
        test_ok(qwen4_dilated_conv(past,conv_v,n,dilation,c));
        for (uint32_t i=0;i<wide;++i) in[i]+=g[i]+c[i];
      }
      qwen4_test_close("batched PLE residual",{batched[residual].data<float>()+guard,input.size()},input);
      qwen4_test_close("batched PLE history",{batched[history].data<float>()+guard,past.size()},past);
    }
  }
  // Nothing to commit (no taps, one tap, no tokens): the history stays as it is.
  constexpr uint32_t channels=1024;
  const auto before=qwen4_test_noise(rng,size_t(channels)*9,1.f);
  const auto inputs=qwen4_test_upload(*context,qwen4_test_noise(rng,size_t(channels)*9,1.f));
  for (const auto& [none,tokens]:{std::pair{0u,3u},std::pair{1u,3u},std::pair{4u,0u}}) {
    const auto kept=qwen4_test_upload(*context,before);
    const auto step=qwen4_test_upload(*context,std::vector<uint32_t>{0,tokens,0,0});
    auto batch=test_value(ZeBatch::create(*context,1));
    test_ok(batch.add("ple_accept",accept.kernel,{channels/128,1,1},{128,1,1},{inputs,kept,step,u(channels),u(none),u(3)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    test_require(!std::memcmp(kept.mapped(),before.data(),kept.size()),"ple_accept wrote with nothing to commit");
  }
}
