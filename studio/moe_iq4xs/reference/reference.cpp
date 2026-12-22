// What `moe_iq4xs` computes: act[s*n + r] = SiLU(gate_e[r] . x) * (up_e[r] . x) for slot s < elements / n,
// e = routes[s], r < n, where the dot products are over k values of x with IQ4_XS rows. The gate and up
// matrices hold experts*n rows in the interleaved layout of qwen4_ze_interleave_iq4xs: 8-row groups, four
// groups to a 32-row strip, and for each block of 256 values one 4352-byte strip block holding
// - four 64-byte group headers: d (2 bytes per row), the high 2 scale bits (2 bytes per row), the low 4
//   scale bits of the eight sub-blocks (4 bytes per row);
// - the qs bytes of each group: 256 bytes at 256 + 256 * group, with sub-block j at 1024 * (j / 2) + 128 * (j % 2)
//   inside it, and each row's 16 bytes at 4 * row, stored as four words at 32-byte strides.
// Within a sub-block, qs byte t is stored with its middle nibbles swapped with the neighbouring byte (bytes 2m
// and 2m+1 exchange the high nibble of the first and the low nibble of the second); the swap is undone here.
// The dot product runs in the same float order as the kernel: sub-block sums by fused multiply-add, then one
// fused multiply-add per sub-block with d * scale. SiLU is the exact function, not the GPU's approximation.
#include "studio/reference.hpp"
#include <cmath>
#include <cstdint>
#include <cstring>

namespace zero {
namespace {
constexpr int kvalues[16]={-127,-104,-83,-65,-49,-35,-22,-10,1,13,25,38,53,69,89,113};

uint16_t read16(const uint8_t* p) { return uint16_t(p[0]|(p[1]<<8)); }
uint32_t read32(const uint8_t* p) { return uint32_t(p[0])|(uint32_t(p[1])<<8)|(uint32_t(p[2])<<16)|(uint32_t(p[3])<<24); }

float half_to_float(uint16_t h) {
  const int exponent=(h>>10)&31;
  const uint32_t mantissa=h&1023;
  float value;
  if (exponent==0) value=std::ldexp(float(mantissa),-24);
  else if (exponent==31) value=mantissa ? NAN : INFINITY;
  else value=std::ldexp(float(mantissa|1024),exponent-25);
  return h&0x8000 ? -value : value;
}

// Dot product of row `row` of the interleaved matrix with x[0..blocks*256).
float row_dot(const uint8_t* raw, size_t row, size_t blocks, const float* x) {
  const size_t group=row/8, lane=row%8, strip=group/4, h=group%4;
  float acc=0.f;
  for (size_t b=0;b<blocks;++b) {
    const uint8_t* block=raw+strip*blocks*4352+b*4352;
    const uint8_t* header=block+64*h;
    const float d=half_to_float(read16(header+2*lane));
    const uint32_t high=read16(header+16+2*lane), low=read32(header+32+4*lane);
    // Stored byte of qs index i of this row: the four words of a sub-block are 32 bytes apart per row.
    auto stored=[&](size_t i) { return block[256+256*h+1024*(i/32)+128*((i/16)%2)+32*((i%16)/4)+4*lane+i%4]; };
    for (size_t j=0;j<8;++j) {
      const int scale=int(((low>>(4*j))&15)|(((high>>(2*j))&3)<<4))-32;
      const float* xs=x+256*b+32*j;
      float sub=0.f;
      for (size_t w=0;w<4;++w)
        for (size_t t=0;t<4;++t) {
          const size_t i=16*j+4*w+t;
          // Undo the nibble swap: even byte takes the low nibble of the next stored byte, odd byte the high nibble of the previous one.
          const uint8_t q=(i%2==0) ? uint8_t((stored(i)&15)|((stored(i+1)&15)<<4))
                                   : uint8_t((stored(i)&0xF0)|((stored(i-1)&0xF0)>>4));
          sub=std::fma(float(kvalues[q&15]),xs[4*w+t],sub);
          sub=std::fma(float(kvalues[q>>4]),xs[16+4*w+t],sub);
        }
      acc=std::fma(sub,d*float(scale),acc);
    }
  }
  return acc;
}
}

Result<std::vector<char>> studio_reference_moe_iq4xs(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || spec.outputs.size()!=1) return failure("studio: moe_iq4xs takes x, gate, up, routes, act, k, n and outputs act");
  const auto x=inputs.find(args[0]), gate=inputs.find(args[1]), up=inputs.find(args[2]), routes=inputs.find(args[3]);
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[5],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[6],"n"));
  if (x==inputs.end() || gate==inputs.end() || up==inputs.end() || routes==inputs.end())
    return failure("studio: moe_iq4xs needs x, gate, up and routes as inputs");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t blocks=k/256;
  if (!blocks || k%256 || n==0 || n%32 || spec.elements==0 || spec.elements%n)
    return failure("studio: moe_iq4xs needs k a multiple of 256 and n a multiple of 32");
  const size_t used=spec.elements/n;
  if (gate->second.size()!=up->second.size() || gate->second.size()%(blocks*136))
    return failure("studio: moe_iq4xs gate and up hold whole IQ4_XS rows");
  const size_t rows=gate->second.size()/(blocks*136);
  if (rows%32 || rows%n || rows/n==0) return failure("studio: moe_iq4xs needs whole 32-row strips of experts with n rows");
  if (x->second.size()<size_t(k)*4 || routes->second.size()<used*4 || used*n*4>size)
    return failure("studio: moe_iq4xs x, routes or act is too small");
  const auto* raw_gate=reinterpret_cast<const uint8_t*>(gate->second.data());
  const auto* raw_up=reinterpret_cast<const uint8_t*>(up->second.data());
  std::vector<float> xs(k);
  std::memcpy(xs.data(),x->second.data(),size_t(k)*4);
  std::vector<char> out(size,0);
  for (size_t s=0;s<used;++s) {
    uint32_t expert;
    std::memcpy(&expert,routes->second.data()+4*s,4);
    if (expert>=rows/n) return failure("studio: moe_iq4xs route past the last expert");
    for (size_t r=0;r<n;++r) {
      const size_t row=size_t(expert)*n+r;
      const float g=row_dot(raw_gate,row,blocks,xs.data());
      const float u=row_dot(raw_up,row,blocks,xs.data());
      const float act=g/(1.f+std::exp(-g))*u;
      std::memcpy(out.data()+4*(s*n+r),&act,4);
    }
  }
  return out;
}
}
