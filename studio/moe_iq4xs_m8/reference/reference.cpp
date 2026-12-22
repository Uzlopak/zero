// What `moe_iq4xs_m8` computes: for each token t and slot s, with e = routes[t][s] (the ids are the first `used`
// words of a token's route row; the weights after them are not read), act[(t*used+s)*n + r] =
// SiLU(gate_e . x_t) * (up_e . x_t) for r < n, where row r of expert e is global row e*n + r of the IQ4_XS matrix.
// gate and up hold IQ4_XS rows in the Level Zero strip layout (qwen4_ze_iq4xs_slice): 32-row strips, each block
// of a strip 4352 bytes. Its first 256 bytes are four 64-byte headers, one per 8-row group h (d, then the high
// scale bits, then the low scale nibbles, one entry per lane). The next 4096 bytes are four 64-value sets, each
// four 256-byte panels, one per group: the word c (0..7) of a 32-byte qs chunk k is at 256*h + 1024*k + 32*c + 4*lane,
// and its bytes are the raw qs bytes with the nibbles of each 16-bit pair exchanged.
// The rows' sums follow the kernel's order: 32 weights of a sub-block in index order, then the sub-block's scaled sum.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>
#include <vector>

namespace zero {
namespace {
// The 16 IQ4_NL values a 4-bit index selects.
constexpr int kCodebook[16]={-127,-104,-83,-65,-49,-35,-22,-10,1,13,25,38,53,69,89,113};
constexpr size_t kBlockBytes=136, kStripBytes=4352;

uint16_t load16(const std::vector<char>& bytes, size_t at) {
  uint16_t value;
  std::memcpy(&value,bytes.data()+at,2);
  return value;
}

uint32_t load32(const std::vector<char>& bytes, size_t at) {
  uint32_t value;
  std::memcpy(&value,bytes.data()+at,4);
  return value;
}

float half_to_float(uint16_t h) {
  const int exponent=h>>10&31, mantissa=h&1023;
  const double size=exponent==31 ? (mantissa?std::nan(""):HUGE_VAL) : exponent ? std::ldexp(1024+mantissa,exponent-25)
                                                                             : std::ldexp(mantissa,-24);
  return float(h>>15 ? -size : size);
}

// Exchanges bits 4..7 with bits 8..11: packed byte 0 of a pair holds the low nibbles of both raw bytes.
uint16_t exchange_middle_nibbles(uint16_t v) {
  const uint16_t swap=(v^(v>>4))&0x00F0;
  return uint16_t(v^(swap|(swap<<4)));
}

// Raw qs byte q (0..127) of the row in lane `lane` of group h of the block at `chunk`.
uint8_t raw_qs(const std::vector<char>& w, size_t chunk, size_t h, size_t lane, size_t q) {
  const size_t word=q/4, panel=word/8, c=word%8;
  const uint32_t packed=load32(w,chunk+256+256*h+1024*panel+32*c+4*lane);
  const uint32_t raw=exchange_middle_nibbles(uint16_t(packed))|uint32_t(exchange_middle_nibbles(uint16_t(packed>>16)))<<16;
  return uint8_t(raw>>(8*(q%4)));
}

// gate or up row `row` (global) dotted with one token's x, over all blocks.
float row_dot(const std::vector<char>& w, size_t row, size_t blocks, const float* x) {
  const size_t strip=row/32, h=(row/8)%4, lane=row%8;
  float total=0.f;
  for (size_t b=0;b<blocks;++b) {
    const size_t chunk=(strip*blocks+b)*kStripBytes, header=chunk+64*h;
    const float d=half_to_float(load16(w,header+2*lane));
    const uint32_t high=load16(w,header+16+2*lane), low=load32(w,header+32+4*lane);
    for (size_t j=0;j<8;++j) {
      // Six-bit scale: low nibble of scale j from the low word, bits 2j..2j+1 of the high word, less 32.
      const int scale=int(((low>>(4*j))&15u)|(((high>>(2*j))&3u)<<4))-32;
      const float step=d*float(scale);
      float sum=0.f;
      const float* xs=x+b*256+32*j;
      for (size_t i=0;i<16;++i) {
        const uint8_t raw=raw_qs(w,chunk,h,lane,16*j+i);
        sum=std::fma(float(kCodebook[raw&15]),xs[i],sum);
        sum=std::fma(float(kCodebook[raw>>4]),xs[16+i],sum);
      }
      total=std::fma(sum,step,total);
    }
  }
  return total;
}
}

Result<std::vector<char>> studio_reference_moe_iq4xs_m8(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=9 || spec.outputs.size()!=1) return failure("studio: moe_iq4xs_m8 takes x, gate, up, routes, act, k, n, used, m and outputs act");
  const auto x=inputs.find(args[0]), gate=inputs.find(args[1]), up=inputs.find(args[2]), routes=inputs.find(args[3]);
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[5],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[6],"n"));
  ZERO_ASSIGN(used,parse_number<uint32_t>(args[7],"used"));
  ZERO_ASSIGN(m,parse_number<uint32_t>(args[8],"m"));
  if (x==inputs.end() || gate==inputs.end() || up==inputs.end() || routes==inputs.end())
    return failure("studio: moe_iq4xs_m8 needs x, gate, up and routes as inputs");
  if (!k || k%256 || !n || n%8 || !used || used>16 || !m || m>8)
    return failure("studio: moe_iq4xs_m8 needs k a multiple of 256, n a multiple of 8, used 1..16 and m 1..8");
  size_t act_size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) act_size=buffer.bytes;
  const size_t blocks=k/256, live=size_t(m)*used*n;
  if (gate->second.size()!=up->second.size() || gate->second.size()%(blocks*kBlockBytes) ||
      (gate->second.size()/(blocks*kBlockBytes))%32)
    return failure("studio: moe_iq4xs_m8 needs gate and up as IQ4_XS strips of 32 rows");
  const size_t rows=gate->second.size()/(blocks*kBlockBytes);
  if (spec.elements!=live || live*4>act_size || size_t(m)*k*4>x->second.size() ||
      size_t(m)*2*used*4>routes->second.size())
    return failure("studio: moe_iq4xs_m8 needs elements = m * used * n, and x, routes and act large enough");
  std::vector<char> out(act_size,0);
  std::vector<float> xt(k);
  for (uint32_t t=0;t<m;++t) {
    std::memcpy(xt.data(),x->second.data()+size_t(t)*k*4,size_t(k)*4);
    for (uint32_t s=0;s<used;++s) {
      uint32_t expert;
      std::memcpy(&expert,routes->second.data()+(size_t(t)*2*used+s)*4,4);
      if (size_t(expert)*n+n>rows) return failure("studio: moe_iq4xs_m8 expert id past the matrices");
      for (uint32_t r=0;r<n;++r) {
        const size_t row=size_t(expert)*n+r;
        const float g=row_dot(gate->second,row,blocks,xt.data());
        const float u=row_dot(up->second,row,blocks,xt.data());
        const float y=g/(1.f+std::exp(-g))*u;
        std::memcpy(out.data()+((size_t(t)*used+s)*n+r)*4,&y,4);
      }
    }
  }
  return out;
}
}
