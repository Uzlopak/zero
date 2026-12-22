// What `moe_router_m8` computes: y[t * stride + row] = dot(w[row], x[t]) in FP32 for t < m and row < n, where
// x[t] is row t of k floats. n bit 31 says w holds bf16 values (the high halves of FP32 words, read as
// 16-bit elements), which convert exactly. Summation follows the kernel: lane l of the 16-lane subgroup
// accumulates elements i = l, l + 16, ... in order with fma, then the lanes combine as sub_group_reduce_add
// does: b[i] = s[i] + s[i + 8], c[i] = b[i] + b[i + 4], total = (c[0] + c[2]) + (c[1] + c[3]).
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>

namespace zero {
namespace {
float weight(const std::vector<char>& w, bool bf16, size_t index) {
  if (bf16) {
    uint16_t half;
    std::memcpy(&half,w.data()+index*2,2);
    return std::bit_cast<float>(uint32_t(half)<<16);
  }
  float value;
  std::memcpy(&value,w.data()+index*4,4);
  return value;
}

float activation(const std::vector<char>& x, size_t index) {
  float value;
  std::memcpy(&value,x.data()+index*4,4);
  return value;
}
}

Result<std::vector<char>> studio_reference_moe_router_m8(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || spec.outputs.size()!=1) return failure("studio: moe_router_m8 takes x, w, y, m, k, n, stride and outputs y");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]);
  if (x==inputs.end() || w==inputs.end()) return failure("studio: moe_router_m8 needs x and w as inputs");
  ZERO_ASSIGN(m,parse_number<uint32_t>(args[3],"m"));
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[4],"k"));
  ZERO_ASSIGN(n_arg,parse_number<uint32_t>(args[5],"n"));
  ZERO_ASSIGN(stride,parse_number<uint32_t>(args[6],"stride"));
  const bool bf16=n_arg>>31;
  const uint32_t n=n_arg&0x7fffffffu;
  if (m==0 || m>8 || k==0 || k%16 || n==0 || stride<n)
    return failure("studio: moe_router_m8 needs 1 to 8 tokens, k a multiple of 16, and stride at least n");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t written=(size_t(m-1)*stride+n)*4;
  const size_t need_x=size_t(m)*k*4, need_w=size_t(n)*k*(bf16?2:4);
  if (written>size || need_x>x->second.size() || need_w>w->second.size())
    return failure("studio: moe_router_m8 needs its x, w and y buffers to hold m, n and k as given");
  std::vector<char> out(size,0);
  for (uint32_t t=0;t<m;++t) {
    for (uint32_t row=0;row<n;++row) {
      float lane[16]{};
      for (uint32_t i=0;i<k;++i)
        lane[i%16]=std::fma(weight(w->second,bf16,size_t(row)*k+i),activation(x->second,size_t(t)*k+i),lane[i%16]);
      float b[8], c[4];
      for (uint32_t i=0;i<8;++i) b[i]=lane[i]+lane[i+8];
      for (uint32_t i=0;i<4;++i) c[i]=b[i]+b[i+4];
      const float total=(c[0]+c[2])+(c[1]+c[3]);
      std::memcpy(out.data()+(size_t(t)*stride+row)*4,&total,4);
    }
  }
  return out;
}
}
