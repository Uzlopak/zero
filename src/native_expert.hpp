#pragma once
#include "safetensors.hpp"

namespace zero {
// Borrowed checked view; the SafeTensorsFile owner must outlive this view.
// This loads one native expert projection, not a complete inference model.
class NativeExpertView {
 public:
  [[nodiscard]] static Result<NativeExpertView> create(const SafeTensorsFile&,std::string_view name);
  [[nodiscard]] Status decode_row(uint64_t expert,uint64_t row,std::span<float> output) const;
  uint64_t experts() const { return experts_; }
  uint64_t rows() const { return rows_; }
  uint64_t columns() const { return columns_; }
 private:
  const SafeTensor *weight_{},*scale_{},*amax_{},*denominator_{};
  uint64_t experts_{},rows_{},columns_{};
  bool nvfp4_{};
};
}
