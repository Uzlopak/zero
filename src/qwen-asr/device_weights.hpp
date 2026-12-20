#pragma once
#include "core/status.hpp"
#include "ze/arena.hpp"

#include <map>
#include <string>
#include <string_view>

namespace zero {
class SafeTensorsFile;
namespace asr {
// Device views remain valid until this owner is destroyed; the context must outlive it.
class DeviceWeights {
 public:
  [[nodiscard]] static Result<DeviceWeights> load(ZeContext& context, std::string_view model,
      std::string_view generation, std::string_view preprocessor, const SafeTensorsFile& file);
  [[nodiscard]] Result<const ZeBuffer*> find(std::string_view name) const;
  size_t count() const { return tensors_.size(); }
  size_t logical_bytes() const { return logical_bytes_; }
  size_t uploaded_bytes() const { return uploaded_bytes_; }
  size_t reserved_bytes() const { return arena_.reserved(); }

 private:
  explicit DeviceWeights(ZeArena arena) : arena_(std::move(arena)) {}
  ZeArena arena_;
  std::map<std::string, ZeBuffer, std::less<>> tensors_;
  size_t logical_bytes_ = 0, uploaded_bytes_ = 0;
};
}
}
