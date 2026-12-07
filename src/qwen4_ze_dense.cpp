#include "qwen4_ze_dense.hpp"
#include "qwen4_decode.hpp"

#include <cstring>

namespace zero {
Result<size_t> qwen4_ze_block_bytes(GgufType type) {
  if (type!=GgufType::IQ4_XS && type!=GgufType::Q4_K && type!=GgufType::Q5_K && type!=GgufType::Q6_K)
    return failure("Qwen4: no Level Zero kernel for this format",ErrorCode::unsupported);
  ZERO_ASSIGN(bytes,qwen4_row_bytes(type,256));
  return (bytes+3)/4*4;
}

Status qwen4_ze_pack(GgufType type, std::span<const uint8_t> raw, std::span<uint8_t> packed) {
  ZERO_ASSIGN(to,qwen4_ze_block_bytes(type));
  ZERO_ASSIGN(from,qwen4_row_bytes(type,256));
  if (raw.size()%from || packed.size()!=raw.size()/from*to) return failure("Qwen4: packed weight size mismatch");
  for (size_t block=0;block<raw.size()/from;++block) {
    std::memcpy(packed.data()+block*to,raw.data()+block*from,from);
    std::memset(packed.data()+block*to+from,0,to-from);
  }
  return {};
}

Result<const char*> qwen4_ze_kernel(GgufType type) {
  switch (type) {
    case GgufType::IQ4_XS: return "dense_iq4xs";
    case GgufType::Q4_K: return "dense_q4k";
    case GgufType::Q5_K: return "dense_q5k";
    case GgufType::Q6_K: return "dense_q6k";
    default: return failure("Qwen4: no Level Zero kernel for this format",ErrorCode::unsupported);
  }
}

Status qwen4_ze_dense(ZeBatch& batch, const ZeKernel& kernel, const ZeArg& x, const ZeArg& weights, const ZeArg& y,
                      uint32_t k, uint32_t n) {
  if (!k || k%256 || !n) return failure("Qwen4: matrix width must be a multiple of 256");
  // One subgroup of 16 per row (dense_q6k: per two rows), eight subgroups per workgroup.
  const uint32_t rows=kernel.info().name=="dense_q6k"?16:8;
  return batch.add(kernel.info().name,kernel,{(n+rows-1)/rows,1,1},{128,1,1},{x,weights,y,ZeArg::u32(k),ZeArg::u32(n)});
}
}
