#include "reference/dflash2/conv.hpp"

namespace zero {
Result<std::vector<float>> dflash2_conv(std::span<const float> x, std::span<const float> dynamic,
                                        std::span<const float> base, uint32_t rows, uint32_t hidden,
                                        uint32_t kernel, uint32_t group, uint32_t side) {
  if (!kernel || !group || hidden%group || side>1) return failure("DFlash2 conv: invalid shape");
  const size_t groups=hidden/group, width=size_t(2)*kernel*groups;
  if (x.size()!=size_t(rows)*hidden || dynamic.size()!=size_t(rows)*width ||
      base.size()!=size_t(2)*kernel*hidden) return failure("DFlash2 conv: input sizes disagree with the shape");
  std::vector<float> out(x.size(),0.f);
  for (size_t t=0;t<rows;++t) {
    for (size_t k=0;k<kernel && k<=t;++k) {
      const float* source=&x[(t-k)*hidden];
      const float* coefficients=&dynamic[t*width+side*kernel*groups+k*groups];
      const float* fixed=&base[(size_t(side)*kernel+k)*hidden];
      for (size_t c=0;c<hidden;++c) out[t*hidden+c]+=(fixed[c]+coefficients[c/group])*source[c];
    }
  }
  return out;
}
}
