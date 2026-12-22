// What `moe_router_block` computes: y[row] = dot(w[row], x) for rows < n, the router and shared-gate dot products.
// Bit 31 of n selects BF16 weights, each the high half of an FP32 word, with k a multiple of 128.
// The kernel fuses each multiply-add and keeps 16 lane partial sums: lane l takes i = l, l+16, ... in order.
// The lanes then reduce as the subgroup does: l + (l+8), then +4, +2, and finally lane 0 + lane 1.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_moe_router_block(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=5 || spec.outputs.size()!=1) return failure("studio: moe_router_block takes x, w, y, k, n and outputs y");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]);
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[3],"k"));
  ZERO_ASSIGN(n_arg,parse_number<uint32_t>(args[4],"n"));
  const bool bf16=n_arg>>31;
  const uint32_t n=n_arg&0x7fffffffu;
  if (x==inputs.end() || w==inputs.end()) return failure("studio: moe_router_block needs x and w as inputs");
  if (k==0 || k%16!=0 || (bf16 && k%128!=0)) return failure("studio: moe_router_block needs k a multiple of 16 (of 128 for BF16)");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t weight_bytes=size_t(n)*k*(bf16?2:4);
  if (spec.elements!=n || size_t(n)*4>size || size_t(k)*4>x->second.size() || weight_bytes>w->second.size())
    return failure("studio: moe_router_block needs elements = n, with y, x and w large enough");
  std::vector<char> out(size,0);
  for (uint32_t row=0;row<n;++row) {
    float lane[16]={};
    for (uint32_t i=0;i<k;++i) {
      const size_t at=size_t(row)*k+i;
      float weight,activation;
      if (bf16) {
        uint16_t bits;
        std::memcpy(&bits,w->second.data()+at*2,2);
        const uint32_t word=uint32_t(bits)<<16;
        std::memcpy(&weight,&word,4);
      } else {
        std::memcpy(&weight,w->second.data()+at*4,4);
      }
      std::memcpy(&activation,x->second.data()+size_t(i)*4,4);
      float& sum=lane[i%16];
      sum=std::fma(weight,activation,sum);
    }
    for (uint32_t l=0;l<8;++l) lane[l]+=lane[l+8];
    for (uint32_t l=0;l<4;++l) lane[l]+=lane[l+4];
    for (uint32_t l=0;l<2;++l) lane[l]+=lane[l+2];
    const float total=lane[0]+lane[1];
    std::memcpy(out.data()+size_t(row)*4,&total,4);
  }
  return out;
}
}
