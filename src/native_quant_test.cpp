#include "native_quant.hpp"
#include "test_support.hpp"
#include <array>
#include <cmath>
#include <limits>

using namespace zero;
int main() {
  for (unsigned code=0; code<256; ++code) {
    const unsigned e=(code&127u)>>3u, m=code&7u;
    auto value=native_e4m3(uint8_t(code));
    if ((code&127u)==127u) { test_require(!value,"E4M3 NaN accepted"); continue; }
    const float expected=std::ldexp(float(e?m+8u:m),e?int(e)-10:-9)*(code&128u?-1.0f:1.0f);
    test_require(test_value(std::move(value))==expected,"E4M3 exhaustive decode");
  }
  test_require(test_value(native_e8m0(0))==std::ldexp(1.0f,-127),"E8M0 subnormal");
  for(unsigned code=0;code<255;++code)
    test_require(test_value(native_e8m0(uint8_t(code)))==std::ldexp(1.0f,int(code)-127),"E8M0 exhaustive");
  test_require(!native_e8m0(255),"E8M0 NaN accepted");
  const std::array<uint8_t,16> packed{0x21,0x43,0x65,0x87,0xa9,0xcb,0xed,0x0f,
                                    0x21,0x43,0x65,0x87,0xa9,0xcb,0xed,0x0f};
  const std::array<uint8_t,2> scales{0x38,0x40};
  std::array<float,32> out{};
  test_ok(native_nvfp4_row(packed,scales,3.0f,2.0f,out));
  test_require(out[0]==0.75f && out[1]==1.5f && out[16]==1.5f && out[17]==3.0f,
               "adjacent nibbles and independent K16 scales");
  test_require(!native_nvfp4_row(packed,scales,1,0,out),"zero denominator");
  test_require(!native_nvfp4_row(packed,scales,-1,1,out),"negative amax");
  test_require(!native_nvfp4_row(packed,scales,std::numeric_limits<float>::infinity(),1,out),"infinite amax");
  test_require(!native_nvfp4_row(packed,scales,1,1,std::span(out).first(31)),"tail rejected");
  std::array<uint8_t,32> mx{}; mx.fill(0x38);
  const std::array<uint8_t,1> mxscale{126};
  test_ok(native_mxfp8_row(mx,mxscale,out));
  for(float v:out) test_require(v==0.5f,"MXFP8 /32 scale");
  mx[0]=127;test_require(!native_mxfp8_row(mx,mxscale,out),"MXFP8 weight NaN");
  std::cout<<"PASS native quantization\n";
}
