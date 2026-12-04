#include "int8_activation_planes.hpp"
#include <algorithm>
#include <cmath>
namespace zero {
Result<Int8ActivationPlanes> split_int8_activations(std::span<const float> input,uint32_t planes) {
  if (!planes || planes>4 || input.empty() || input.size()>65536 || input.size()%32)
    return failure("INT8 activation planes require 1..4 planes and complete K32 groups");
  if (!std::ranges::all_of(input,[](float x){return std::isfinite(x);}))
    return failure("INT8 activation planes require finite inputs",ErrorCode::validation);
  Int8ActivationPlanes out{planes,std::vector<int32_t>(input.size()/32),std::vector<int8_t>(input.size()*planes)};
  for (size_t group=0;group<out.exponent.size();++group) {
    double peak=0;
    for (uint32_t j=0;j<32;++j) peak=std::max(peak,std::abs(double(input[group*32+j])));
    if (peak==0) continue;
    int exponent=std::ilogb(peak)-6;
    if (std::ldexp(127.0,exponent)<peak) ++exponent;
    out.exponent[group]=exponent;
    for (uint32_t j=0;j<32;++j) {
      double residual=input[group*32+j];
      for (uint32_t p=0;p<planes;++p) {
        const int e=exponent-7*int(p);
        const double scaled=std::ldexp(residual,-e),floor=std::floor(scaled),fraction=scaled-floor;
        int q=int(floor);
        if (fraction>0.5 || (fraction==0.5 && (q&1))) ++q;
        if (q<-127 || q>127) return failure("INT8 activation plane exceeded its signed range",ErrorCode::internal);
        out.values[(group*planes+p)*32+j]=int8_t(q);
        residual-=std::ldexp(double(q),e);
      }
    }
  }
  return out;
}
}
