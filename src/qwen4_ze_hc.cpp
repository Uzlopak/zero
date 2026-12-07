#include "qwen4_ze_hc.hpp"

namespace zero {
Result<Qwen4ZeHc> Qwen4ZeHc::create(ZeContext& context, const std::string& directory) {
  ZERO_ASSIGN(norm,Loaded::load(context,directory,"hc_norm"));
  ZERO_ASSIGN(down,Loaded::load(context,directory,"dense_proj_q8"));
  ZERO_ASSIGN(silu,Loaded::load(context,directory,"hc_silu"));
  ZERO_ASSIGN(up,Loaded::load(context,directory,"hc_up_q6k"));
  ZERO_ASSIGN(mix,Loaded::load(context,directory,"hc_mix"));
  ZERO_ASSIGN(combine,Loaded::load(context,directory,"hc_combine"));
  return Qwen4ZeHc(std::move(norm),std::move(down),std::move(silu),std::move(up),std::move(mix),std::move(combine));
}

Status Qwen4ZeHc::mix(ZeBatch& batch, const Qwen4ZeHcShape& s, const ZeBuffer& residual, const Weights& w,
                      const State& state, bool inject) const {
  if (!s.streams || !s.rank || s.width%128) return failure("Qwen4: invalid hyper-connection shape");
  const uint32_t wide=s.width*s.streams, rows=s.rank+(inject?s.streams:0);
  ZERO_CHECK(batch.add("hc_norm",norm_.kernel,{s.streams,1,1},{128,1,1},
      {residual,w.norm,state.normed,ZeArg::u32(s.width),ZeArg::f32(s.epsilon),ZeArg::u32(s.streams)}));
  ZERO_CHECK(batch.add("hc_down",down_.kernel,{(rows+15)/16,1,1},{128,1,1},
      {state.normed,w.down_words,w.down_scales,state.low,ZeArg::u32(wide),ZeArg::u32(rows)}));
  ZERO_CHECK(batch.add("hc_silu",silu_.kernel,{(rows+63)/64,1,1},{64,1,1},
      {state.low,ZeArg::u32(s.rank),ZeArg::u32(rows),ZeArg::f32(1.f/float(s.streams))}));
  if (w.up_scales)
    ZERO_CHECK(batch.add("hc_up",down_.kernel,{(wide+15)/16,1,1},{128,1,1},
        {state.low,w.up,*w.up_scales,state.gate,ZeArg::u32(s.rank),ZeArg::u32(wide)}));
  else if (s.rank!=256) return failure("Qwen4: the Q6_K up matrix must be one block wide");
  else ZERO_CHECK(batch.add("hc_up_q6k",up_.kernel,{(wide+127)/128,1,1},{128,1,1},
      {state.low,w.up,state.gate,ZeArg::u32(wide)}));
  return batch.add("hc_mix",mix_.kernel,{s.width/128,1,1},{128,1,1},
      {state.normed,state.gate,state.mixed,ZeArg::u32(s.width),ZeArg::u32(s.streams)});
}

Status Qwen4ZeHc::combine(ZeBatch& batch, const Qwen4ZeHcShape& s, const ZeBuffer& residual, const ZeBuffer& block,
                          const ZeBuffer& low) const {
  if (!s.streams || s.width%128) return failure("Qwen4: invalid hyper-connection shape");
  return batch.add("hc_combine",combine_.kernel,{s.width*s.streams/128,1,1},{128,1,1},
      {residual,block,ZeArg(low,s.rank*sizeof(float)),ZeArg::u32(s.width),ZeArg::u32(s.streams),ZeArg::u32(0)});
}
}
