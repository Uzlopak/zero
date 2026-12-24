#include "layers/gdn.hpp"
#include "layers/dense.hpp"

namespace zero {
Result<Qwen4ZeGdn> Qwen4ZeGdn::create(ZeContext& context, const std::string& directory) {
  ZERO_ASSIGN(q5,Qwen4ZeKernel::load(context,directory,"dense_q5k_gdn_verify"));
  ZERO_ASSIGN(q8,Qwen4ZeKernel::load(context,directory,"dense_proj_q8"));
  ZERO_ASSIGN(inputs,Qwen4ZeKernel::load(context,directory,"dense_q5k_gdn"));
  ZERO_ASSIGN(conv,Qwen4ZeKernel::load(context,directory,"conv"));
  ZERO_ASSIGN(gdn,Qwen4ZeKernel::load(context,directory,"gdn"));
  ZERO_ASSIGN(paired,Qwen4ZeKernel::load(context,directory,"gdn_decode"));
  ZERO_ASSIGN(out,Qwen4ZeKernel::load(context,directory,"gdn_out_sigmoid"));
  ZERO_ASSIGN(proj,Qwen4ZeKernel::load(context,directory,"gdn_proj"));
  return Qwen4ZeGdn(std::move(q5),std::move(q8),std::move(inputs),std::move(conv),std::move(gdn),
                    std::move(paired),std::move(out),std::move(proj));
}

Status Qwen4ZeGdn::record(ZeBatch& batch, const Qwen4ZeGdnShape& s, const ZeBuffer& x, const ZeBuffer& y,
                          const Weights& w, const State& state, const Scratch& t, const ZeBuffer& step,
                          const ZeBuffer* low) const {
  constexpr uint32_t width=128;
  // Everything is checked here, so a refused call leaves the batch as it was. A layer has at most
  // 4 * value_heads heads of 128.
  if (!s.key_heads || !s.value_heads || s.value_heads>UINT32_MAX/(4*width) || s.value_heads%s.key_heads ||
      !s.hidden || s.hidden%256)
    return failure("Qwen4: invalid delta-net shape");
  const uint32_t inner=s.value_heads*width, heads=2*s.key_heads+s.value_heads, channels=heads*width;
  const auto holds=[](const ZeBuffer& buffer, size_t floats) { return buffer.size()>=floats*sizeof(float); };
  if (!holds(t.projected,channels+inner) || !holds(t.beta_alpha,(2*s.value_heads+15)/16*16) ||
      !holds(t.mixed,channels) || !holds(t.out,inner) || !holds(t.gated,inner))
    return failure("Qwen4: a delta-net scratch buffer is too small");
  if (low && (s.hidden!=2048 || inner!=4096 || !holds(y,4*s.hidden) || !holds(*low,260) ||
              y.size()>UINT32_MAX || low->size()>UINT32_MAX || t.gated.size()>UINT32_MAX ||
              w.out_words.size()>UINT32_MAX || w.out_scales.size()>UINT32_MAX))
    return failure("Qwen4: invalid fused GDN residual projection");
  const bool paired_heads=s.key_heads==16 && s.value_heads==32;
  // Eight SIMD8 rows per group. The first 64 rows project Q8 rates, then 12288 Q5_K rows
  // project Q, K, V and gate. All six surfaces use 32-bit offsets.
  if (paired_heads && s.hidden==2048 && x.size()<=UINT32_MAX && w.qkv_gate.size()<=UINT32_MAX &&
      t.projected.size()<=UINT32_MAX && w.beta_alpha_words.size()<=UINT32_MAX &&
      w.beta_alpha_scales.size()<=UINT32_MAX && t.beta_alpha.size()<=UINT32_MAX) {
    ZERO_CHECK(batch.add("dense_q5k_gdn",inputs_.kernel,{(channels+inner+2*s.value_heads)/8,1,1},{64,1,1},
        {x,w.qkv_gate,t.projected,w.beta_alpha_words,w.beta_alpha_scales,t.beta_alpha}));
  } else {
    ZERO_CHECK(batch.add("gdn_beta_alpha",q8_.kernel,{(2*s.value_heads+15)/16,1,1},{128,1,1},
        {x,w.beta_alpha_words,w.beta_alpha_scales,t.beta_alpha,ZeArg::u32(s.hidden),ZeArg::u32(2*s.value_heads)},false));
    const uint32_t rows=channels+inner;
    ZERO_CHECK(batch.add("dense_q5k_gdn_verify",q5_.kernel,{rows/16,1,1},{width,1,1},
        {x,w.qkv_gate,t.projected,t.projected,ZeArg::u32(s.hidden),ZeArg::u32(rows),ZeArg::u32(rows),ZeArg::u32(1)}));
  }
  ZERO_CHECK(batch.add("gdn_conv",conv_.kernel,{heads,1,1},{128,1,1},
      {t.projected,w.conv,t.mixed,state.history,step,ZeArg::u32(heads),ZeArg::u32(2*s.key_heads),ZeArg::u32(0)}));
  const ZeArg alpha(t.beta_alpha,s.value_heads*sizeof(float));
  if (paired_heads) {
    // Sixteen SIMD8 subgroups advance four adjacent state rows each.
    ZERO_CHECK(batch.add("gdn_decode",paired_.kernel,{width/64,s.value_heads,1},{128,1,1},
        {t.mixed,w.dt,w.a,t.out,state.memory,alpha,t.beta_alpha,step}));
  } else {
    ZERO_CHECK(batch.add("gdn",gdn_.kernel,{width/64,s.value_heads,1},{128,1,1},
        {t.mixed,w.dt,w.a,t.out,state.memory,alpha,t.beta_alpha,step,
         ZeArg::u32(s.value_heads),ZeArg::u32(s.key_heads)}));
  }
  ZERO_CHECK(batch.add("gdn_out",out_.kernel,{(s.value_heads+15)/16,1,1},{128,1,1},
      {t.out,w.norm,ZeArg(t.projected,channels*sizeof(float)),t.gated,step,ZeArg::u32(s.value_heads)}));
  if (low) {
    // Sixteen SIMD8 subgroups each project two channels and update all four residual streams.
    return batch.add("gdn_proj",proj_.kernel,{s.hidden/32,1,1},{128,1,1},
        {t.gated,w.out_words,w.out_scales,y,ZeArg(*low,256*sizeof(float))});
  }
  return batch.add("gdn_proj",q8_.kernel,{(s.hidden+15)/16,1,1},{128,1,1},
      {t.gated,w.out_words,w.out_scales,y,ZeArg::u32(inner),ZeArg::u32(s.hidden)});
}
}
