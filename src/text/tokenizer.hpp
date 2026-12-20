#pragma once
#include "core/status.hpp"

#include <array>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <optional>
#include <span>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

namespace zero {
class GgufFile;

class Tokenizer {
 public:
  // The vocabulary borrows the file mapping for the lifetime of the tokenizer.
  [[nodiscard]] static Result<Tokenizer> create(const GgufFile& file);
  [[nodiscard]] static Result<Tokenizer> create(GgufFile&&) = delete;

  struct ByteBpe {
    std::vector<std::string> tokens, merges;
    std::vector<int32_t> special_ids, added_ids;
    std::optional<int32_t> bos, eos, pad;
  };
  [[nodiscard]] static Result<Tokenizer> create_qwen2(ByteBpe);

  size_t size() const { return tokens_.size(); }
  bool byte_bpe() const { return bpe_; }  // individual pieces have no sentence-prefix adjustment
  std::optional<int32_t> bos_id() const { return bos_; }
  std::optional<int32_t> eos_id() const { return eos_; }
  std::optional<int32_t> pad_id() const { return pad_; }
  auto named_special_tokens() const { return std::span(named_tokens_); }
  std::optional<int32_t> special_id(std::string_view piece) const;
  std::string_view match_special(std::string_view text, bool include_trailing_prefix = false) const;
  bool is_special(int32_t id) const {
    return id >= 0 && size_t(id) < tokens_.size() && special_id(tokens_[size_t(id)]) == id;
  }

  // Ordinary BPE text never interprets literal control-token spellings.
  [[nodiscard]] Result<std::vector<int32_t>> encode(std::string_view text, bool add_bos = false) const;
  // Explicit control IDs are rendered as their vocabulary spelling.
  [[nodiscard]] Result<std::string> decode(std::span<const int32_t> ids) const;

 private:
  struct Merge { int32_t id; uint32_t rank; };
  Tokenizer() = default;
  [[nodiscard]] Status initialize(const GgufFile&);
  [[nodiscard]] Status encode_bpe(std::string_view, std::vector<int32_t>&) const;
  [[nodiscard]] Status encode_spm(std::string_view, std::vector<int32_t>&) const;
  [[nodiscard]] Result<int32_t> byte_id(unsigned char byte) const;
  int32_t normal_id(std::string_view text) const;

  bool bpe_{};
  bool add_space_prefix_{};
  std::string_view pre_;
  std::shared_ptr<const std::vector<std::string>> owned_tokens_;
  std::vector<std::string_view> tokens_;
  std::vector<int32_t> types_;
  std::vector<float> scores_;
  std::unordered_map<std::string_view, int32_t> ids_;
  std::unordered_map<std::string_view, int32_t> special_;
  std::vector<int32_t> user_defined_;
  std::vector<int32_t> added_ids_;
  std::unordered_map<uint64_t, Merge> merges_;
  std::array<int32_t, 256> byte_ids_{};
  std::optional<int32_t> bos_, eos_, pad_, unk_;
  std::vector<std::pair<std::string_view, std::string_view>> named_tokens_;
  std::vector<std::vector<std::string_view>> special_prefix_{256};
};

} // namespace zero
