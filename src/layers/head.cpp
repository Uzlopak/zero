#include "layers/head.hpp"
#include "layers/dense.hpp"

namespace zero {
Result<Qwen4ZeHead> Qwen4ZeHead::create(ZeContext& context, const std::string& directory) {
  ZERO_ASSIGN(embed,Qwen4ZeKernel::load(context,directory,"embed_q5k"));
  ZERO_ASSIGN(dense,Qwen4ZeKernel::load(context,directory,"dense_q6k"));
  ZERO_ASSIGN(greedy,Qwen4ZeKernel::load(context,directory,"greedy"));
  return Qwen4ZeHead(std::move(embed),std::move(dense),std::move(greedy));
}

Status Qwen4ZeHead::embed(ZeBatch& batch, const ZeBuffer& ids, const ZeBuffer& table, const ZeBuffer& residual,
                          uint32_t hidden, uint32_t streams, uint32_t vocab) const {
  if (hidden%256 || !streams) return failure("Qwen4: unsupported embedding shape");
  return batch.add("embedding",embed_.kernel,{hidden/128,1,1},{128,1,1},
      {ids,ZeArg(table).reads(table.size()/vocab),residual,ZeArg::u32(hidden),ZeArg::u32(streams),ZeArg::u32(vocab)});
}

Status Qwen4ZeHead::record(ZeBatch& batch, const Qwen4ZeHc& hc, const Qwen4ZeHcShape& s, const ZeBuffer& residual,
                           const Qwen4ZeHc::Weights& w, const Qwen4ZeHc::State& state, const Output& out,
                           uint32_t vocab) const {
  ZERO_CHECK(hc.mix(batch,s,residual,w,state,false));
  ZERO_CHECK(qwen4_ze_dense(batch,dense_.kernel,state.mixed,out.output,out.logits,s.width,vocab));
  const uint32_t tiles=(vocab+1023)/1024;
  const auto pass=[&](uint32_t mode, uint32_t groups) {
    return batch.add("greedy",greedy_.kernel,{groups,1,1},{128,1,1},
        {out.logits,out.partials,out.token,ZeArg::u32(vocab),ZeArg::u32(mode),ZeArg::u32(tiles)});
  };
  ZERO_CHECK(pass(0,tiles));
  return pass(1,1);
}
}
