// What `dense_bf16_prefill` computes: y[token * n + row] = dot(w[row], x[token]) for token < m and row < n, w a BF16
// matrix of n rows of k values and x m rows of k floats, k a multiple of 16; the rest of y stays zero.
// Each output sums in the kernel's order: lane l of 16 keeps an fma chain over the values 16c + l for c = 0, 1, ...,
// and the sixteen partials meet in a tree (lane l += lane l + 8, then 4, 2, 1).
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
namespace {
float bf16(const char* p) {
  uint32_t bits=uint32_t(uint8_t(p[0]))|uint32_t(uint8_t(p[1]))<<8;
  bits<<=16;
  float v;
  std::memcpy(&v,&bits,4);
  return v;
}
float f32(const char* p) {
  float v;
  std::memcpy(&v,p,4);
  return v;
}
}

Result<std::vector<char>> studio_reference_dense_bf16_prefill(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=6 || spec.outputs.size()!=1) return failure("studio: dense_bf16_prefill takes x, w, y, m, k and n and outputs y");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]);
  ZERO_ASSIGN(m,parse_number<uint32_t>(args[3],"m"));
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[4],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[5],"n"));
  if (x==inputs.end() || w==inputs.end()) return failure("studio: dense_bf16_prefill needs x and w as inputs");
  if (m==0 || k==0 || k%16 || size_t(m)*n!=spec.elements) return failure("studio: dense_bf16_prefill needs k a multiple of 16 and elements = m * n");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  if (size<size_t(m)*n*4 || x->second.size()<size_t(m)*k*4 || w->second.size()<size_t(n)*k*2)
    return failure("studio: dense_bf16_prefill buffers are too small for m, k and n");
  std::vector<char> out(size,0);
  for (uint32_t token=0;token<m;++token)
    for (uint32_t row=0;row<n;++row) {
      float lane[16]={};
      for (uint32_t c=0;c<k;c+=16)
        for (uint32_t l=0;l<16;++l)
          lane[l]=std::fma(bf16(w->second.data()+(size_t(row)*k+c+l)*2),f32(x->second.data()+(size_t(token)*k+c+l)*4),lane[l]);
      for (uint32_t step=8;step>=1;step/=2)
        for (uint32_t l=0;l<step;++l) lane[l]+=lane[l+step];
      std::memcpy(out.data()+(size_t(token)*n+row)*4,&lane[0],4);
    }
  return out;
}
}
