// What `dense_q5k_verify` computes: for each token t < live (at most eight, one tile of the FP16 activation pack),
// y[t*n + r] = sum over i < 2048 of w[r][i] * (hi[t][i] + lo[t][i]) for r < n. hi and lo are the FP16 value and the FP16
// rounding error of the activation, read from x16 and x16lo in the tile layout of f16_pack_tiled: channel c is half c&1
// of word (c/2/16)*128 + (c/2%16/8)*64 + t*8 + c/2%8. A Q5_K row is eight blocks of 176 bytes: d and dmin (half), 12 bytes
// of 6-bit scales and minimums, 32 bytes of fifth bits, 128 bytes of nibbles. Value i of sub-block j (32 values, channels
// b*256+j*32+i) is w = d*scale_j*q - dmin*min_j with q = nibble + 16 * fifth bit.
// The sum follows the shipped asm: per sub-block, P = sum of q*(hi+lo) and M = sum of (hi+lo) accumulate as dot products
// on the matrix engine, then acc = fma(d*scale_j, P, acc) and acc = fma(-dmin*min_j, M, acc). The order of the sixteen
// products inside one dpas is not documented; this reference adds them in ascending channel order, the two 16-channel
// hi chunks before the two lo chunks in P, and keeps the hi and lo sums of M apart.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>
#include <vector>

namespace zero {
namespace {
constexpr size_t kBlock=176;
constexpr uint32_t kBlocks=8;   // 2048 channels
constexpr uint32_t kTokens=8;   // one tile
constexpr uint32_t kChannels=2048;

float half_at(const unsigned char* p) {
  uint16_t bits;
  std::memcpy(&bits,p,2);
  return static_cast<float>(std::bit_cast<std::float16_t>(bits));
}

float half_index(const char* data, size_t index) {
  uint16_t bits;
  std::memcpy(&bits,data+index*2,2);
  return static_cast<float>(std::bit_cast<std::float16_t>(bits));
}

// The 6-bit scale and minimum of sub-block j from the 12 packed bytes.
void scale_min(const unsigned char* s, unsigned j, uint32_t& scale, uint32_t& minimum) {
  if (j<4) {
    scale=s[j]&63u;
    minimum=s[j+4]&63u;
  } else {
    scale=(s[j+4]&15u)|((s[j-4]>>6)<<4);
    minimum=(s[j+4]>>4)|((s[j]>>6)<<4);
  }
}

// Index, in 16-bit values, of channel c of token t in the eight-token tile written by f16_pack_tiled.
size_t tile_index(uint32_t t, uint32_t c) {
  const uint32_t pair=c/2;
  const size_t word=(pair/16)*128+(pair%16/8)*64+(t%kTokens)*8+pair%8;
  return word*2+(c&1);
}
}

Result<std::vector<char>> studio_reference_dense_q5k_verify(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=6 || spec.outputs.size()!=1) return failure("studio: dense_q5k_verify takes x16, x16lo, weights, y, n, live and outputs y");
  const auto hi=inputs.find(args[0]), lo=inputs.find(args[1]), w=inputs.find(args[2]);
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[4],"n"));
  ZERO_ASSIGN(live,parse_number<uint32_t>(args[5],"live"));
  if (hi==inputs.end() || lo==inputs.end() || w==inputs.end()) return failure("studio: dense_q5k_verify needs x16, x16lo and weights as inputs");
  if (!n || n%32 || live==0 || live>kTokens || spec.elements!=n) return failure("studio: dense_q5k_verify needs n a multiple of 32, live 1..8 and elements = n");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t tile_bytes=size_t(kTokens)*kChannels*2;
  if (size<size_t(live)*n*4 || hi->second.size()<tile_bytes || lo->second.size()<tile_bytes
      || w->second.size()<size_t(n)*kBlocks*kBlock)
    return failure("studio: dense_q5k_verify buffers are too small for n and live");
  // The activations of the live tokens as floats, hi and lo, channel-major per token.
  std::vector<float> hv(size_t(live)*kChannels), lv(size_t(live)*kChannels);
  for (uint32_t t=0;t<live;++t)
    for (uint32_t c=0;c<kChannels;++c) {
      hv[size_t(t)*kChannels+c]=half_index(hi->second.data(),tile_index(t,c));
      lv[size_t(t)*kChannels+c]=half_index(lo->second.data(),tile_index(t,c));
    }
  std::vector<char> out(size,0);
  const auto* weights=reinterpret_cast<const unsigned char*>(w->second.data());
  for (uint32_t r=0;r<n;++r) {
    float acc[kTokens]={};
    for (uint32_t b=0;b<kBlocks;++b) {
      const unsigned char* blk=weights+(size_t(r)*kBlocks+b)*kBlock;
      const float d=half_at(blk), dmin=half_at(blk+2);
      for (uint32_t j=0;j<8;++j) {
        uint32_t scale, minimum;
        scale_min(blk+4,j,scale,minimum);
        const float ds=d*float(scale), dm=dmin*float(minimum);
        unsigned q[32];
        for (uint32_t i=0;i<32;++i) {
          const unsigned byte=blk[48+32*(j/2)+i];
          const unsigned nibble=(j&1)?byte>>4:byte&15u;
          q[i]=nibble|(((blk[16+i]>>j)&1u)<<4);
        }
        const size_t base=size_t(b)*256+j*32;
        for (uint32_t t=0;t<live;++t) {
          const float* h=&hv[size_t(t)*kChannels+base];
          const float* l=&lv[size_t(t)*kChannels+base];
          float P=0.f, Mhi=0.f, Mlo=0.f;
          for (uint32_t i=0;i<32;++i) P+=float(q[i])*h[i];
          for (uint32_t i=0;i<32;++i) P+=float(q[i])*l[i];
          for (uint32_t i=0;i<32;++i) Mhi+=h[i];
          for (uint32_t i=0;i<32;++i) Mlo+=l[i];
          const float M=Mhi+Mlo;
          acc[t]=std::fma(ds,P,acc[t]);
          acc[t]=std::fma(-dm,M,acc[t]);
        }
      }
    }
    for (uint32_t t=0;t<live;++t)
      std::memcpy(out.data()+(size_t(t)*n+r)*4,&acc[t],4);
  }
  return out;
}
}
