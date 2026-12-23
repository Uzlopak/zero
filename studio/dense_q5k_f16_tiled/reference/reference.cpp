// What `dense_q5k_f16_tiled` computes: y[t * n + r] = sum over k of x[t][k] * W[r][k] for the m tokens and n rows,
// where W is the Q5_K weight matrix and x is the activation, given as two FP16 halves per value: the rounded
// value (x16) and its rounding error (x16lo). Each 256-value block of a row is 176 bytes: f16 d and dmin, 12 bytes
// of 6-bit scales and minimums, 32 bytes of fifth bits, 128 bytes of nibbles. Sub-block j (32 values) has the
// scale sc_j and minimum m_j, and W = d * sc_j * q - dmin * m_j with the 5-bit q of each value.
// The activations are tiled: tokens in groups of 8, and each 32-value step holds, per tile, 16 words per token
// (channels 0..15, then 16..31), with word l of a token holding channels 2l and 2l+1.
// Order of operations, as the kernel's assembly does it: the products of values and then errors are summed into
// one accumulator per sub-block (values' low then high halves, then errors'), the sums of the values and of the
// errors give the total of the sub-block, and each sub-block is added with two fused multiply-adds, scale then
// offset. add16() groups the 16 products of a matrix instruction as the Arc 140T does, measured with compare/tree.cpp.
#include "studio/reference.hpp"
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>
#include <vector>

namespace zero {
namespace {
float half_at(const char* at) {
  uint16_t bits;
  std::memcpy(&bits,at,2);
  return static_cast<float>(std::bit_cast<std::float16_t>(bits));
}

// One FP16 matrix instruction: two sums of pairs, each pair added exactly and rounded once. The first starts from the
// value so far and takes channels 0-1, 4-5, 8-9, 12-13; the other starts from zero and takes the rest.
float add16(float sum, const float* x, const float* w) {
  float other=0.f;
  const auto pair=[&](float to, size_t c) {
    return static_cast<float>(static_cast<double>(to)+(static_cast<double>(x[c]*w[c])+x[c+1]*w[c+1]));
  };
  for (size_t c=0;c<16;c+=4) {
    sum=pair(sum,c);
    other=pair(other,c+2);
  }
  return sum+other;
}

struct SubBlock {
  float scale, offset;  // d * sc and -dmin * m, rounded as the kernel rounds them
  float q[32];          // the 5-bit values of the sub-block, one per channel
};

// Scale and minimum of sub-block j from the 12 scale bytes s (get_scale_min_k4 of Q5_K).
void scale_min(const unsigned char* s, unsigned j, unsigned& sc, unsigned& mn) {
  if (j<4) {
    sc=s[j]&63u;
    mn=s[j+4]&63u;
  } else {
    sc=(s[j+4]&15u)|((s[j-4]>>6)<<4);
    mn=(s[j+4]>>4)|((s[j]>>6)<<4);
  }
}
}

Result<std::vector<char>> studio_reference_dense_q5k_f16_tiled(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || spec.outputs.size()!=1) return failure("studio: dense_q5k_f16_tiled takes x16, x16lo, weights, y, m, k, n and outputs y");
  const auto words=inputs.find(args[0]), low=inputs.find(args[1]), weights=inputs.find(args[2]);
  if (words==inputs.end() || low==inputs.end() || weights==inputs.end())
    return failure("studio: dense_q5k_f16_tiled needs x16, x16lo and weights as inputs");
  ZERO_ASSIGN(m,parse_number<uint32_t>(args[4],"m"));
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[5],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[6],"n"));
  if (!m || !n || !k || k%256) return failure("studio: dense_q5k_f16_tiled needs m, n > 0 and k a multiple of 256");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t live=size_t(m)*n, blocks=k/256, tiles=(m+7)/8;
  if (live!=spec.elements || live*4>size) return failure("studio: dense_q5k_f16_tiled needs elements = m * n, within y");
  if (words->second.size()<tiles*k*16 || low->second.size()<tiles*k*16 || weights->second.size()<size_t(n)*blocks*176)
    return failure("studio: dense_q5k_f16_tiled inputs are too short for m, k and n");

  std::vector<SubBlock> subs(size_t(n)*blocks*8);
  for (size_t r=0;r<n;++r)
    for (size_t b=0;b<blocks;++b) {
      const char* block=weights->second.data()+(r*blocks+b)*176;
      const float d=half_at(block), dmin=half_at(block+2);
      const auto* scales=reinterpret_cast<const unsigned char*>(block+4);
      const auto* qh=reinterpret_cast<const unsigned char*>(block+16);
      const auto* qs=reinterpret_cast<const unsigned char*>(block+48);
      for (unsigned j=0;j<8;++j) {
        unsigned sc,mn;
        scale_min(scales,j,sc,mn);
        SubBlock& sub=subs[(r*blocks+b)*8+j];
        sub.scale=d*static_cast<float>(sc);
        sub.offset=-dmin*static_cast<float>(mn);
        for (unsigned i=0;i<32;++i) {
          const unsigned nibble=(qs[(j/2)*32+i]>>(4*(j&1)))&15u, fifth=(qh[i]>>j)&1u;
          sub.q[i]=static_cast<float>(nibble|(fifth<<4));
        }
      }
    }

  std::vector<char> out(size,0);
  std::vector<float> xw(k), xe(k);
  std::array<float,16> ones;
  ones.fill(1.f);
  for (size_t t=0;t<m;++t) {
    // Token t is token t % 8 of tile t / 8; its channel c of step s is word (c % 16) / 2 of half c / 16.
    const char* tile_w=words->second.data()+(t/8)*k*16;
    const char* tile_e=low->second.data()+(t/8)*k*16;
    for (size_t s=0;s<k/32;++s)
      for (size_t c=0;c<32;++c) {
        const size_t dword=s*128+(c/16)*64+(t%8)*8+(c%16)/2;
        xw[s*32+c]=half_at(tile_w+dword*4+2*(c%2));
        xe[s*32+c]=half_at(tile_e+dword*4+2*(c%2));
      }
    for (size_t r=0;r<n;++r) {
      float acc=0.f;
      for (size_t s=0;s<blocks*8;++s) {
        const SubBlock& sub=subs[r*blocks*8+s];
        const float* vw=xw.data()+s*32;
        const float* ve=xe.data()+s*32;
        const float product=add16(add16(add16(add16(0.f,vw,sub.q),vw+16,sub.q+16),ve,sub.q),ve+16,sub.q+16);
        const float sum_values=add16(add16(0.f,vw,ones.data()),vw+16,ones.data());
        const float sum_errors=add16(add16(0.f,ve,ones.data()),ve+16,ones.data());
        acc=std::fma(sub.scale,product,acc);
        acc=std::fma(sub.offset,sum_values+sum_errors,acc);
      }
      std::memcpy(out.data()+(t*n+r)*4,&acc,4);
    }
  }
  return out;
}
}
