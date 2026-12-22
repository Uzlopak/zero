// What `q16_pack` computes: each token row t < m and each 32-channel block of x gets a scale word, peak / 32767 (the
// block's largest |x|), and 32 values q = rte(x * 32767 / peak) as two bytes, high (q >> 8) and low (q & 255).
// flags bit 2 (value 2) first replaces x by SiLU(x) * up. Tiles keep eight token rows per block, and rows past m stay zero.
#include "studio/reference.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_q16_pack(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || spec.outputs.size()!=1) return failure("studio: q16_pack takes x, up, words, step, m, k, flags and outputs words");
  const auto x=inputs.find(args[0]), up=inputs.find(args[1]);
  ZERO_ASSIGN(m,parse_number<uint32_t>(args[4],"m"));
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[5],"k"));
  ZERO_ASSIGN(flags,parse_number<uint32_t>(args[6],"flags"));
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  if (k==0 || k%32) return failure("studio: q16_pack needs k a multiple of 32");
  const size_t blocks=k/32, live=size_t(m)*k;
  const size_t words=size_t(m)*blocks+size_t((m+7)/8)*blocks*128;
  if (x==inputs.end() || (flags&2 && up==inputs.end()) || spec.elements!=live || live*4>x->second.size() ||
      (flags&2 && live*4>up->second.size()) || words*4>size)
    return failure("studio: q16_pack needs elements = m * k within x, and its tiles within words");
  std::vector<char> out(size,0);
  const auto put=[&](size_t index,uint32_t value) { std::memcpy(out.data()+index*4,&value,4); };
  for (size_t token=0;token<m;++token) {
    for (size_t block=0;block<blocks;++block) {
      float v[32];
      for (size_t c=0;c<32;++c) std::memcpy(&v[c],x->second.data()+(token*k+block*32+c)*4,4);
      if (flags&2)
        for (size_t c=0;c<32;++c) {
          float u;
          std::memcpy(&u,up->second.data()+(token*k+block*32+c)*4,4);
          v[c]=v[c]*(1.f/(1.f+std::exp2(v[c]*-1.44269504f)))*u;
        }
      float peak=0.f;
      for (float value:v) peak=std::max(peak,std::fabs(value));
      const float inverse=peak>0.f?32767.f*(1.f/peak):0.f;
      put(block*m+token,std::bit_cast<uint32_t>(peak*(1.f/32767.f)));
      const size_t at=size_t(m)*blocks+((token/8)*blocks+block)*128+(token%8)*8;
      for (size_t lane=0;lane<8;++lane) {
        uint32_t high=0, low=0;
        for (size_t c=0;c<4;++c) {
          const int q=int(std::nearbyint(v[lane*4+c]*inverse));
          high|=uint32_t(uint8_t(int8_t(q>>8)))<<(8*c);
          low|=uint32_t(uint8_t(q&255))<<(8*c);
        }
        put(at+lane,high);
        put(at+64+lane,low);
      }
    }
  }
  return out;
}
}
