// What the multi-word, dot-product and 64-bit probes should compute.
#include "lanes.hpp"
#include <cstring>

namespace zero::opcodes {
namespace {
// Four byte products onto s, each operand's bytes signed or not.
uint32_t dot4(uint32_t s, uint32_t a, uint32_t b, bool a_signed, bool b_signed) {
  const auto byte=[](uint32_t v, int i, bool is_signed) {
    const uint8_t raw=uint8_t(v>>(8*i));
    return is_signed?int32_t(int8_t(raw)):int32_t(raw);
  };
  for (int i=0;i<4;++i) s+=uint32_t(byte(a,i,a_signed)*byte(b,i,b_signed));
  return s;
}
// Half n of the register that starts at dword `from`.
uint16_t half(const Lane& v, uint32_t from) { return uint16_t(v.all[from+v.n/2]>>(16*(v.n%2))); }
}

Family multiword_family() {
  Inputs in{random_words(23,32),std::vector<uint32_t>(32,0)};
  in.a[0]=0xffffffffu; in.a[8]=1; in.a[1]=0x7fffffffu; in.a[9]=1;
  return {"multiword",1,512,in,{
    lane("add3",0,[](Lane v) { return v.x+v.y+v.z; }),
    lane("add3 ov d",1,[](Lane v) {
      const int64_t s=int64_t(int32_t(v.x))+int32_t(v.y)+int32_t(v.z);
      return uint32_t(s<INT32_MIN || s>INT32_MAX); }),
    lane("add3 ov ud",2,[](Lane v) { return uint32_t(uint64_t(v.x)+v.y+v.z>0xffffffffu); }),
    lane("addc",3,[](Lane v) { return v.x+v.y; }),
    lane("addc carry",4,[](Lane v) { return uint32_t((uint64_t(v.x)+v.y)>>32); }),
    lane("subb",5,[](Lane v) { return v.x-v.y; }),
    lane("subb borrow",6,[](Lane v) { return uint32_t(v.x<v.y); }),
    lane("mulh",7,[](Lane v) { return uint32_t((uint64_t(v.x)*v.y)>>32); }),
    lane("add a0",8,[](Lane v) { return v.y; })}};
}

// Integer dot products and multiply-adds; the float ones are in types.cpp. dp4a's :d and :ud say how its bytes are
// signed. x is a million a lane, y's low byte is negative as :d, z has a negative high byte: a wrong read shows.
Family mad_family() {
  Inputs in{std::vector<uint32_t>(32,0),std::vector<uint32_t>(32,0)};
  for (uint32_t n=0;n<8;++n) {
    in.a[n]=1000000*(n+1);
    in.a[8+n]=(0xf0+n)|((n+2)<<8)|((n+3)<<16)|((n+4)<<24);
    in.a[16+n]=(n+1)|(10<<8)|(100u<<16)|((0xf9u-n)<<24);
  }
  const auto word=[](uint32_t v) { return int32_t(int16_t(v)); };
  return {"mad",1,512,in,{
    lane("dp4a d*d",0,[](Lane v) { return dot4(v.x,v.y,v.z,true,true); }),
    lane("dp4a ud*d",1,[](Lane v) { return dot4(v.x,v.y,v.z,false,true); }),
    lane("dp4a d*ud",2,[](Lane v) { return dot4(v.x,v.y,v.z,true,false); }),
    lane("mad d w<1>",3,[word](Lane v) { return v.x+uint32_t(word(half(v,8))*word(half(v,16))); }),
    lane("mad d w<2>",4,[word](Lane v) { return v.x+uint32_t(word(v.y)*word(v.z)); }),
    lane("mad d w src1",5,[word](Lane v) { return v.x+uint32_t(word(half(v,8))*word(v.z)); }),
    lane("mad d w src2",6,[word](Lane v) { return v.x+uint32_t(word(v.y)*word(half(v,16))); })}};
}

// 64-bit operands, one form a kernel: lane n takes dword n of x and y as 32-bit, or the pair 2n, 2n+1 as one 64-bit
// value (four lanes).
std::vector<Family> int64_families() {
  Inputs in{random_words(31,32),std::vector<uint32_t>(32,0)};
  const auto wide=[](const Inputs& data, size_t at) { return uint64_t(data.a[at])|(uint64_t(data.a[at+1])<<32); };
  Probe product{"mul q d*d",0,16,[](const Inputs& data, uint32_t, uint32_t* out) {
    for (size_t n=0;n<8;++n) {
      const int64_t p=int64_t(int32_t(data.a[n]))*int32_t(data.a[8+n]);
      std::memcpy(out+2*n,&p,8);
    }
  },0};
  Probe sum{"add q",0,8,[wide](const Inputs& data, uint32_t, uint32_t* out) {
    for (size_t n=0;n<4;++n) { const uint64_t s=wide(data,2*n)+wide(data,8+2*n); std::memcpy(out+2*n,&s,8); }
  },0};
  Probe fused{"mad q d*d",0,8,[wide](const Inputs& data, uint32_t, uint32_t* out) {
    for (size_t n=0;n<4;++n) {
      const uint64_t s=wide(data,2*n)+uint64_t(int64_t(int32_t(data.a[16+n]))*int32_t(data.a[24+n]));
      std::memcpy(out+2*n,&s,8);
    }
  },0};
  return {{"mul_q",1,128,in,{product},true},{"add_q",1,128,in,{sum},true},{"mad_q",1,128,in,{fused},true}};
}
}
