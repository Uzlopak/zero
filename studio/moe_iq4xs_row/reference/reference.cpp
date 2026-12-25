// What `moe_iq4xs_row` computes, for one token. Slot z of the grid takes expert e = routes[z]. For each output channel ch < 512
// (weight row e * 512 + ch) and the 2048 inputs x:
//   gate = sum over 32-column steps g of d_g * (ls_g - 32) * sum over the step's columns of x * codebook[nibble]
//   up   = the same with the up weights and the same x; FP32, the sums in column order
//   y    = FP16((gate * (1 / (1 + exp2(-1.442695 * gate)))) * up), rounded to nearest even
// IQ4_XS as the GGML format defines it: block scale d (FP16), six-bit ls per 32 columns, and 4-bit nibbles
// indexing the 16-value codebook. Sub-block j's low nibbles are columns 0..15 of its 32, high nibbles 16..31.
// x and out are plain FP16: input c is x[c], and channel ch of slot z is out[z * 512 + ch]. The kernel takes these two sizes only.
#include "studio/dpas.hpp"
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>
#include <vector>

namespace zero {
namespace {
constexpr int kCodebook[16]={-127,-104,-83,-65,-49,-35,-22,-10,1,13,25,38,53,69,89,113};
constexpr size_t kUnit=4352;  // one strip of 32 weight rows by one 256-column block, as qwen4_ze_interleave_iq4xs writes it
constexpr size_t kInputs=2048, kChannels=512;

template<class T> T load(const std::vector<char>& bytes, size_t at) {
  T value;
  std::memcpy(&value,bytes.data()+at,sizeof value);
  return value;
}

// Where a weight row sits in the interleaved tensor: its strip-and-block unit, its group h (0..3) within the
// strip and its lane (0..7) within the group.
struct Row { size_t unit, h, lane; };
Row locate(size_t row, size_t blocks, size_t b) {
  return {((row/32)*blocks+b)*kUnit, (row/8)%4, row%8};
}

// Stored position of raw qs byte p (0..127 within the block). A 32-byte chunk holds the eight lanes' dwords: the
// chunk c = p%32/4 of panel k = p/32 is at 256 + 256h + 1024k + 32c, and lane l's dword at 4l.
// Each stored byte pair (even p, p+1) holds the raw nibbles swapped: stored p has raw p's low nibble and raw p+1's
// low nibble, stored p+1 has raw p+1's high nibble and raw p's high nibble.
size_t stored_at(Row r, size_t p) {
  return r.unit+256+256*r.h+1024*(p/32)+32*((p%32)/4)+4*r.lane+p%4;
}
uint8_t raw_qs(const std::vector<char>& w, Row r, size_t p) {
  const size_t even=p&~size_t(1);
  const uint8_t a=uint8_t(w[stored_at(r,even)]), b=uint8_t(w[stored_at(r,even+1)]);
  return (p&1) ? uint8_t((a>>4)|(b&0xf0)) : uint8_t((a&0xf)|((b&0xf)<<4));
}

// d * (ls - 32) of sub-block j: ls takes the low nibble of scales_l byte j/2 for even j and the high nibble for odd j,
// and two bits of scales_h at 2j for its bits 4 and 5. Header bytes are per lane, at 64h.
float weight_scale(const std::vector<char>& w, Row r, size_t j) {
  const auto d=std::bit_cast<std::float16_t>(load<uint16_t>(w,r.unit+64*r.h+2*r.lane));
  const uint16_t high=load<uint16_t>(w,r.unit+64*r.h+16+2*r.lane);
  const uint8_t low=uint8_t(w[r.unit+64*r.h+32+4*r.lane+j/2]);
  const int ls=((low>>(4*(j%2)))&0xf) | (((high>>(2*j))&3)<<4);
  return float(d)*float(ls-32);
}

// Sum of one weight row against x. Per 32-column step the dot product runs as in studio/dpas.hpp, then one fused
// multiply-add with the block scale.
float project(const std::vector<char>& w, const std::vector<float>& x, size_t row) {
  float sum=0.f;
  for (size_t g=0;g<kInputs/32;++g) {
    const Row r=locate(row,kInputs/256,g/8);
    const size_t j=g%8;
    float value[32];
    for (size_t c=0;c<32;++c) {
      const uint8_t byte=raw_qs(w,r,16*j+c%16);
      value[c]=float(kCodebook[c<16 ? byte&0xf : byte>>4]);
    }
    sum=std::fma(Dpas::add32(0.f,&x[32*g],value),weight_scale(w,r,j),sum);
  }
  return sum;
}

// SiLU(gate) * up in FP32: gate times the reciprocal of 1 + 2^(-1.442695 * gate), then times up.
float silu_times(float gate, float up) {
  constexpr float kLog2e=1.442695f;
  const float e=std::exp2(-gate*kLog2e);
  return (gate*(1.f/(1.f+e)))*up;
}
}

Result<std::vector<char>> studio_reference_moe_iq4xs_row(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& stage=spec.stages.front();
  const auto& args=stage.args;
  if (args.size()!=5 || spec.outputs.size()!=1) return failure("studio: moe_iq4xs_row takes x, gate, routes, up, out");
  const auto x=inputs.find(args[0]), gate=inputs.find(args[1]), routes=inputs.find(args[2]), up=inputs.find(args[3]);
  if (x==inputs.end() || gate==inputs.end() || routes==inputs.end() || up==inputs.end())
    return failure("studio: moe_iq4xs_row needs x, gate, routes and up as inputs");
  if (stage.launch.grid[1]!=kChannels/32) return failure("studio: moe_iq4xs_row needs a y grid of 16 strips");
  const size_t slots=stage.launch.grid[2], matrix=kChannels*(kInputs/256)*136, experts=gate->second.size()/matrix;
  if (!experts || gate->second.size()!=experts*matrix || up->second.size()!=gate->second.size())
    return failure("studio: moe_iq4xs_row needs gate and up of experts * 512 rows of IQ4_XS");
  if (x->second.size()<kInputs*2) return failure("studio: moe_iq4xs_row x is too small");
  if (routes->second.size()<slots*4) return failure("studio: moe_iq4xs_row routes are too small for its z grid");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  if (size<slots*kChannels*2) return failure("studio: moe_iq4xs_row output is too small for its z grid");
  if (spec.elements!=slots*kChannels) return failure("studio: moe_iq4xs_row needs elements = slots * 512");
  std::vector<float> xs(kInputs);
  for (size_t c=0;c<kInputs;++c) xs[c]=float(std::bit_cast<std::float16_t>(load<uint16_t>(x->second,2*c)));
  std::vector<char> out(size,0);
  for (size_t z=0;z<slots;++z) {
    const uint32_t e=load<uint32_t>(routes->second,4*z);
    if (e>=experts) return failure("studio: moe_iq4xs_row route expert is out of range");
    for (size_t ch=0;ch<kChannels;++ch) {
      const size_t row=size_t(e)*kChannels+ch;
      const float y=silu_times(project(gate->second,xs,row),project(up->second,xs,row));
      const auto bits=std::bit_cast<uint16_t>(static_cast<std::float16_t>(y));
      std::memcpy(out.data()+2*(z*kChannels+ch),&bits,2);
    }
  }
  return out;
}
}
