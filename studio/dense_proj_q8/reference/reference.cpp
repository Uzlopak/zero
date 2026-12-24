// What `dense_proj_q8` computes: y[r] = the dot product of row r of n Q8_0 rows of k int8 weights with x, for r < n.
// The rows come in tiles of eight (studio/q8_rows.hpp). Put in order, row r has k/16 panels of 16 int8 weights; panel
// P = r * (k/16) + p holds weights P*16 .. P*16+15 and takes the half scale at index P/2 (one scale per 32 weights). Lane l of the 16 sums the
// panels p = l, l+16, ... in order. Per panel the products go in the order of the kernel's chain: elements 7..4,
// 3..0, 11..8, 15..12, the first a plain product and the rest fused multiply-adds. Each lane then does
// s = fma(product, scale, s), and the 16 lane sums combine in the fixed sum16 order.
#include "studio/q8_rows.hpp"
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
namespace {
constexpr int chain[16]={7,6,5,4,3,2,1,0,11,10,9,8,15,14,13,12};

float half_at(const std::vector<char>& bytes, size_t index) {
  _Float16 value;
  std::memcpy(&value,bytes.data()+index*2,2);
  return float(value);
}
}

Result<std::vector<char>> studio_reference_dense_proj_q8(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=6 || spec.outputs.size()!=1) return failure("studio: dense_proj_q8 takes x, words, scales, y, k and n and outputs y");
  const auto x=inputs.find(args[0]), words=inputs.find(args[1]), scales=inputs.find(args[2]);
  if (x==inputs.end() || words==inputs.end() || scales==inputs.end())
    return failure("studio: dense_proj_q8 needs x, words and scales as inputs");
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[4],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[5],"n"));
  if (k==0 || k%256 || n==0) return failure("studio: dense_proj_q8 needs k a multiple of 256 and n > 0");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t panels=k/16;
  if (size<size_t(n)*4 || x->second.size()<size_t(k)*4 || words->second.size()<studio_q8_stored(n)*k ||
      scales->second.size()<studio_q8_stored(n)*k/16)
    return failure("studio: dense_proj_q8 buffers are too small for k and n");
  const auto weights=studio_q8_rows(words->second,n,k), halves=studio_q8_row_scales(scales->second,n,k);
  std::vector<char> out(size,0);
  for (size_t r=0;r<n;++r) {
    float lanes[16];
    for (size_t lane=0;lane<16;++lane) {
      float sum=0.f;
      for (size_t p=lane;p<panels;p+=16) {
        const size_t panel=r*panels+p;
        float xs[16];
        std::memcpy(xs,x->second.data()+p*16*4,64);
        const auto weight=[&](int e) { return float(int8_t(weights[panel*16+size_t(e)])); };
        float product=weight(chain[0])*xs[chain[0]];
        for (int i=1;i<16;++i) product=std::fma(weight(chain[i]),xs[chain[i]],product);
        sum=std::fma(product,half_at(halves,panel/2),sum);
      }
      lanes[lane]=sum;
    }
    const float low=((lanes[0]+lanes[1])+(lanes[2]+lanes[3]))+((lanes[4]+lanes[5])+(lanes[6]+lanes[7]));
    const float total=low+(((lanes[8]+lanes[9])+(lanes[10]+lanes[11]))+((lanes[12]+lanes[13])+(lanes[14]+lanes[15])));
    std::memcpy(out.data()+r*4,&total,4);
  }
  return out;
}
}
