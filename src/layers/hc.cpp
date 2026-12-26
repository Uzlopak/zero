#include "layers/hc.hpp"
#include "layers/dense.hpp"

namespace zero {
Result<Qwen4ZeHc> Qwen4ZeHc::create(ZeContext& context, const std::string& directory) {
  ZERO_ASSIGN(norm,Loaded::load(context,directory,"hc_norm"));
  ZERO_ASSIGN(down,Loaded::load(context,directory,"hc_down_decode"));
  ZERO_ASSIGN(dense,Loaded::load(context,directory,"dense_proj_q8"));
  ZERO_ASSIGN(up,Loaded::load(context,directory,"hc_up_q6k"));
  ZERO_ASSIGN(mix,Loaded::load(context,directory,"hc_mix"));
  ZERO_ASSIGN(combine,Loaded::load(context,directory,"hc_combine"));
  ZERO_ASSIGN(q5k,Loaded::load(context,directory,"dense_q5k"));
  ZERO_ASSIGN(low,Loaded::load(context,directory,"hc_low"));
  return Qwen4ZeHc(std::move(norm),std::move(down),std::move(dense),std::move(up),std::move(mix),std::move(combine),
                   std::move(q5k),std::move(low));
}

Status Qwen4ZeHc::mix(ZeBatch& batch, const Qwen4ZeHcShape& s, const ZeBuffer& residual, const Weights& w,
                      const State& state, bool inject) const {
  // hc_down_decode takes eight rows per group (the four gate rows in a group of their own); hc_up_q6k eight rows per
  // subgroup of 8 and four subgroups per stream, so 32 values of each stream per group (both fixed in the kernels,
  // as are the four streams).
  constexpr uint32_t down_rows=8, up_values=32;
  // hc_down_decode also fixes the Q8_0 down matrix at 256 rank rows of four streams of 2048.
  constexpr uint32_t down_width=2048, down_rank=256;
  if (s.streams!=4 || !s.rank || s.rank>UINT32_MAX-s.streams || !s.width || s.width%128 ||
      s.width>UINT32_MAX/s.streams)
    return failure("Qwen4: invalid hyper-connection shape");
  if (w.q5k && w.up_scales) return failure("Qwen4: a hyper-connection takes Q5_K or Q8_0 up weights, not both");
  if (!w.q5k && (s.width!=down_width || s.rank!=down_rank))
    return failure("Qwen4: a Q8_0 down matrix must be 256 rank rows of 4 x 2048",ErrorCode::unsupported);
  // dense_proj_q8 reads the up matrix in blocks of 32 values.
  if (w.up_scales && s.rank%32) return failure("Qwen4: the Q8_0 up matrix must be whole blocks wide");
  const uint32_t wide=s.width*s.streams, rows=s.rank+(inject?s.streams:0);
  if (w.q5k) {
    // The MTP block: the norm, the down product, its epilogue (scale, SiLU below rank), the up product, the mix.
    ZERO_CHECK(batch.add("hc_norm",norm_.kernel,{s.streams,1,1},{32,1,1},
        {residual,w.norm,state.normed,ZeArg::u32(s.width),ZeArg::f32(s.epsilon),ZeArg::u32(s.streams)}));
    ZERO_CHECK(qwen4_ze_dense(batch,q5k_.kernel,state.normed,w.down_words,state.low,wide,rows));
    ZERO_CHECK(batch.add("hc_low",low_.kernel,{(rows+127)/128,1,1},{128,1,1},
        {state.low,ZeArg::u32(rows),ZeArg::u32(s.rank),ZeArg::f32(1.f/float(s.streams))}));
    ZERO_CHECK(qwen4_ze_dense(batch,q5k_.kernel,state.low,w.up,state.gate,s.rank,wide));
    return batch.add("hc_mix",mix_.kernel,{s.width/128,1,1},{128,1,1},
        {state.normed,state.gate,state.mixed,ZeArg::u32(s.width),ZeArg::u32(s.streams)});
  }
  // The head mixer's Q8_0 up matrix has no fused mix: it needs the normed streams, which hc_norm writes
  // beside hc_down_decode (both only read the residual).
  if (w.up_scales)
    ZERO_CHECK(batch.add("hc_norm",norm_.kernel,{s.streams,1,1},{32,1,1},
        {residual,w.norm,state.normed,ZeArg::u32(s.width),ZeArg::f32(s.epsilon),ZeArg::u32(s.streams)},false));
  // Its store scales by 1/streams and puts the first `rank` rows through SiLU; group 0 stores the norms.
  ZERO_CHECK(batch.add("hc_down_decode",down_.kernel,{(rows+down_rows-1)/down_rows,1,1},{64,1,1},
      {residual,w.norm,w.down_words,w.down_scales,state.low,state.norms,ZeArg::u32(s.width),ZeArg::u32(rows),
       ZeArg::u32(s.rank),ZeArg::f32(1.f/float(s.streams)),ZeArg::f32(s.epsilon)}));
  if (w.up_scales) {
    ZERO_CHECK(batch.add("hc_up",dense_.kernel,{(wide+15)/16,1,1},{128,1,1},
        {state.low,w.up,*w.up_scales,state.gate,ZeArg::u32(s.rank),ZeArg::u32(wide)}));
    return batch.add("hc_mix",mix_.kernel,{s.width/128,1,1},{128,1,1},
        {state.normed,state.gate,state.mixed,ZeArg::u32(s.width),ZeArg::u32(s.streams)});
  }
  if (s.rank!=256) return failure("Qwen4: the Q6_K up matrix must be one block wide");
  if (s.width%up_values) return failure("Qwen4: invalid hyper-connection shape");
  return batch.add("hc_up_q6k",up_.kernel,{s.width/up_values,1,1},{128,1,1},
      {state.low,w.up,residual,w.norm,state.norms,state.mixed,ZeArg::u32(s.width)});
}

Status Qwen4ZeHc::combine(ZeBatch& batch, const Qwen4ZeHcShape& s, const ZeBuffer& residual, const ZeBuffer& block,
                          const ZeBuffer& low) const {
  if (!s.streams || !s.width || s.width%128 || s.width>UINT32_MAX/s.streams)
    return failure("Qwen4: invalid hyper-connection shape");
  return batch.add("hc_combine",combine_.kernel,{s.width/128,s.streams,1},{128,1,1},
      {residual,block,ZeArg(low,s.rank*sizeof(float)),ZeArg::u32(s.width),ZeArg::u32(s.streams),ZeArg::u32(0)});
}
}
