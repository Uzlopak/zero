#pragma once
// Fixtures shared by the Qwen4 Level Zero tests.
#include "format/gguf_decode.hpp"
#include "core/test_support.hpp"
#include "ze/buffer.hpp"

#include <cmath>
#include <cstring>
#include <random>
#include <span>
#include <string>
#include <vector>

namespace zero {
// got and want agree to `tolerance` of the largest |want|, or of `floor` if that is larger. Neither may hold a value that
// is not finite: a difference of NaN would be dropped by std::max.
inline void qwen4_test_close(const std::string& what, std::span<const float> got, std::span<const float> want,
    double tolerance=1e-4, double floor=0) {
  test_require(got.size()==want.size(),what+": size mismatch");
  double largest=0, scale=floor;
  for (size_t i=0;i<want.size();++i) {
    test_require(std::isfinite(got[i]) && std::isfinite(want[i]),what+": non-finite value at "+std::to_string(i));
    largest=std::max(largest,std::abs(double(got[i])-want[i]));
    scale=std::max(scale,std::abs(double(want[i])));
  }
  test_require(scale>0 && largest<=tolerance*scale,
      what+": differs by "+std::to_string(largest)+" at scale "+std::to_string(scale));
}
// A shared buffer of `bytes` zero bytes.
inline ZeBuffer qwen4_test_zeros(ZeContext& context, size_t bytes) {
  auto buffer=test_value(ZeBuffer::create(context,bytes));
  std::memset(buffer.mapped(),0,bytes);
  return buffer;
}
// A device buffer of `bytes`, which starts zero-filled.
inline ZeBuffer qwen4_test_device(ZeContext& context, size_t bytes) {
  return test_value(ZeBuffer::create(context,bytes,ZeMemory::device));
}
// What a buffer holds, copied back to the host.
template<class T=uint32_t> std::vector<T> qwen4_test_read(ZeContext& context, const ZeBuffer& buffer) {
  std::vector<T> values(buffer.size()/sizeof(T));
  test_ok(context.copy(values.data(),buffer.mapped(),values.size()*sizeof(T)));
  return values;
}
template<class T> ZeBuffer qwen4_test_upload(ZeContext& context, const std::vector<T>& values) {
  auto buffer=test_value(ZeBuffer::create(context,values.size()*sizeof(T)));
  std::memcpy(buffer.mapped(),values.data(),values.size()*sizeof(T));
  return buffer;
}
inline std::vector<float> qwen4_test_noise(std::mt19937& rng, size_t n, float scale) {
  std::vector<float> v(n);
  for (float& x:v) x=scale*float(int(rng()%2001)-1000)/1000.f;
  return v;
}
// Random quantized blocks with small positive FP16 scales at the given offsets.
inline std::vector<uint8_t> qwen4_test_blocks(std::mt19937& rng, size_t count, size_t bytes,
    std::initializer_list<size_t> scales, float scale) {
  std::vector<uint8_t> raw(count*bytes);
  for (auto& b:raw) b=uint8_t(rng());
  for (size_t at=0;at<raw.size();at+=bytes)
    for (size_t offset:scales) {
      const _Float16 f=_Float16(scale*float(1+rng()%3));
      std::memcpy(raw.data()+at+offset,&f,2);
    }
  return raw;
}
// Rows [first, first+n) of a quantized matrix times x.
inline std::vector<float> qwen4_test_mul(GgufType type, std::span<const uint8_t> w, std::span<const float> x, size_t n,
    size_t first=0) {
  const size_t bytes=test_value(gguf_row_bytes(type,x.size()));
  std::vector<float> row(x.size()), y(n);
  for (size_t r=0;r<n;++r) {
    test_ok(gguf_decode_row(type,w.subspan((first+r)*bytes,bytes),row));
    double sum=0;
    for (size_t i=0;i<x.size();++i) sum+=double(row[i])*x[i];
    y[r]=float(sum);
  }
  return y;
}
}
