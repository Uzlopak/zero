// What `moe_iq4xs_a16` computes. For each expert e with count live entries at list entry first = starts[e] (a multiple
// of eight), every tile of eight entries from first + 8t, for t < ceil(count/8), and every output channel ch < n (weight
// row e*n + ch). Entries of a partial tile are computed from their own input slots, as the kernel does.
//   For each 32-column step g: dot = sum over the step's columns of x * codebook[nibble], exact INT32 (x = 256*hi + lo,
//   hi signed, lo unsigned, from the tile's two planes); then acc = FMA(FP32(dot), scale_g * (d * (ls - 32)), acc) with
//   scale_g the entry's FP32 activation scale of that step, acc summed over steps in order from zero.
//   gate and up use the same x; y = FP16(gate * (1 / (1 + exp(-gate))) * up), rounded to nearest even.
// Tile layout: 8 entries per tile, (k/32) steps of 136 words. Step g holds the hi plane (64 words, entry-major: word
// 8*entry + p/4 holds byte p%4 of column p of the entry) then the lo plane (+64 words), then after all steps eight FP32
// scales per step at 128*(k/32) + 8*g + entry. Column c of a step is stored at byte p = 2*(c%16) + c/16.
// IQ4_XS as the GGML format defines it: block scale d (FP16), six-bit ls per 32 columns, and 4-bit nibbles indexing the
// 16-value codebook. Sub-block j's low nibbles are columns 0..15 of its 32, high nibbles 16..31.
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

// Input of one tile: x[entry][column] as INT32 and the FP32 scale of each entry's 32-column step.
struct Tile { std::vector<int32_t> x; std::vector<float> scale; };

// Byte of the tile's plane that holds column c (0..31) of a step.
size_t plane_byte(size_t c) { return 2*(c%16)+c/16; }

Tile load_tile(const std::vector<char>& words, size_t index, size_t k) {
  const size_t steps=k/32, base=index*steps*136;
  Tile tile{std::vector<int32_t>(8*k),std::vector<float>(8*steps)};
  for (size_t entry=0;entry<8;++entry)
    for (size_t col=0;col<k;++col) {
      const size_t g=col/32, p=plane_byte(col%32);
      const size_t word=base+g*128+8*entry+p/4;
      const auto hi=std::bit_cast<int8_t>(static_cast<uint8_t>(words[word*4+p%4]));
      const auto lo=static_cast<uint8_t>(words[(word+64)*4+p%4]);
      tile.x[entry*k+col]=256*int32_t(hi)+int32_t(lo);
    }
  for (size_t g=0;g<steps;++g)
    for (size_t entry=0;entry<8;++entry)
      tile.scale[entry*steps+g]=load<float>(words,(base+steps*128+8*g+entry)*4);
  return tile;
}

// Sums of the tile's eight entries for weight row `row`: per 32-column step the exact INT32 dot product, converted to
// FP32 and fused with the activation scale times the block scale of the step.
std::array<float,8> project(const std::vector<char>& w, const Tile& tile, size_t row, size_t k) {
  std::array<float,8> sums{};
  const size_t steps=k/32, blocks=k/256;
  for (size_t g=0;g<steps;++g) {
    const Row r=locate(row,blocks,g/8);
    const size_t j=g%8;
    std::array<int32_t,8> dot{};
    for (size_t c=0;c<32;++c) {
      const uint8_t byte=raw_qs(w,r,16*j+c%16);
      const int32_t value=kCodebook[c<16 ? byte&0xf : byte>>4];
      for (size_t entry=0;entry<8;++entry) dot[entry]+=tile.x[entry*k+32*g+c]*value;
    }
    const float block=weight_scale(w,r,j);
    for (size_t entry=0;entry<8;++entry)
      sums[entry]=std::fma(float(dot[entry]),tile.scale[entry*steps+g]*block,sums[entry]);
  }
  return sums;
}
}

Result<std::vector<char>> studio_reference_moe_iq4xs_a16(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=9 || spec.outputs.size()!=1) return failure("studio: moe_iq4xs_a16 takes words, gate, counts, up, starts, out, k, n, capacity");
  const auto words=inputs.find(args[0]), gate=inputs.find(args[1]), counts=inputs.find(args[2]);
  const auto up=inputs.find(args[3]), starts=inputs.find(args[4]);
  if (words==inputs.end() || gate==inputs.end() || counts==inputs.end() || up==inputs.end() || starts==inputs.end())
    return failure("studio: moe_iq4xs_a16 needs words, gate, counts, up and starts as inputs");
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[6],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[7],"n"));
  if (!k || k%256 || !n || n%64) return failure("studio: moe_iq4xs_a16 needs k a multiple of 256 and n a multiple of 64");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t experts=counts->second.size()/4;
  if (starts->second.size()<experts*4 || gate->second.size()!=experts*n*(k/256)*136 || up->second.size()!=gate->second.size())
    return failure("studio: moe_iq4xs_a16 needs gate and up of experts * n rows of IQ4_XS");
  std::vector<char> out(size,0);
  size_t live=0;
  for (size_t e=0;e<experts;++e) {
    const uint32_t count=load<uint32_t>(counts->second,4*e), first=load<uint32_t>(starts->second,4*e);
    live+=count;
    if (first%8) return failure("studio: moe_iq4xs_a16 needs each expert's list start at a multiple of eight");
    for (size_t t=0;t*8<count;++t) {
      const size_t entry=first+8*t, index=entry/8;
      if ((index+1)*(k/32)*136*4>words->second.size())
        return failure("studio: moe_iq4xs_a16 words are too small for its tiles");
      const Tile tile=load_tile(words->second,index,k);
      for (size_t ch=0;ch<n;++ch) {
        const size_t row=e*n+ch;
        const auto g=project(gate->second,tile,row,k), u=project(up->second,tile,row,k);
        for (size_t lane=0;lane<8;++lane) {
          const float y=g[lane]*(1.f/(1.f+std::exp(-g[lane])))*u[lane];
          const uint16_t bits=std::bit_cast<uint16_t>(static_cast<std::float16_t>(y));
          // Output tile of eight entries and n/2 dwords each: channel ch is dword (ch/32)*128 + ((ch/16)&1)*64 +
          // 8*entry + (ch%16)/2, and its FP16 half is ch&1.
          const size_t word=entry*(n/2)+(ch/32)*128+((ch/16)&1)*64+8*lane+(ch%16)/2;
          if (word*4+4>out.size()) return failure("studio: moe_iq4xs_a16 output is too small for its tiles");
          std::memcpy(out.data()+word*4+2*(ch&1),&bits,2);
        }
      }
    }
  }
  if (live*n!=spec.elements) return failure("studio: moe_iq4xs_a16 needs elements = (sum of counts) * n");
  return out;
}
}
