// What `moe_q4k_f16` computes: for each expert e and each list entry p < counts[e], the entry's output row
// y[order[e * capacity + p]] holds, for every column r < n, the dot product of Q4_K weight row e * n + r with the
// entry's k FP16 activations, accumulated in the kernel's order. Other rows of y stay zero.
// Layouts (the kernel's ABI): weights hold 1152 bytes per 256 values of each group of eight rows: u16 d[8] at 0,
// u16 dmin[8] at 16, u32 scale words px, py, pz at 32, 64, 96 (one word per lane), then the nibbles of
// sub-blocks 2p and 2p+1 in u32 words at 128 + 256p. Lane l's word i is at 128 + 256p + 4 * (8i + l).
// Sub-block j = g % 8 of super-block g / 8 takes its 6-bit scale and minimum from the packed bytes, and its
// 32 values are the low (j even) or high (j odd) nibbles of bytes 0..31 of word group p = j / 2, in byte order.
// The activations of list entries are tiles of eight entries from starts[e] (a multiple of eight): per step of 32
// values, entry i holds its values 0..15 at half 16 * i and 16..31 at half 128 + 16 * i (moe_tile_f16).
#include "studio/dpas.hpp"
#include "studio/reference.hpp"
#include <cmath>
#include <cstdint>
#include <cstring>

namespace zero {
namespace {
float half_to_float(uint16_t h) {
  const int exp=(h>>10)&31, mant=h&1023;
  float v;
  if (exp==0) v=std::ldexp(float(mant),-24);
  else if (exp==31) v=mant ? NAN : INFINITY;
  else v=std::ldexp(float(mant|1024),exp-25);
  return h&0x8000 ? -v : v;
}
uint32_t word_at(const std::vector<char>& bytes, size_t at) {
  uint32_t v;
  std::memcpy(&v,bytes.data()+at,4);
  return v;
}
uint16_t half_at(const std::vector<char>& bytes, size_t at) {
  uint16_t v;
  std::memcpy(&v,bytes.data()+at,2);
  return v;
}
struct ScaleMin { uint32_t step, minimum; };
// Q4_K's scale and minimum of sub-block j from the three packed words of one lane: bytes 0..3 of px hold
// the low six bits of sub-blocks 0..3's scales, py the minima; sub-blocks 4..7 take their low four bits from
// pz and their top two bits from the top of px and py.
ScaleMin scale_min(uint32_t px, uint32_t py, uint32_t pz, uint32_t j) {
  if (j<4) return {(px>>(8*j))&63u,(py>>(8*j))&63u};
  const uint32_t s=8*(j-4), byte=(pz>>s)&255u;
  return {(byte&15u)|((((px>>s)>>6)&3u)<<4), (byte>>4)|((((py>>s)>>6)&3u)<<4)};
}
}

Result<std::vector<char>> studio_reference_moe_q4k_f16(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=9 || spec.outputs.size()!=1) return failure("studio: moe_q4k_f16 takes words, weights, counts, order, starts, y, k, n, capacity and outputs y");
  const auto found=[&](size_t i)->const std::vector<char>* {
    const auto it=inputs.find(args[i]);
    return it==inputs.end() ? nullptr : &it->second;
  };
  const auto *words=found(0), *weights=found(1), *counts=found(2), *order=found(3), *starts=found(4);
  if (!words || !weights || !counts || !order || !starts) return failure("studio: moe_q4k_f16 needs its input buffers");
  size_t y_size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) y_size=buffer.bytes;
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[6],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[7],"n"));
  ZERO_ASSIGN(capacity,parse_number<uint32_t>(args[8],"capacity"));
  if (k==0 || k%256 || n==0 || n%256 || capacity==0 || capacity%8) return failure("studio: moe_q4k_f16 needs k and n multiples of 256 and capacity a multiple of 8");
  const size_t experts=spec.stages.front().launch.grid[2];
  const size_t group_bytes=size_t(k/256)*1152, rows=y_size/(size_t(n)*4);
  if (counts->size()<experts*4 || starts->size()<experts*4 || order->size()<experts*capacity*4 || weights->size()<experts*(n/8)*group_bytes || y_size%(size_t(n)*4))
    return failure("studio: moe_q4k_f16 buffers are smaller than its grid covers");
  std::vector<char> out(y_size,0);
  for (size_t e=0;e<experts;++e) {
    const uint32_t count=word_at(*counts,4*e), start=word_at(*starts,4*e);
    if (count>capacity) return failure("studio: moe_q4k_f16 count exceeds capacity");
    if (count==0) continue;
    const size_t tiles_end=size_t(start)+8*((count+7)/8);
    if (tiles_end*k*2>words->size()) return failure("studio: moe_q4k_f16 activation tiles exceed words");
    for (uint32_t p=0;p<count;++p) {
      const uint32_t id=word_at(*order,4*(e*capacity+p));
      if (id>=rows) return failure("studio: moe_q4k_f16 output row exceeds y");
      const uint32_t entry=p%8;
      const size_t tile=size_t(start)+8*(p/8);
      for (uint32_t r=0;r<n;++r) {
        const uint32_t row=uint32_t(e)*n+r, lane=row%8;
        const size_t group=(size_t(row)/8)*group_bytes;
        float acc=0.f;
        for (uint32_t g=0;g<k/32;++g) {
          const uint32_t j=g%8;
          const size_t block=group+size_t(g/8)*1152;
          const float d=half_to_float(half_at(*weights,block+2*lane));
          const float dmin=half_to_float(half_at(*weights,block+16+2*lane));
          const ScaleMin sm=scale_min(word_at(*weights,block+32+4*lane),word_at(*weights,block+64+4*lane),word_at(*weights,block+96+4*lane),j);
          const float scale=d*float(sm.step), offset=-dmin*float(sm.minimum);
          uint32_t nibbles[8];
          for (uint32_t i=0;i<8;++i) nibbles[i]=word_at(*weights,block+128+(j/2)*256+4*(8*i+lane));
          // Products are FP16 times FP16 (exact), summed in the matrix engine's chain: the first 16 values, then the next 16.
          float qv[32], xv[32];
          for (uint32_t hi=0;hi<2;++hi)
            for (uint32_t kk=0;kk<16;++kk) {
              const uint32_t kl=16*hi+kk;
              const float q=float((nibbles[kl/4]>>(8*(kl%4)+4*(j&1)))&15u);
              const size_t at=tile*k+g*256+hi*128+16*entry+kk;
              if (2*at+2>words->size()) return failure("studio: moe_q4k_f16 activation index out of range");
              qv[kl]=q;
              xv[kl]=half_to_float(half_at(*words,2*at));
            }
          const float prod=Dpas::add32(0.f,xv,qv), total=Dpas::add32(0.f,xv,kDpasOnes);
          acc=std::fma(prod,scale,acc);
          acc=std::fma(total,offset,acc);
        }
        std::memcpy(out.data()+(size_t(id)*n+r)*4,&acc,4);
      }
    }
  }
  return out;
}
}
