// What `moe_iq4xs_joint` computes. For each expert e with count live entries starting at list entry starts[e],
// every 64-entry group at base (base < count, base < capacity) holds up to eight tiles of eight entries. For
// each entry i of each such tile and each output channel ch < n (weight row e*n + ch):
//   gate = sum over 32-column steps g of d_g * (ls_g - 32) * sum over the step's columns of x * codebook[nibble]
//   up   = the same with the up weights and the same x; FP32, the sums in column order
//   y    = FP16(gate * (1 / (1 + exp(-gate))) * up), rounded to nearest even
// IQ4_XS as the GGML format defines it: block scale d (FP16), six-bit ls per 32 columns, and 4-bit nibbles
// indexing the 16-value codebook. Sub-block j's low nibbles are columns 0..15 of its 32, high nibbles 16..31.
// Tiles beyond the live count within a group are computed from their own input entries, as the kernel does.
#include "studio/dpas.hpp"
#include "studio/parallel.hpp"
#include "studio/reference.hpp"
#include <atomic>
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
using Sums=std::array<std::array<float,8>,8>;  // [tile][entry]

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

// Sums of the up to eight tiles for weight row `row`: per 32-column step the dot products as in studio/dpas.hpp, then one
// fused multiply-add with the block scale. xs holds the tiles' inputs, [tile][entry][column].
Sums project(const std::vector<char>& w, const std::vector<float>& xs, size_t tiles, size_t row, size_t k) {
  Sums sums{};
  const size_t blocks=k/256;
  for (size_t g=0;g<k/32;++g) {
    const Row r=locate(row,blocks,g/8);
    const size_t j=g%8;
    float value[32];
    for (size_t c=0;c<32;++c) {
      const uint8_t byte=raw_qs(w,r,16*j+c%16);
      value[c]=float(kCodebook[c<16 ? byte&0xf : byte>>4]);
    }
    const float scale=weight_scale(w,r,j);
    for (size_t t=0;t<tiles;++t)
      for (size_t entry=0;entry<8;++entry)
        sums[t][entry]=std::fma(Dpas::add32(0.f,&xs[(t*8+entry)*k+32*g],value),scale,sums[t][entry]);
  }
  return sums;
}
}

Result<std::vector<char>> studio_reference_moe_iq4xs_joint(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=9 || spec.outputs.size()!=1) return failure("studio: moe_iq4xs_joint takes x, gate, counts, up, starts, out, k, n, capacity");
  const auto x=inputs.find(args[0]), gate=inputs.find(args[1]), counts=inputs.find(args[2]);
  const auto up=inputs.find(args[3]), starts=inputs.find(args[4]);
  if (x==inputs.end() || gate==inputs.end() || counts==inputs.end() || up==inputs.end() || starts==inputs.end())
    return failure("studio: moe_iq4xs_joint needs x, gate, counts, up and starts as inputs");
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[6],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[7],"n"));
  ZERO_ASSIGN(capacity,parse_number<uint32_t>(args[8],"capacity"));
  if (!k || k%256 || !n || n%32) return failure("studio: moe_iq4xs_joint needs k a multiple of 256 and n a multiple of 32");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t experts=counts->second.size()/4;
  if (starts->second.size()<experts*4 || gate->second.size()!=experts*n*(k/256)*136 || up->second.size()!=gate->second.size())
    return failure("studio: moe_iq4xs_joint needs gate and up of experts * n rows of IQ4_XS");
  std::vector<char> out(size,0);
  size_t live=0;
  std::vector<float> xs;
  for (size_t e=0;e<experts;++e) {
    const uint32_t count=load<uint32_t>(counts->second,4*e), first=load<uint32_t>(starts->second,4*e);
    live+=count;
    for (size_t base=0;base<capacity && base<count;base+=64) {
      const size_t tiles=std::min<size_t>((count-base+7)/8,8);
      // Inputs of the group's tiles: tile t holds the eight entries from first + base + 8t.
      xs.assign(tiles*8*k,0.f);
      for (size_t t=0;t<tiles;++t) {
        const size_t entry=first+base+8*t;
        if ((entry+8)*(k/2)*4>x->second.size()) return failure("studio: moe_iq4xs_joint x is too small for its tiles");
        for (size_t lane=0;lane<8;++lane)
          for (size_t col=0;col<k;++col) xs[(t*8+lane)*k+col]=activation(x->second,entry,k,lane,col);
      }
      std::atomic<bool> fits=true;
      studio_parallel(n,[&](size_t ch) {
        const size_t row=e*n+ch;
        const Sums g=project(gate->second,xs,tiles,row,k);
        const Sums u=project(up->second,xs,tiles,row,k);
        for (size_t t=0;t<tiles;++t) {
          const size_t tile_entry=first+base+8*t;
          for (size_t lane=0;lane<8;++lane) {
            const float y=g[t][lane]*(1.f/(1.f+std::exp(-g[t][lane])))*u[t][lane];
            const uint16_t bits=std::bit_cast<uint16_t>(static_cast<std::float16_t>(y));
            // Output tile of eight entries and n/2 dwords each. Channel ch is dword (ch/32)*128 + ((ch/16)&1)*64 +
            // 8*entry + (ch%16)/2, and its FP16 half is ch&1: the low half of an even channel, the high half of an odd one.
            const size_t word=tile_entry*(n/2)+(ch/32)*128+((ch/16)&1)*64+8*lane+(ch%16)/2;
            if (word*4+4>out.size()) { fits=false; return; }
            std::memcpy(out.data()+word*4+2*(ch&1),&bits,2);
          }
        }
      });
      if (!fits) return failure("studio: moe_iq4xs_joint output is too small for its tiles");
    }
  }
  if (live*n!=spec.elements) return failure("studio: moe_iq4xs_joint needs elements = (sum of counts) * n");
  return out;
}
}
