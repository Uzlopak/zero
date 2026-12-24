#pragma once
// Looks up the matrices of one GGUF by name and checks their shapes.
#include "qwen-image/config.hpp"
#include <limits>
#include <string>
#include <string_view>
#include <unordered_map>

namespace zero::qwen_image {
// GGUF lists dimensions innermost first: {columns} or {columns, rows}.
class Binder {
 public:
  Binder(std::span<const GgufTensor> tensors, std::span<const uint8_t> file, std::string_view prefix)
      : file_(file), prefix_(prefix) {
    for (const auto& tensor:tensors) named_.emplace(tensor.name,&tensor);
  }
  bool has(const std::string& name) const { return named_.contains(prefix_+name); }
  // A zero `rows` or `columns` accepts any size.
  [[nodiscard]] Result<Matrix> bind(const std::string& name, uint64_t rows, uint64_t columns) {
    const auto found=named_.find(prefix_+name);
    if (found==named_.end()) return failure("Qwen-Image: missing tensor "+name,ErrorCode::validation);
    const GgufTensor& t=*found->second;
    const uint64_t got_columns=t.shape.empty()?0:t.shape[0];
    const uint64_t got_rows=t.shape.size()<2?1:t.shape[1];
    constexpr uint64_t limit=std::numeric_limits<uint32_t>::max();
    if (t.shape.empty() || t.shape.size()>2 || !got_columns || !got_rows || got_columns>limit || got_rows>limit ||
        (rows && got_rows!=rows) || (columns && got_columns!=columns))
      return failure("Qwen-Image: bad shape of "+name,ErrorCode::validation);
    if (t.byte_offset>file_.size() || t.byte_size>file_.size()-t.byte_offset)
      return failure("Qwen-Image: tensor outside the file: "+name,ErrorCode::validation);
    ++bound_;
    return Matrix{t.type,file_.subspan(t.byte_offset,t.byte_size),static_cast<uint32_t>(got_rows),
                  static_cast<uint32_t>(got_columns)};
  }
  size_t bound() const { return bound_; }
 private:
  std::span<const uint8_t> file_;
  std::string prefix_;
  std::unordered_map<std::string,const GgufTensor*> named_;
  size_t bound_{};
};
}
