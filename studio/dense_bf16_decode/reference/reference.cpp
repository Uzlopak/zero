// What `dense_bf16_decode` computes: y[row] = dot(w[row], x) for row < elements, w a BF16 matrix of rows of k values,
// k a multiple of 64; the rest of y stays zero. The sum runs in the kernel's order: lane l of 8 keeps a partial
// over the 64-value chunks and, in each chunk, the blocks i = 0..3 (values 16i + 2l and 16i + 2l + 1, low first),
// each an fma; the eight partials then meet in a tree (4, 2, 1).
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

Result<std::vector<char>> studio_reference_dense_bf16_decode(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=5 || spec.outputs.size()!=1) return failure("studio: dense_bf16_decode takes x, w, y, k and n and outputs y");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]);
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[3],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[4],"n"));
  if (x==inputs.end() || w==inputs.end()) return failure("studio: dense_bf16_decode needs x and w as inputs");
  if (k==0 || k%64 || n!=spec.elements) return failure("studio: dense_bf16_decode needs k a multiple of 64 and elements = n");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  if (size<size_t(n)*4 || x->second.size()<size_t(k)*4 || w->second.size()<size_t(n)*k*2)
    return failure("studio: dense_bf16_decode buffers are too small for k and n");
  std::vector<char> out(size,0);
  for (uint32_t row=0;row<n;++row) {
    float lane[8]={};
    for (uint32_t l=0;l<8;++l)
      for (uint32_t c=0;c<k;c+=64)
        for (uint32_t i=0;i<4;++i)
          for (uint32_t h=0;h<2;++h) {
            const uint32_t v=c+16*i+2*l+h;
            lane[l]=std::fma(bf16(w->second.data()+(size_t(row)*k+v)*2),f32(x->second.data()+size_t(v)*4),lane[l]);
          }
    for (uint32_t step=4;step>=1;step/=2)
      for (uint32_t l=0;l<step;++l) lane[l]+=lane[l+step];
    std::memcpy(out.data()+size_t(row)*4,&lane[0],4);
  }
  return out;
}
}
