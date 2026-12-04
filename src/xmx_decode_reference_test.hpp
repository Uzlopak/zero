#pragma once
#include "model_moe.hpp"
#include "nvfp4_codec.hpp"
#include "test_support.hpp"
#include <array>
#include <cmath>
#include <cstring>
#include <span>

namespace zero::xmx_screen_test {
inline double half_value(uint16_t bits) {
  const uint32_t exponent=(bits>>10u)&31u,mantissa=bits&1023u;
  const double magnitude=exponent?std::ldexp(double(1024u+mantissa),int(exponent)-25)
                                  :std::ldexp(double(mantissa),-24);
  return bits&0x8000u?-magnitude:magnitude;
}
inline void check_planes(std::span<const uint16_t> planes,std::span<const float> input) {
  test_require(planes.size()==3*input.size(),"activation-plane buffer has wrong extent");
  for (size_t i=0;i<input.size();++i) {
    const double value=half_value(planes[i])+std::ldexp(half_value(planes[input.size()+i]),-12)+
        std::ldexp(half_value(planes[2*input.size()+i]),-24);
    test_require(value==double(input[i]),"admitted activation lost bits in its three-plane split");
  }
}
inline void check_reference(std::span<const uint8_t> raw,std::span<const float> input,
                            std::span<const ModelMoeRoute> routes,std::span<const float> scales,
                            std::span<const float> output,std::array<double,2> beta={0.7,1.25}) {
  constexpr uint32_t h=2304,n=1152;
  // Decode original GGUF rows; never use the GPU's packed addressing or K tree.
  for (size_t slot=0;slot<routes.size();++slot) {
    const uint32_t expert=routes[slot].expert;
    for (uint32_t row:std::array{0u,1u,3u,4u,7u,15u,575u,1151u}) {
      std::array<double,2> dots{};
      for (size_t role=0;role<2;++role) {
        const size_t first=(size_t(expert)*2*n+role*n+row)*(h/64);
        for (size_t block=0;block<h/64;++block) {
          BlockNVFP4 values{};
          std::memcpy(&values,raw.data()+(first+block)*sizeof(values),sizeof(values));
          for (uint32_t k=0;k<64;++k)
            dots[role]+=double(nvfp4_value(values,k))*input[block*64+k];
        }
        dots[role]*=scales[expert];
      }
      const double gate=beta[0]*std::tanh(dots[0]/beta[0])/(1+std::exp(-dots[0]));
      const double up=beta[1]*std::tanh(dots[1]/beta[1]);
      test_require(std::abs(output[slot*n+row]-gate*up)<=2e-5,
          "Gate/Up exceeds independent double-precision reference bound");
    }
  }
}
}
