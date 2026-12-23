#include "layers/ple.hpp"

#include <array>
#include <cmath>

namespace zero {
namespace {
enum Kernel { decode, bf16, norm, gate, conv, count };
std::array<const char*,count> names(GgufType type) {
  return {qwen4_ple_decoder(type),"ple_bf16","hc_norm","ple_gate","ple_conv"};
}
}
Result<Qwen4ZePle> Qwen4ZePle::create(ZeContext& context, const std::string& directory, GgufType type) {
  if (type!=GgufType::Q8_0 && type!=GgufType::BF16) return failure("Qwen4: unsupported engram format");
  Qwen4ZePle ple;
  ple.type_=type;
  for (const char* name:names(type)) {
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,name));
    ple.kernels_.push_back(std::move(kernel));
  }
  return ple;
}

Status Qwen4ZePle::record(ZeBatch& batch, const Qwen4ZePleShape& s, const ZeBuffer& residual, const ZeBuffer& rows,
                          const Weights& w, const ZeBuffer& history, const Scratch& t) const {
  if (!s.hidden || s.hidden%128 || !s.streams || s.streams>UINT32_MAX/s.hidden || s.taps<2 || !s.dilation ||
      !(s.epsilon>0.f) || !std::isfinite(s.epsilon))
    return failure("Qwen4: unsupported engram shape");
  ZERO_ASSIGN(bytes,qwen4_row_bytes(type_,s.hidden));
  if (rows.size()!=bytes) return failure("Qwen4: engram row buffer size mismatch");
  const auto labels=names(type_);
  const uint32_t wide=s.hidden*s.streams;
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto add=[&](Kernel k, uint32_t groups, std::initializer_list<ZeArg> args, bool wait=true) {
    return batch.add(labels[k],kernels_[k].kernel,{groups,1,1},{128,1,1},args,wait);
  };
  const auto normed=[&](const ZeBuffer& in, const ZeBuffer& weight, const ZeBuffer& out) {
    return batch.add(labels[norm],kernels_[norm].kernel,{s.streams,1,1},{32,1,1},
        {in,weight,out,u(s.hidden),ZeArg::f32(s.epsilon),u(s.streams)});
  };
  ZERO_CHECK(add(decode,s.hidden/128,{rows,t.embedding,u(s.hidden)}));
  // The two projections and the residual's norm are independent: they run side by side, one barrier after them.
  ZERO_CHECK(add(bf16,(wide+31)/32,{t.embedding,w.key,t.key,u(s.hidden),u(wide)},false));
  ZERO_CHECK(add(bf16,(s.hidden+31)/32,{t.embedding,w.value,t.value,u(s.hidden),u(s.hidden)},false));
  ZERO_CHECK(normed(residual,w.norm_query,t.query));
  ZERO_CHECK(normed(t.key,w.norm_key,t.key_normed));
  ZERO_CHECK(add(gate,s.streams,{t.key_normed,t.query,t.value,t.gated,u(s.hidden),u(s.streams)}));
  ZERO_CHECK(normed(t.gated,w.norm_conv,t.normed));
  return add(conv,wide/128,{t.normed,t.gated,w.conv,history,residual,u(wide),u(s.taps),u(s.dilation)});
}
}
