#include "cli/asr.hpp"
#include <array>

namespace zero::cli {
std::string_view asr_help() {
  return "usage: zero asr --model DIR --audio FILE [--language LANGUAGE] [--context TEXT] "
         "[--max-tokens N] [--output text|json] [--stream | --chunk-seconds N]\n"
         "--chunk-seconds targets 1 to 1200 seconds per offline chunk (default 1200). "
         "Each chunk resets recognition context and gets its own token limit.\n"
         "--stream emits JSON lines every two seconds. Use --audio - for raw mono PCM16LE at 16 kHz.\n"
         "Streaming starts a new window at a 100 ms pause after 25 seconds or at 35 seconds.\n"
         "Transcribe an audio file. Language is detected automatically when omitted; "
         "the default token limit is 1024.\n";
}

Result<AsrOptions> parse_asr(std::span<const std::string_view> args) {
  AsrOptions options;
  std::array<bool, 7> seen{};
  for (size_t i = 0; i < args.size(); ++i) {
    auto flag = args[i];
    if (flag == "--stream") {
      if (options.stream) return failure("duplicate --stream");
      options.stream = true;
      continue;
    }
    size_t id = 0;
    if (flag == "--model" || flag == "-m")
      id = 0;
    else if (flag == "--audio")
      id = 1;
    else if (flag == "--language")
      id = 2;
    else if (flag == "--context")
      id = 3;
    else if (flag == "--max-tokens")
      id = 4;
    else if (flag == "--output")
      id = 5;
    else if (flag == "--chunk-seconds")
      id = 6;
    else
      return failure("unknown ASR option: " + std::string(flag));
    if (seen[id]) return failure("duplicate ASR option: " + std::string(flag));
    seen[id] = true;
    if (++i == args.size() || args[i].empty() || args[i].starts_with("--") ||
        args[i].find('\0') != std::string_view::npos)
      return failure(std::string(flag) + " needs a value");
    const auto value = args[i];
    switch (id) {
    case 0:
      options.model = value;
      break;
    case 1:
      options.audio = value;
      break;
    case 2:
      options.language = value;
      break;
    case 3:
      options.context = value;
      break;
    case 4: {
      ZERO_ASSIGN(n, parse_number<uint32_t>(value, flag));
      if (!n) return failure("--max-tokens must be positive");
      options.max_tokens = n;
      break;
    }
    case 5:
      if (value == "json")
        options.json = true;
      else if (value != "text")
        return failure("--output must be text or json");
      break;
    case 6: {
      ZERO_ASSIGN(n, parse_number<uint32_t>(value, flag));
      if (!n || n > 1200) return failure("--chunk-seconds must be between 1 and 1200");
      options.chunk_seconds = n;
      break;
    }
    }
  }
  if (!seen[0] || !seen[1]) return failure("--model and --audio are required");
  if (options.stream && seen[6]) return failure("--chunk-seconds requires offline transcription");
  if (options.stream && seen[5] && !options.json) return failure("--stream requires JSON output");
  if (options.audio == "-" && !options.stream) return failure("raw PCM on stdin requires --stream");
  if (options.stream) options.json = true;
  return options;
}

namespace {
// Reject invalid sequences, including overlong forms, surrogates and code points above U+10FFFF.
bool valid_utf8(std::string_view s) {
  for (size_t i = 0; i < s.size();) {
    const auto c = static_cast<unsigned char>(s[i]);
    if (c < 0x80) {
      ++i;
      continue;
    }
    size_t n;
    uint32_t cp;
    if (c >= 0xc2 && c <= 0xdf) {
      n = 2;
      cp = c & 0x1f;
    } else if (c >= 0xe0 && c <= 0xef) {
      n = 3;
      cp = c & 0x0f;
    } else if (c >= 0xf0 && c <= 0xf4) {
      n = 4;
      cp = c & 7;
    } else
      return false;
    if (n > s.size() - i) return false;
    for (size_t j = 1; j < n; ++j) {
      const auto next = static_cast<unsigned char>(s[i + j]);
      if ((next & 0xc0) != 0x80) return false;
      cp = (cp << 6) | (next & 0x3f);
    }
    if ((n == 3 && cp < 0x800) || (n == 4 && cp < 0x10000) || (cp >= 0xd800 && cp <= 0xdfff) || cp > 0x10ffff)
      return false;
    i += n;
  }
  return true;
}
std::string quote(std::string_view value) {
  constexpr char hex[] = "0123456789abcdef";
  std::string out = "\"";
  for (char byte : value) {
    const auto c = static_cast<unsigned char>(byte);
    switch (c) {
    case '"':
      out += "\\\"";
      break;
    case '\\':
      out += "\\\\";
      break;
    case '\b':
      out += "\\b";
      break;
    case '\f':
      out += "\\f";
      break;
    case '\n':
      out += "\\n";
      break;
    case '\r':
      out += "\\r";
      break;
    case '\t':
      out += "\\t";
      break;
    default:
      if (c < 0x20) {
        out += "\\u00";
        out += hex[c >> 4];
        out += hex[c & 15];
      } else
        out += static_cast<char>(c);
    }
  }
  out += '"';
  return out;
}
} // namespace
Result<std::string> format_asr(std::string_view language, std::string_view text, bool exhausted, bool json) {
  if (!json) return std::string(text) + "\n";
  if (!valid_utf8(language) || !valid_utf8(text)) return failure("ASR JSON output requires valid UTF-8");
  return "{\"language\":" + quote(language) + ",\"text\":" + quote(text) +
         ",\"exhausted\":" + (exhausted ? "true" : "false") + "}\n";
}
} // namespace zero::cli
