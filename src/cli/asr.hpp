#pragma once
#include "core/status.hpp"
#include <span>
#include <string>
#include <string_view>

namespace zero::cli {
struct AsrOptions {
  std::string model, audio, language, context;
  uint32_t max_tokens = 1024;
  uint32_t chunk_seconds = 1200;
  bool json = false, stream = false;
};
[[nodiscard]] Result<AsrOptions> parse_asr(std::span<const std::string_view> args);
[[nodiscard]] Result<std::string> format_asr(std::string_view language, std::string_view text, bool exhausted,
                                             bool json);
[[nodiscard]] std::string_view asr_help();
[[nodiscard]] Result<int> run_asr(std::span<const std::string_view> args);
} // namespace zero::cli
