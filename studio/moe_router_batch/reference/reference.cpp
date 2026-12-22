// What `moe_router_batch` computes: y[t * stride + r] = dot(w[r], x[t]) in FP32 for t < m and r < n; the rest of
// y stays zero. Bit 31 of n is set when w holds the high 16 bits of each FP32 weight (16-bit words), else w is FP32.
// The sum follows the kernel's order: lane l adds the products of elements l, l + 16, ... with fused multiply-add
// from zero, then the lanes combine as (l + (l + 8)), then with the +4 partner, then (0 + 2) + (1 + 3).
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>

namespace zero {
namespace {
float element(const std::vector<char>& bytes, size_t i, bool high) {
  if (high) {
    uint16_t bits;
    std::memcpy(&bits,bytes.data()+i*2,2);
    return std::bit_cast<float>(uint32_t(bits)<<16);
  }
  float value;
  std::memcpy(&value,bytes.data()+i*4,4);
  return value;
}
}

Result<std::vector<char>> studio_reference_moe_router_batch(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || spec.outputs.size()!=1) return failure("studio: moe_router_batch takes x, w, y, m, k, n, stride and outputs y");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]);
  ZERO_ASSIGN(m,parse_number<uint32_t>(args[3],"m"));
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[4],"k"));
  ZERO_ASSIGN(encoded,parse_number<uint32_t>(args[5],"n"));
  ZERO_ASSIGN(stride,parse_number<uint32_t>(args[6],"stride"));
  const bool high=encoded>>31;
  const uint32_t n=encoded&0x7fffffffu;
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  if (x==inputs.end() || w==inputs.end() || k==0 || k%16!=0 || stride<n || spec.elements!=size_t(m)*n)
    return failure("studio: moe_router_batch needs x and w, k a multiple of 16, stride >= n and elements = m * n");
  const size_t wide=high?2:4;
  if (x->second.size()<size_t(m)*k*4 || w->second.size()<size_t(n)*k*wide)
    return failure("studio: moe_router_batch: x holds m * k floats, w holds n * k weights");
  if (size<(size_t(m)-1)*stride*4+size_t(n)*4 && m>0)
    return failure("studio: moe_router_batch: y is too small for m rows of stride");
  std::vector<char> out(size,0);
  for (uint32_t t=0;t<m;++t)
    for (uint32_t r=0;r<n;++r) {
      float lane[16]={};
      for (uint32_t i=0;i<k;i+=16)
        for (uint32_t l=0;l<16;++l)
          lane[l]=std::fma(element(w->second,size_t(r)*k+i+l,high),element(x->second,size_t(t)*k+i+l,false),lane[l]);
      float half[8],quarter[4];
      for (uint32_t l=0;l<8;++l) half[l]=lane[l]+lane[l+8];
      for (uint32_t l=0;l<4;++l) quarter[l]=half[l]+half[l+4];
      const float total=(quarter[0]+quarter[2])+(quarter[1]+quarter[3]);
      std::memcpy(out.data()+(size_t(t)*stride+r)*4,&total,4);
    }
  return out;
}
}
