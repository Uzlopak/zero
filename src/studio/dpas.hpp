#pragma once
#include <algorithm>
#include <bit>
#include <cstddef>
#include <cstdint>

namespace zero {
// The FP32 sum of one FP16 `dpas` of depth 8, bit for bit as the Arc 140T computes it. Intel does not document it; it was measured, and
// studio/dense_q5k_prefill/compare/ checks it. Two sums run side by side: the first starts from the value so far and takes the channel pairs
// 0-1, 4-5, 8-9 and 12-13, the other starts from zero and takes the rest. They are added at the end.
// A pair and its sum are added in one step: each term is rounded down to 27 bits below the largest exponent, where a product's exponent is
// the sum of its factors' exponents, and the total is rounded once to FP32.
class Dpas {
 public:
  static float add16(float sum, const float* x, const float* w) {
    float other=0.f;
    for (size_t c=0;c<16;c+=4) {
      sum=pair(sum,x+c,w+c);
      other=pair(other,x+c+2,w+c+2);
    }
    return sum+other;
  }
  // Two chained instructions: the 32 channels of a sub-block.
  static float add32(float sum, const float* x, const float* w) { return add16(add16(sum,x,w),x+16,w+16); }

 private:
  // A zero gives -127, below every product of two FP16 numbers other than zero (2^-48 and up), so zeros never set the exponent.
  static int exponent(float v) { return int((std::bit_cast<uint32_t>(v)>>23)&255u)-127; }
  static double power(int e) { return std::bit_cast<double>(uint64_t(e+1023)<<52); }
  static int64_t down(double v) {
    const auto i=static_cast<int64_t>(v);
    return i-(v<static_cast<double>(i));
  }
  static float pair(float sum, const float* x, const float* w) {
    const int top=std::max(exponent(sum),std::max(exponent(x[0])+exponent(w[0]),exponent(x[1])+exponent(w[1])));
    if (top<-100) return sum;
    const double scale=power(27-top);
    const int64_t total=down(sum*scale)+down(double(x[0])*w[0]*scale)+down(double(x[1])*w[1]*scale);
    return static_cast<float>(static_cast<double>(total)*power(top-27));
  }
};

inline constexpr float kDpasOnes[32]={1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1};
}
