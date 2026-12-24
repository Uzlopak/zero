#include "qwen-image/noise.hpp"
#include <array>
#include <cmath>

namespace zero::qwen_image {
void philox_normal(uint64_t seed, std::span<float> out) {
  constexpr float two_pow32_inv=2.3283064e-10f;
  constexpr float two_pow32_inv_2pi=2.3283064e-10f*6.2831855f;
  for (size_t i=0;i<out.size();++i) {
    std::array<uint32_t,4> c{0,0,static_cast<uint32_t>(i),0};
    uint32_t key0=static_cast<uint32_t>(seed), key1=static_cast<uint32_t>(seed>>32);
    for (int round=0;round<10;++round) {
      const uint64_t a=uint64_t(c[0])*0xD2511F53u, b=uint64_t(c[2])*0xCD9E8D57u;
      c={static_cast<uint32_t>(b>>32)^c[1]^key0,static_cast<uint32_t>(b),
         static_cast<uint32_t>(a>>32)^c[3]^key1,static_cast<uint32_t>(a)};
      key0+=0x9E3779B9u; key1+=0xBB67AE85u;
    }
    const float u=static_cast<float>(c[0])*two_pow32_inv+two_pow32_inv/2;
    const float v=static_cast<float>(c[1])*two_pow32_inv_2pi+two_pow32_inv_2pi/2;
    out[i]=std::sqrt(-2.0f*std::log(u))*std::sin(v);
  }
}
}
