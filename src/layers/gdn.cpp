#include "layers/gdn.hpp"
#include "layers/need.hpp"

namespace zero {
namespace {
constexpr uint32_t width=128;                 // channels of a head
constexpr uint32_t conv_taps=4;               // this input and the three of `history`
constexpr std::array<uint32_t,3> group{128,1,1};
// The residual's fused projection: the streams, their width, and `low`'s inject logits after its rank values.
constexpr uint32_t streams=4, rank=256;
}

Result<Qwen4ZeGdn> Qwen4ZeGdn::create(ZeContext& context, const std::string& directory) {
  constexpr const char* names[]={"dense_q5k_gdn_verify","dense_proj_q8","dense_q5k_gdn","conv","gdn","gdn_decode",
      "gdn_out_sigmoid","gdn_proj"};  // by Kernel
  static_assert(std::size(names)==count);
  ZERO_ASSIGN(kernels,qwen4_load_kernels(context,directory,names));
  return Qwen4ZeGdn(std::move(kernels));
}

Status Qwen4ZeGdn::record(ZeBatch& batch, const Qwen4ZeGdnShape& s, const ZeBuffer& x, const ZeBuffer& y,
                          const Weights& w, const State& state, const Scratch& t, const ZeBuffer& step,
                          const ZeBuffer* low, const Lazy* lazy) const {
  // Everything is checked here, so a refused call leaves the batch as it was. A layer has at most
  // 4 * value_heads heads of 128.
  if (!s.key_heads || !s.value_heads || s.value_heads>UINT32_MAX/(4*width) || s.value_heads%s.key_heads ||
      !s.hidden || s.hidden%256)
    return failure("Qwen4: invalid delta-net shape");
  const uint32_t inner=s.value_heads*width, heads=2*s.key_heads+s.value_heads, channels=heads*width;
  const uint64_t h=s.hidden, rows=uint64_t(channels)+inner, rates=2*uint64_t(s.value_heads);
  ZERO_CHECK(qwen4_ze_need("delta-net",{
      {"x",x,h*4},{"y",y,(low?streams:1)*h*4},
      {"qkv and gate matrix",w.qkv_gate,qwen4_ze_bytes(rows,h/256,176)},
      {"beta and alpha words",w.beta_alpha_words,qwen4_ze_bytes(rates,h)},
      {"beta and alpha scales",w.beta_alpha_scales,qwen4_ze_bytes(rates,h/32,2)},
      {"output words",w.out_words,qwen4_ze_bytes(h,inner)},{"output scales",w.out_scales,qwen4_ze_bytes(h,inner/32,2)},
      {"conv",w.conv,qwen4_ze_bytes(channels,conv_taps,4)},{"dt",w.dt,uint64_t(s.value_heads)*4},
      {"a",w.a,uint64_t(s.value_heads)*4},{"norm",w.norm,width*4},
      {"history",state.history,qwen4_ze_bytes(channels,conv_taps-1,4)},
      {"memory",state.memory,qwen4_ze_bytes(s.value_heads,uint64_t(width)*width,4)},
      {"projected",t.projected,rows*4},{"beta_alpha",t.beta_alpha,(rates+15)/16*16*4},{"mixed",t.mixed,uint64_t(channels)*4},
      {"out",t.out,uint64_t(inner)*4},{"gated",t.gated,uint64_t(inner)*4},{"step",step,16}}));
  if (low) {
    ZERO_CHECK(qwen4_ze_need("delta-net",{{"low",*low,(rank+streams)*4}}));
    // gdn_proj takes one shape, with 32-bit offsets.
    if (s.hidden!=2048 || inner!=4096 || y.size()>UINT32_MAX || low->size()>UINT32_MAX || t.gated.size()>UINT32_MAX ||
        w.out_words.size()>UINT32_MAX || w.out_scales.size()>UINT32_MAX)
      return failure("Qwen4: invalid fused GDN residual projection");
  }
  const bool paired_heads=lazy_heads(s.key_heads,s.value_heads);
  // Eight SIMD8 rows per group. The first 64 rows project Q8 rates, then 12288 Q5_K rows
  // project Q, K, V and gate. All six surfaces use 32-bit offsets.
  if (paired_heads && s.hidden==2048 && x.size()<=UINT32_MAX && w.qkv_gate.size()<=UINT32_MAX &&
      t.projected.size()<=UINT32_MAX && w.beta_alpha_words.size()<=UINT32_MAX &&
      w.beta_alpha_scales.size()<=UINT32_MAX && t.beta_alpha.size()<=UINT32_MAX) {
    ZERO_CHECK(batch.add("dense_q5k_gdn",kernel(q5k_inputs),{(channels+inner+2*s.value_heads)/8,1,1},{64,1,1},
        {x,w.qkv_gate,t.projected,w.beta_alpha_words,w.beta_alpha_scales,t.beta_alpha}));
  } else {
    ZERO_CHECK(batch.add("gdn_beta_alpha",kernel(q8),{(2*s.value_heads+15)/16,1,1},group,
        {x,w.beta_alpha_words,w.beta_alpha_scales,t.beta_alpha,ZeArg::u32(s.hidden),ZeArg::u32(2*s.value_heads)},false));
    // Sixteen SIMD8 rows per group.
    const uint32_t projected=channels+inner;
    ZERO_CHECK(batch.add("dense_q5k_gdn_verify",kernel(q5k_verify),{projected/16,1,1},group,
        {x,w.qkv_gate,t.projected,t.projected,ZeArg::u32(s.hidden),ZeArg::u32(projected),ZeArg::u32(projected),ZeArg::u32(1)}));
  }
  ZERO_CHECK(batch.add("gdn_conv",kernel(conv),{heads,1,1},group,
      {t.projected,w.conv,t.mixed,state.history,step,ZeArg::u32(heads),ZeArg::u32(2*s.key_heads),ZeArg::u32(0)}));
  const ZeArg alpha(t.beta_alpha,s.value_heads*sizeof(float));
  if (paired_heads && lazy) {
    // Sixteen SIMD8 subgroups advance four adjacent state rows each.
    ZERO_CHECK(batch.add("gdn_decode",kernel(paired),{width/64,s.value_heads,1},group,
        {t.mixed,w.dt,w.a,t.out,state.memory,alpha,t.beta_alpha,step,lazy->log,lazy->pending}));
  } else {
    ZERO_CHECK(batch.add("gdn",kernel(update),{width/64,s.value_heads,1},group,
        {t.mixed,w.dt,w.a,t.out,state.memory,alpha,t.beta_alpha,step,
         ZeArg::u32(s.value_heads),ZeArg::u32(s.key_heads)}));
  }
  ZERO_CHECK(batch.add("gdn_out",kernel(out),{(s.value_heads+15)/16,1,1},group,
      {t.out,w.norm,ZeArg(t.projected,channels*sizeof(float)),t.gated,step,ZeArg::u32(s.value_heads)}));
  if (low) {
    // Sixteen SIMD8 subgroups each project two channels and update all four residual streams.
    return batch.add("gdn_proj",kernel(project),{s.hidden/32,1,1},group,
        {t.gated,w.out_words,w.out_scales,y,ZeArg(*low,rank*sizeof(float))});
  }
  return batch.add("gdn_proj",kernel(q8),{(s.hidden+15)/16,1,1},group,
      {t.gated,w.out_words,w.out_scales,y,ZeArg::u32(inner),ZeArg::u32(s.hidden)});
}
}
