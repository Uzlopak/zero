#pragma once
// The KV cache type, by llama.cpp's flags -ctk/--cache-type-k and -ctv/--cache-type-v: f32 (the default) or nvfp4
// (vLLM's QAT rows, qwen4_kv_nvfp4.hpp). One cache holds keys and values in one format, so both must name it.
#include "core/status.hpp"
#include <optional>
#include <string_view>

namespace zero {
enum class KvCacheType { f32, nvfp4 };
[[nodiscard]] bool is_kv_cache_type_flag(std::string_view flag);
struct KvCacheTypes {
  std::optional<KvCacheType> keys, values;
  // flag is one of the four spellings; each of keys and values may be given once.
  [[nodiscard]] Status set(std::string_view flag, std::string_view value);
  // The cache's type: f32 when neither is given, else the type both name.
  [[nodiscard]] Result<KvCacheType> both() const;
};
}
