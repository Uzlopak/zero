#pragma once
// What the references of the Qwen-Image kernels share: a stage's arguments, its inputs as typed arrays with
// their sizes checked, and the case's outputs laid end to end.
#include "core/status.hpp"
#include "studio/reference.hpp"
#include <cstring>
#include <stdfloat>
#include <string>
#include <vector>

namespace zero {
class ImageReference {
 public:
  ImageReference(const StudioCase& spec, const StudioBytes& inputs, size_t stage=0)
      : spec_(spec), inputs_(inputs), args_(spec.stages[stage].args) {}  // a parsed case has a stage
  [[nodiscard]] Result<uint32_t> u32(size_t i) const {
    if (i>=args_.size()) return failure("studio: too few arguments");
    return parse_number<uint32_t>(args_[i],"argument");
  }
  // The input buffer of argument `i`, of at least `count` elements.
  template<class T> [[nodiscard]] Result<std::vector<T>> input(size_t i, size_t count) const {
    if (i>=args_.size()) return failure("studio: too few arguments");
    const auto found=inputs_.find(args_[i]);
    if (found==inputs_.end() || found->second.size()<count*sizeof(T))
      return failure("studio: missing or short input "+args_[i]);
    std::vector<T> out(found->second.size()/sizeof(T));
    std::memcpy(out.data(),found->second.data(),out.size()*sizeof(T));
    return out;
  }
  // The output of argument `i`: its contents before the run (zero unless it is also an input), at least `count`.
  template<class T> [[nodiscard]] Result<std::vector<T>> output(size_t i, size_t count) const {
    if (i>=args_.size()) return failure("studio: too few arguments");
    size_t bytes=0;
    for (const auto& buffer:spec_.buffers) if (buffer.name==args_[i]) bytes=buffer.bytes;
    if (bytes<count*sizeof(T)) return failure("studio: short output "+args_[i]);
    std::vector<T> out(bytes/sizeof(T));
    if (const auto found=inputs_.find(args_[i]);found!=inputs_.end() && found->second.size()==bytes)
      std::memcpy(out.data(),found->second.data(),bytes);
    return out;
  }
 private:
  const StudioCase& spec_;
  const StudioBytes& inputs_;
  const std::vector<std::string>& args_;
};
// Appends an output, in the order of the case's `outputs`.
template<class T> void studio_append(std::vector<char>& to, const std::vector<T>& values) {
  const auto* bytes=reinterpret_cast<const char*>(values.data());
  to.insert(to.end(),bytes,bytes+values.size()*sizeof(T));
}
template<class T> std::vector<char> studio_bytes(const std::vector<T>& values) {
  std::vector<char> out;
  studio_append(out,values);
  return out;
}
}
