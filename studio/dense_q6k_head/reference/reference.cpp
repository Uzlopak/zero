// What `dense_q6k_head` computes: y[r] = sum over i < k of w[r][i] * x[i] for r < n, with k a multiple of 256 and w a
// Q6_K row of k/256 blocks, each 212 bytes (210 in GGUF, padded): 128 bytes of low nibbles, 64 bytes of top bit pairs,
// 16 int8 scales, then d (half) and 2 padding bytes. Element 128h + 32p + j of a block (half h, quarter p, j < 32) has
// the 6-bit code nibble | (top bits << 4): the nibble is the low half of byte 64h + 32(p % 2) + j for p < 2 and the high
// half for p >= 2, and the top bits are bits 2p, 2p + 1 of byte 128 + 32h + j. Its weight is
// d * scale[(128h + 32p + j) / 16] * (code - 32).
// The sum follows the shipped kernel: lane l of eight takes j = 4l..4l+3 of each quarter. Its dot over those four
// channels is a product of the last channel, then fused multiply-adds of the earlier ones. Each quarter's dot is
// multiplied by its scale and added with a fused multiply-add, quarter after quarter and block after block.
// sub_group_reduce_add: a_i = l_i + l_(i+4), then (a0 + a2) + (a1 + a3).
// y beyond n is not written and stays zero.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
constexpr size_t kBlockBytes=212;
constexpr unsigned kLanes=8;

float load_float(const char* at) {
  float value;
  std::memcpy(&value,at,4);
  return value;
}

float load_half(const unsigned char* at) {
  uint16_t bits;
  std::memcpy(&bits,at,2);
  return static_cast<float>(std::bit_cast<std::float16_t>(bits));
}

// The 6-bit code of element e (0..255) of a block.
unsigned code_of(const unsigned char* block, unsigned e) {
  const unsigned h=e/128, p=(e%128)/32, j=e%32;
  const unsigned byte=block[64*h+32*(p%2)+j];
  const unsigned low=p<2 ? byte&15u : byte>>4;
  const unsigned top=(block[128+32*h+j]>>(2*p))&3u;
  return low|(top<<4);
}
}

Result<std::vector<char>> studio_reference_dense_q6k_head(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=6 || spec.outputs.size()!=1) return failure("studio: dense_q6k_head takes x, weights, y, k, n, best and outputs y");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]);
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[3],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[4],"n"));
  if (x==inputs.end() || w==inputs.end()) return failure("studio: dense_q6k_head needs x and weights as inputs");
  if (!k || k%256 || !n || spec.elements!=n) return failure("studio: dense_q6k_head needs k a multiple of 256 and elements = n");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t blocks=k/256;
  if (size<size_t(n)*4 || x->second.size()<size_t(k)*4 || w->second.size()<size_t(n)*blocks*kBlockBytes)
    return failure("studio: dense_q6k_head buffers are too small for k and n");
  std::vector<char> out(size,0);
  const auto* weights=reinterpret_cast<const unsigned char*>(w->second.data());
  for (uint32_t r=0;r<n;++r) {
    const unsigned char* row=weights+size_t(r)*blocks*kBlockBytes;
    float lanes[kLanes]={};
    for (size_t b=0;b<blocks;++b) {
      const unsigned char* block=row+b*kBlockBytes;
      const float d=load_half(block+208);
      for (unsigned h=0;h<2;++h)
        for (unsigned p=0;p<4;++p)
          for (unsigned l=0;l<kLanes;++l) {
            const unsigned first=128*h+32*p+4*l;
            const float scale=d*float(static_cast<int8_t>(block[192+first/16]));
            float dot=0.f;
            for (int c=3;c>=0;--c) {
              const float xv=load_float(x->second.data()+(b*256+first+c)*4);
              const float wq=float(int(code_of(block,first+c))-32);
              dot=c==3 ? wq*xv : std::fma(wq,xv,dot);
            }
            lanes[l]=std::fma(dot,scale,lanes[l]);
          }
    }
    float pair[4];
    for (unsigned i=0;i<4;++i) pair[i]=lanes[i]+lanes[i+4];
    const float total=(pair[0]+pair[2])+(pair[1]+pair[3]);
    std::memcpy(out.data()+size_t(r)*4,&total,4);
  }
  return out;
}
}
