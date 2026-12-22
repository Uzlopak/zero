// What `moe_iq4xs_verify` computes. Route z = token * 8 + slot lies in the z grid and selects expert
// e = routes[token * 16 + slot]. Only the first route of each expert owns a tile: order[e * capacity] == z.
// The tile starts at entry first = starts[e] and holds eight lanes of entries first..first+7. For each
// lane and output channel ch < n (weight row e * n + ch):
//   gate = sum over 32-column steps g of d_g * (ls_g - 32) * sum over the step's columns of x * codebook[nibble]
//   up   = the same with the up weights and the same x; FP32, the sums in column order
//   y    = FP16((gate * (1 / (1 + exp2(-1.442695 * gate)))) * up), rounded to nearest even
// IQ4_XS as the GGML format defines it: block scale d (FP16), six-bit ls per 32 columns, and 4-bit nibbles
// indexing the 16-value codebook. Sub-block j's low nibbles are columns 0..15 of its 32, high nibbles 16..31.
// The tile's word for lane l and channel ch is first * (n / 2) + (ch / 32) * 128 + ((ch / 16) & 1) * 64 +
// 8 * l + (ch % 16) / 2, with the FP16 value in half ch & 1. Routes after the first of an expert leave it alone.
#include "studio/reference.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <stdfloat>
#include <vector>

namespace zero {
namespace {
constexpr int kCodebook[16]={-127,-104,-83,-65,-49,-35,-22,-10,1,13,25,38,53,69,89,113};
constexpr size_t kUnit=4352;  // one strip of 32 weight rows by one 256-column block, as qwen4_ze_iq4xs_slice writes it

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

// Input x of entry `entry` (lane of the tile), column col, from the tile of eight entries in a step of 128 dwords:
// the lo block is 64 dwords, dword 8*entry + pair holds the entry's columns 2*pair and 2*pair+1, and the hi block
// at +64 holds columns 16..31 of the step the same way.
float activation(const std::vector<char>& x, size_t first_entry, size_t k, size_t entry, size_t col) {
  const size_t g=col/32, c=col%32, hi=c/16, pair=(c%16)/2, half=c%2;
  const size_t dword=first_entry*(k/2)+g*128+hi*64+entry*8+pair;
  return float(std::bit_cast<std::float16_t>(load<uint16_t>(x,dword*4+2*half)));
}

// Sums of the eight lanes of one weight row against the tile's inputs xs[lane][column]. Per 32-column step the
// dot products run in column order, then one fused multiply-add with the block scale.
std::array<float,8> project(const std::vector<char>& w, const std::vector<float>& xs, size_t row, size_t k) {
  std::array<float,8> sums{};
  const size_t blocks=k/256;
  for (size_t g=0;g<k/32;++g) {
    const Row r=locate(row,blocks,g/8);
    const size_t j=g%8;
    std::array<float,8> prod{};
    for (size_t c=0;c<32;++c) {
      const uint8_t byte=raw_qs(w,r,16*j+c%16);
      const float value=float(kCodebook[c<16 ? byte&0xf : byte>>4]);
      for (size_t lane=0;lane<8;++lane) prod[lane]+=xs[lane*k+32*g+c]*value;
    }
    const float scale=weight_scale(w,r,j);
    for (size_t lane=0;lane<8;++lane) sums[lane]=std::fma(prod[lane],scale,sums[lane]);
  }
  return sums;
}

// SiLU(gate) * up in FP32: gate times the reciprocal of 1 + 2^(-1.442695 * gate), then times up.
float silu_times(float gate, float up) {
  constexpr float kLog2e=1.442695f;
  const float e=std::exp2(-gate*kLog2e);
  return (gate*(1.f/(1.f+e)))*up;
}
}

Result<std::vector<char>> studio_reference_moe_iq4xs_verify(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& stage=spec.stages.front();
  const auto& args=stage.args;
  if (args.size()!=10 || spec.outputs.size()!=1) return failure("studio: moe_iq4xs_verify takes x, gate, routes, up, starts, out, k, n, capacity, order");
  const auto x=inputs.find(args[0]), gate=inputs.find(args[1]), routes=inputs.find(args[2]);
  const auto up=inputs.find(args[3]), starts=inputs.find(args[4]), order=inputs.find(args[9]);
  if (x==inputs.end() || gate==inputs.end() || routes==inputs.end() || up==inputs.end() || starts==inputs.end() ||
      order==inputs.end())
    return failure("studio: moe_iq4xs_verify needs x, gate, routes, up, starts and order as inputs");
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[6],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[7],"n"));
  ZERO_ASSIGN(capacity,parse_number<uint32_t>(args[8],"capacity"));
  if (!k || k%256 || !n || n%32 || !capacity) return failure("studio: moe_iq4xs_verify needs k a multiple of 256, n a multiple of 32, capacity > 0");
  const uint32_t route_count=stage.launch.grid[2];
  if (!route_count || route_count%8) return failure("studio: moe_iq4xs_verify needs a z grid of 8 routes per token");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t row_bytes=size_t(k/256)*136;
  const size_t experts=gate->second.size()/(size_t(n)*row_bytes);
  if (!experts || gate->second.size()!=experts*n*row_bytes || up->second.size()!=gate->second.size())
    return failure("studio: moe_iq4xs_verify needs gate and up of experts * n rows of IQ4_XS");
  const size_t tokens=route_count/8;
  if (routes->second.size()<tokens*16*4) return failure("studio: moe_iq4xs_verify routes are too small for its z grid");
  if (order->second.size()<experts*capacity*4) return failure("studio: moe_iq4xs_verify order is too small for its experts");
  if (starts->second.size()<experts*4) return failure("studio: moe_iq4xs_verify starts is too small for its experts");
  std::vector<char> out(size,0);
  size_t tiles=0;
  std::vector<float> xs;
  for (uint32_t z=0;z<route_count;++z) {
    const size_t token=z/8, slot=z%8;
    const uint32_t e=load<uint32_t>(routes->second,4*(token*16+slot));
    if (e>=experts) return failure("studio: moe_iq4xs_verify route expert is out of range");
    if (load<uint32_t>(order->second,4*size_t(e)*capacity)!=z) continue;
    ++tiles;
    const size_t first=load<uint32_t>(starts->second,4*size_t(e));
    if ((first+8)*(k/2)*4>x->second.size()) return failure("studio: moe_iq4xs_verify x is too small for its tile");
    xs.assign(8*size_t(k),0.f);
    for (size_t lane=0;lane<8;++lane)
      for (size_t col=0;col<k;++col) xs[lane*k+col]=activation(x->second,first,k,lane,col);
    for (size_t ch=0;ch<n;++ch) {
      const size_t row=size_t(e)*n+ch;
      const auto g=project(gate->second,xs,row,k);
      const auto u=project(up->second,xs,row,k);
      for (size_t lane=0;lane<8;++lane) {
        const auto bits=std::bit_cast<uint16_t>(static_cast<std::float16_t>(silu_times(g[lane],u[lane])));
        const size_t word=first*(n/2)+(ch/32)*128+((ch/16)&1)*64+8*lane+(ch%16)/2;
        if (word*4+4>out.size()) return failure("studio: moe_iq4xs_verify output is too small for its tile");
        std::memcpy(out.data()+word*4+2*(ch&1),&bits,2);
      }
    }
  }
  if (tiles*8*n!=spec.elements) return failure("studio: moe_iq4xs_verify needs elements = owned tiles * 8 * n");
  return out;
}
}
