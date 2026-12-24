// What `dense_q5k_row` computes: y[row] = sum over the row's Q5_K blocks of w[k] * x[k], for one token of
// 2048 channels. Each activation is the FP16 pair x16 (high) and x16lo (residual), read as hi + lo.
// A Q5_K block of 256 channels is 176 bytes: d and dmin (FP16), 12 scale bytes, 32 fifth-bit bytes
// (bit j of byte l is the fifth bit of channel l of sub-block j), 128 nibble bytes. Sub-block j has 32
// channels; it takes the low nibbles of panel j/2 when j is even and the high nibbles when j is odd.
// w = d * sc_j * q - dmin * m_j. The kernel accumulates each sub-block in the order it issues its
// matrix products: S = sum q * hi, then the residual terms; Sx = sum hi + sum lo. Then, in block
// order and sub-block order, y = fma(d * sc_j, S, y) and y = fma(-dmin * m_j, Sx, y).
#include "studio/dpas.hpp"
#include "studio/q5k_rows.hpp"
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
namespace {
constexpr size_t kChannels=2048, kBlockBytes=176, kBlocks=kChannels/256, kRowBytes=kBlockBytes*kBlocks;
// x16 and x16lo hold f16_pack_tiled's layout for one token (the first of an eight-token tile, 32 KB):
// channel c is half c&1 of word (c/32)*128 + (c%32/16)*64 + (c%16)/2, so 16-channel runs sit 256 bytes apart.
constexpr size_t kActivationBytes=kChannels/32*512;
size_t activation_at(size_t c) { return ((c/32)*128+(c%32/16)*64+(c%16)/2)*4+(c&1)*2; }

// FP16 bits in memory, converted exactly.
float half_value(const char* at) {
  uint16_t bits;
  std::memcpy(&bits,at,2);
  const int exponent=bits>>10&31, mantissa=bits&1023;
  const double magnitude=exponent==31 ? (mantissa?NAN:INFINITY)
                       : exponent ? std::ldexp(1024.0+mantissa,exponent-25) : std::ldexp(double(mantissa),-24);
  return float(bits>>15 ? -magnitude : magnitude);
}

// Six-bit scale and minimum of sub-block j from the 12 packed scale bytes.
void scale_min(const unsigned char* s, unsigned j, unsigned& sc, unsigned& m) {
  if (j<4) {
    sc=s[j]&63;
    m=s[j+4]&63;
  } else {
    sc=(s[j+4]&15)|(s[j-4]>>6)<<4;
    m=(s[j+4]>>4)|(s[j]>>6)<<4;
  }
}
}

Result<std::vector<char>> studio_reference_dense_q5k_row(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& stage=spec.stages.front();
  const auto& args=stage.args;
  if (args.size()!=4 || spec.outputs.size()!=1 || spec.outputs[0]!=args[3])
    return failure("studio: dense_q5k_row takes x16, x16lo, weights, y and outputs y");
  const auto hi=inputs.find(args[0]), lo=inputs.find(args[1]), weights=inputs.find(args[2]);
  if (hi==inputs.end() || lo==inputs.end() || weights==inputs.end())
    return failure("studio: dense_q5k_row needs x16, x16lo and weights as inputs");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==args[3]) size=buffer.bytes;
  const size_t rows=spec.elements;
  // One work-group of 32 lanes owns 32 rows: each lane writes one row, with no bounds check in the kernel.
  if (rows==0 || rows!=size_t(stage.launch.grid[0])*32 || rows*4>size)
    return failure("studio: dense_q5k_row needs elements = 32 * grid x and y holding one float per row");
  if (weights->second.size()<rows*kRowBytes || hi->second.size()<kActivationBytes || lo->second.size()<kActivationBytes)
    return failure("studio: dense_q5k_row needs weights for every row and the 32 KB tiles of x16 and x16lo");

  std::vector<char> out(size,0);
  const auto packed=studio_q5k_rows(weights->second,rows,kBlocks);
  const char* w=packed.data();
  for (size_t row=0;row<rows;++row) {
    float y=0;
    for (size_t b=0;b<kBlocks;++b) {
      const char* block=w+row*kRowBytes+b*kBlockBytes;
      const float d=half_value(block), dmin=half_value(block+2);
      const auto* s=reinterpret_cast<const unsigned char*>(block+4);
      const char* qh=block+16;
      const char* qs=block+48;
      for (unsigned j=0;j<8;++j) {
        unsigned sc, m;
        scale_min(s,j,sc,m);
        const float scale=float(sc)*d;
        const float minimum=float(m)*(-dmin);
        const unsigned panel=j/2, high=j&1;
        float q[32], xh[32], xl[32];
        for (unsigned l=0;l<32;++l) {
          const unsigned byte=static_cast<unsigned char>(qs[32*panel+l]);
          const unsigned nibble=high ? byte>>4 : byte&15;
          const unsigned fifth=static_cast<unsigned char>(qh[l])>>j&1;
          const size_t channel=b*256+j*32+l, at=activation_at(channel);
          q[l]=float(nibble|fifth<<4);
          xh[l]=half_value(hi->second.data()+at);
          xl[l]=half_value(lo->second.data()+at);
        }
        const float dot=Dpas::add32(Dpas::add32(0.f,xh,q),xl,q);
        const float sum_hi=Dpas::add32(0.f,xh,kDpasOnes), sum_lo=Dpas::add32(0.f,xl,kDpasOnes);
        y=std::fma(scale,dot,y);
        y=std::fma(minimum,sum_hi+sum_lo,y);
      }
    }
    std::memcpy(out.data()+row*4,&y,4);
  }
  return out;
}
}
