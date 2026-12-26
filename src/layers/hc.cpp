#include "layers/hc.hpp"
#include "layers/dense.hpp"

#include <cmath>

namespace zero {
namespace {
using Format=Qwen4ZeMatrix::Format;
// hc_down_decode takes eight rows per group (the four gate rows in a group of their own); hc_up_q6k eight rows per
// subgroup of 8 and four subgroups per stream, so 32 values of each stream per group (both fixed in the kernels,
// as are the four streams).
constexpr uint32_t down_rows=8, up_values=32, stream_count=4;
// hc_down_decode also fixes the Q8_0 down matrix at 256 rank rows of four streams of 2048.
constexpr uint32_t down_width=2048, down_rank=256;
}

Result<Qwen4ZeHc> Qwen4ZeHc::create(ZeContext& context, const std::string& directory) {
  constexpr const char* names[]={"hc_norm","hc_down_decode","dense_proj_q8","hc_up_q6k","hc_mix","hc_combine",
      "dense_q5k","hc_low"};  // by Kernel
  static_assert(std::size(names)==count);
  ZERO_ASSIGN(kernels,qwen4_load_kernels(context,directory,names));
  return Qwen4ZeHc(std::move(kernels));
}

Status Qwen4ZeHc::check(const Qwen4ZeHcShape& s, const ZeBuffer& residual, const Weights& w, const State& state,
                        bool inject) const {
  if (s.streams!=stream_count || !s.rank || s.rank>UINT32_MAX-s.streams || !s.width || s.width%128 ||
      s.width>UINT32_MAX/s.streams || !(s.epsilon>0.f) || !std::isfinite(s.epsilon))
    return failure("Qwen4: invalid hyper-connection shape");
  const Format down_format=w.down.format(), up_format=w.up.format();
  if (down_format==Format::q6k || (down_format==Format::q5k)!=(up_format==Format::q5k))
    return failure("Qwen4: a hyper-connection takes Q8_0 down with Q6_K or Q8_0 up, or Q5_K for both");
  if (down_format==Format::q8 && (s.width!=down_width || s.rank!=down_rank))
    return failure("Qwen4: a Q8_0 down matrix must be 256 rank rows of 4 x 2048",ErrorCode::unsupported);
  // dense_q5k reads its input in blocks of 256: the low-rank values for the up product.
  if (down_format==Format::q5k && s.rank%256) return failure("Qwen4: a Q5_K hyper-connection takes whole rank blocks");
  const uint64_t wide=uint64_t(s.width)*s.streams, rows=uint64_t(s.rank)+(inject?s.streams:0);
  ZERO_CHECK(w.down.holds("hyper-connection","down matrix",rows,wide));
  ZERO_CHECK(w.up.holds("hyper-connection","up matrix",wide,s.rank));
  ZERO_CHECK(qwen4_ze_need("hyper-connection",{{"residual",residual,wide*4},{"norm",w.norm,wide*4},
      {"low",state.low,rows*4},{"mixed",state.mixed,uint64_t(s.width)*4}}));
  if (down_format==Format::q8)
    ZERO_CHECK(qwen4_ze_need("hyper-connection",{{"norms",state.norms,uint64_t(s.streams)*4}}));
  if (up_format!=Format::q6k)
    ZERO_CHECK(qwen4_ze_need("hyper-connection",{{"normed",state.normed,wide*4},{"gate",state.gate,wide*4}}));
  return {};
}

Status Qwen4ZeHc::mix(ZeBatch& batch, const Qwen4ZeHcShape& s, const ZeBuffer& residual, const Weights& w,
                      const State& state, bool inject) const {
  ZERO_CHECK(check(s,residual,w,state,inject));
  const uint32_t wide=s.width*s.streams, rows=s.rank+(inject?s.streams:0);
  const auto record_norm=[&](bool wait) {
    return batch.add("hc_norm",kernel(norm),{s.streams,1,1},{32,1,1},
        {residual,w.norm,state.normed,ZeArg::u32(s.width),ZeArg::f32(s.epsilon),ZeArg::u32(s.streams)},wait);
  };
  const auto record_join=[&] {
    return batch.add("hc_mix",kernel(join),{s.width/128,1,1},{128,1,1},
        {state.normed,state.gate,state.mixed,ZeArg::u32(s.width),ZeArg::u32(s.streams)});
  };
  if (w.down.format()==Format::q5k) {
    // The MTP block: the norm, the down product, its epilogue (scale, SiLU below rank), the up product, the mix.
    ZERO_CHECK(record_norm(true));
    ZERO_CHECK(qwen4_ze_dense(batch,kernel(q5k),state.normed,w.down.words(),state.low,wide,rows));
    ZERO_CHECK(batch.add("hc_low",kernel(low),{(rows+127)/128,1,1},{128,1,1},
        {state.low,ZeArg::u32(rows),ZeArg::u32(s.rank),ZeArg::f32(1.f/float(s.streams))}));
    ZERO_CHECK(qwen4_ze_dense(batch,kernel(q5k),state.low,w.up.words(),state.gate,s.rank,wide));
    return record_join();
  }
  // The head mixer's Q8_0 up matrix has no fused mix: it needs the normed streams, which hc_norm writes
  // beside hc_down_decode (both only read the residual).
  const bool fused=w.up.format()==Format::q6k;
  if (!fused) ZERO_CHECK(record_norm(false));
  // Its store scales by 1/streams and puts the first `rank` rows through SiLU; group 0 stores the norms.
  ZERO_CHECK(batch.add("hc_down_decode",kernel(down),{(rows+down_rows-1)/down_rows,1,1},{64,1,1},
      {residual,w.norm,w.down.words(),*w.down.scales(),state.low,state.norms,ZeArg::u32(s.width),ZeArg::u32(rows),
       ZeArg::u32(s.rank),ZeArg::f32(1.f/float(s.streams)),ZeArg::f32(s.epsilon)}));
  if (!fused) {
    ZERO_CHECK(batch.add("hc_up",kernel(q8),{(wide+15)/16,1,1},{128,1,1},
        {state.low,w.up.words(),*w.up.scales(),state.gate,ZeArg::u32(s.rank),ZeArg::u32(wide)}));
    return record_join();
  }
  return batch.add("hc_up_q6k",kernel(up),{s.width/up_values,1,1},{128,1,1},
      {state.low,w.up.words(),residual,w.norm,state.norms,state.mixed,ZeArg::u32(s.width)});
}

Status Qwen4ZeHc::combine(ZeBatch& batch, const Qwen4ZeHcShape& s, const ZeBuffer& residual, const ZeBuffer& block,
                          const ZeBuffer& inject) const {
  if (!s.streams || !s.width || s.width%128 || s.width>UINT32_MAX/s.streams)
    return failure("Qwen4: invalid hyper-connection shape");
  ZERO_CHECK(qwen4_ze_need("hyper-connection",{{"residual",residual,qwen4_ze_bytes(s.width,s.streams,4)},
      {"block",block,uint64_t(s.width)*4},{"low",inject,(uint64_t(s.rank)+s.streams)*4}}));
  return batch.add("hc_combine",kernel(add_block),{s.width/128,s.streams,1},{128,1,1},
      {residual,block,ZeArg(inject,s.rank*sizeof(float)),ZeArg::u32(s.width),ZeArg::u32(s.streams),ZeArg::u32(0)});
}
}
