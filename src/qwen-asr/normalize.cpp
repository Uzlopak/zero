#include "qwen-asr/tokenizer.hpp"
#include <utf8proc.h>

#include <cstdlib>
#include <limits>
#include <memory>

namespace zero::asr {
Result<std::vector<int32_t>> encode_text(const Tokenizer& tokenizer, std::string_view text) {
  if (text.empty()) return tokenizer.encode(text);
  if (text.size() > size_t(std::numeric_limits<utf8proc_ssize_t>::max()))
    return failure("ASR input exceeds normalization limit", ErrorCode::invalid_argument);
  utf8proc_uint8_t* bytes = nullptr;
  const auto length = utf8proc_map(reinterpret_cast<const utf8proc_uint8_t*>(text.data()),
      static_cast<utf8proc_ssize_t>(text.size()), &bytes,
      static_cast<utf8proc_option_t>(UTF8PROC_STABLE | UTF8PROC_COMPOSE));
  std::unique_ptr<utf8proc_uint8_t, decltype(&std::free)> normalized(bytes, &std::free);
  if (length < 0) {
    const auto code = length == UTF8PROC_ERROR_INVALIDUTF8 ? ErrorCode::invalid_argument : ErrorCode::internal;
    return failure(std::string("ASR text normalization failed: ") + utf8proc_errmsg(length), code);
  }
  return tokenizer.encode(std::string_view(reinterpret_cast<const char*>(normalized.get()), size_t(length)));
}
}
