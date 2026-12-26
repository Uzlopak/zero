#include "format/gguf_decode.hpp"
#include "core/test_support.hpp"
#include <vector>

namespace {
using namespace zero;
constexpr uint8_t one_lo=0x00, one_hi=0x3c;  // FP16 1.0
std::vector<float> decode(GgufType type, const std::vector<uint8_t>& raw, size_t values) {
  std::vector<float> out(values);
  test_ok(gguf_decode_row(type,raw,out));
  return out;
}
}
int main() {
  {  // Q8_0: scale, then int8.
    std::vector<uint8_t> raw(34,0); raw[0]=one_lo; raw[1]=one_hi; raw[2]=5; raw[33]=uint8_t(-3);
    const auto v=decode(GgufType::Q8_0,raw,32);
    test_require(v[0]==5 && v[31]==-3 && v[1]==0,"Q8_0");
  }
  {  // Q4_K and Q5_K: d, dmin, 12 packed scales. Sub-block 0: scale 2, min 1; sub-block 1: scale 3, min 0.
    std::vector<uint8_t> raw(144,0); raw[0]=one_lo; raw[1]=one_hi; raw[2]=one_lo; raw[3]=one_hi;
    raw[4]=2; raw[5]=3; raw[8]=1; raw[16]=0x47;  // low nibble 7, high nibble 4
    const auto v=decode(GgufType::Q4_K,raw,256);
    test_require(v[0]==2*7-1 && v[32]==3*4 && v[1]==-1,"Q4_K");
    std::vector<uint8_t> five(176,0); for (size_t i=0;i<16;++i) five[i]=raw[i];
    five[16]=0x03;       // fifth bit of value 0 in sub-blocks 0 and 1
    five[48]=0x47;
    const auto w=decode(GgufType::Q5_K,five,256);
    test_require(w[0]==2*23-1 && w[32]==3*20,"Q5_K");
  }
  {  // Q4_K sub-block 5 takes its scale from split bit fields.
    std::vector<uint8_t> raw(144,0); raw[1]=one_hi; raw[4+9]=0x05; raw[4+1]=0x40;  // scale 5 + 1<<4 = 21
    raw[16+64]=0x30;  // sub-block 5 is the high nibble of the third 32-byte group
    test_require(decode(GgufType::Q4_K,raw,256)[5*32]==21*3,"Q4_K high sub-blocks");
  }
  {  // Q6_K: low nibbles, two high bits, int8 scales, then the FP16 scale.
    std::vector<uint8_t> raw(210,0); raw[0]=0x21; raw[128]=0x39;  // q1: 1|1<<4=17, q3: 2|3<<4=50
    raw[192]=2; raw[192+4]=3; raw[208]=one_lo; raw[209]=one_hi;
    const auto v=decode(GgufType::Q6_K,raw,256);
    test_require(v[0]==2*(17-32) && v[64]==3*(50-32),"Q6_K");
  }
  {  // IQ4_XS: scale, 2 high bits per sub-block, 4 low bytes, codebook indices.
    std::vector<uint8_t> raw(136,0); raw[0]=one_lo; raw[1]=one_hi;
    raw[2]=0x02;  // high bits of sub-block 0
    raw[4]=0x31;  // low nibbles: sub-block 0 = 1, sub-block 1 = 3
    raw[8]=0xf0;  // value 0: index 0, value 16: index 15
    raw[8+16]=0x08;
    const auto v=decode(GgufType::IQ4_XS,raw,256);
    test_require(v[0]==(33-32)*-127.f && v[16]==113.f && v[32]==(3-32)*1.f,"IQ4_XS");
  }
  {  // Plain formats.
    test_require(decode(GgufType::F32,{0,0,0x80,0x3f},1)[0]==1,"F32");
    test_require(decode(GgufType::BF16,{0x80,0x3f},1)[0]==1,"BF16");
    test_require(decode(GgufType::F16,{one_lo,one_hi},1)[0]==1,"F16");
  }
  {  // Each block of a row has its own place and scale.
    std::vector<uint8_t> raw(68,0); raw[1]=one_hi; raw[2]=5; raw[35]=0x40; raw[36]=7;  // second scale 2.0
    const auto v=decode(GgufType::Q8_0,raw,64);
    test_require(v[0]==5 && v[32]==14 && v[33]==0,"two Q8_0 blocks");
    std::vector<uint8_t> k4(288,0); k4[1]=one_hi; k4[4]=2; k4[16]=7;
    for (size_t i=0;i<144;++i) k4[144+i]=k4[i];
    k4[145]=0x40;
    const auto w=decode(GgufType::Q4_K,k4,512);
    test_require(w[0]==14 && w[256]==28,"two Q4_K blocks");
    test_require(decode(GgufType::F32,{0,0,0x80,0x3f,0,0,0,0x40},2)[1]==2,"an F32 row");
    test_require(decode(GgufType::BF16,{0x80,0x3f,0x00,0x40},2)[1]==2,"a BF16 row");
    test_require(decode(GgufType::F16,{one_lo,one_hi,0,0x40},2)[1]==2,"an F16 row");
  }
  {  // The second half of a Q6_K block has its own low bits, high bits and scales.
    std::vector<uint8_t> raw(210,0); raw[64]=0x21; raw[128+32]=0x39; raw[192+8]=4; raw[192+12]=5;
    raw[208]=one_lo; raw[209]=one_hi;
    const auto v=decode(GgufType::Q6_K,raw,256);
    test_require(v[128]==4*(17-32) && v[192]==5*(50-32) && v[0]==0,"Q6_K second half");
  }
  std::vector<float> out(256);
  std::vector<uint8_t> shorter(135);
  test_require(!gguf_decode_row(GgufType::IQ4_XS,shorter,out),"accepted a short row");
  test_require(!gguf_row_bytes(GgufType::Q4_K,100) && !gguf_row_bytes(GgufType::Unknown,32),"accepted a bad row");
}
