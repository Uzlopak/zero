#include "layers/ple.hpp"
#include "layers/need.hpp"

#include <array>
#include <cmath>

namespace zero {
namespace {
enum Kernel { decode, bf16, gate, conv, count };
std::array<const char*,count> names(GgufType type) {
  const char* const chosen[]={qwen4_ple_decoder(type),"dense_bf16_decode","ple_gate","ple_conv_decode"};  // by Kernel
  static_assert(std::size(chosen)==count);
  return std::to_array(chosen);
}
}
Result<Qwen4ZePle> Qwen4ZePle::create(ZeContext& context, const std::string& directory, GgufType type) {
  if (type!=GgufType::Q8_0 && type!=GgufType::BF16) return failure("Qwen4: unsupported engram format");
  Qwen4ZePle ple;
  ple.type_=type;
  ZERO_ASSIGN(kernels,qwen4_load_kernels(context,directory,names(type)));
  ple.kernels_=std::move(kernels);
  return ple;
}

Status Qwen4ZePle::record(ZeBatch& batch, const Qwen4ZePleShape& s, const ZeBuffer& residual, const ZeBuffer& rows,
                          const Weights& w, const ZeBuffer& history, const Scratch& t) const {
  if (!s.hidden || s.hidden%128 || !s.streams || s.streams>UINT32_MAX/s.hidden || s.taps<2 || !s.dilation ||
      !(s.epsilon>0.f) || !std::isfinite(s.epsilon))
    return failure("Qwen4: unsupported engram shape");
  ZERO_ASSIGN(bytes,gguf_row_bytes(type_,s.hidden));
  if (rows.size()!=bytes) return failure("Qwen4: engram row buffer size mismatch");
  const auto labels=names(type_);
  const uint32_t wide=s.hidden*s.streams;
  const uint64_t h=s.hidden, w4=uint64_t(wide)*4;
  ZERO_CHECK(qwen4_ze_need("engram",{{"residual",residual,w4},{"key matrix",w.key,qwen4_ze_bytes(wide,h,2)},
      {"value matrix",w.value,qwen4_ze_bytes(h,h,2)},{"key norm",w.norm_key,w4},{"query norm",w.norm_query,w4},
      {"conv norm",w.norm_conv,w4},{"conv",w.conv,qwen4_ze_bytes(wide,s.taps,4)},
      {"history",history,qwen4_ze_bytes(uint64_t(s.taps-1)*s.dilation,w4)},{"embedding",t.embedding,h*4},
      {"key",t.key,w4},{"value",t.value,h*4},{"gated",t.gated,w4},{"normed",t.normed,w4}}));
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto add=[&](Kernel k, uint32_t groups, std::initializer_list<ZeArg> args, bool wait=true) {
    return batch.add(labels[k],kernels_[k].kernel,{groups,1,1},{128,1,1},args,wait);
  };
  ZERO_CHECK(add(decode,s.hidden/128,{rows,t.embedding,u(s.hidden)}));
  // The two projections are independent: they run side by side, one barrier after them.
  ZERO_CHECK(add(bf16,(wide+31)/32,{t.embedding,w.key,t.key,u(s.hidden),u(wide)},false));
  ZERO_CHECK(add(bf16,(s.hidden+31)/32,{t.embedding,w.value,t.value,u(s.hidden),u(s.hidden)}));
  ZERO_CHECK(batch.add(labels[gate],kernels_[gate].kernel,{s.streams,1,1},{64,1,1},
      {t.key,residual,t.value,t.gated,t.normed,w.norm_key,w.norm_query,w.norm_conv,u(s.hidden),ZeArg::f32(s.epsilon),u(s.streams)}));
  return add(conv,wide/128,{t.normed,t.gated,w.conv,history,residual,u(wide),u(s.taps),u(s.dilation)});
}
}
