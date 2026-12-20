#include "serve/audio.hpp"
#include "qwen-asr/output.hpp"
#include <algorithm>
#include <array>
#include <simdjson.h>
#include <strings.h>

namespace zero::serve {
namespace {
using View = std::string_view;
View trim(View s) {
  while (s.starts_with(' ') || s.starts_with('\t')) s.remove_prefix(1);
  while (s.ends_with(' ') || s.ends_with('\t')) s.remove_suffix(1);
  return s;
}
bool same(View a, View b) {
  return a.size() == b.size() && !a.contains('\0') && !strncasecmp(a.data(), b.data(), a.size());
}
View take(View& s, View delim) {
  const size_t pos = s.find(delim);
  const auto part = s.substr(0, pos);
  s.remove_prefix(pos == s.npos ? s.size() : pos + delim.size());
  return trim(part);
}
View unquote(View s) {
  if (s.size() >= 2 && s.front() == '"' && s.back() == '"') return s.substr(1, s.size() - 2);
  return s;
}
Result<View> field_name(View headers) {
  View name;
  bool disposition = false, type = false, filename = false;
  while (!headers.empty()) {
    auto line = take(headers, "\r\n");
    if (line.find_first_of("\r\n\0", 0, 3) != View::npos) return failure("invalid part header");
    const auto key = take(line, ":");
    if (same(key, "Content-Type") && !type && !trim(line).empty()) {
      type = true;
      continue;
    }
    if (!same(key, "Content-Disposition") || disposition || !same(take(line, ";"), "form-data"))
      return failure("invalid multipart disposition");
    disposition = true;
    while (!line.empty()) {
      auto param = take(line, ";");
      const auto attr = take(param, "=");
      param = trim(param);
      if (param.empty() || param.starts_with('"') != param.ends_with('"'))
        return failure("invalid part parameter");
      if (same(attr, "name") && name.empty()) {
        name = unquote(param);
        if (name.empty()) return failure("missing form field name");
      } else if (same(attr, "filename") && !filename) {
        filename = true; // Metadata only. Never open a client-supplied path.
      } else
        return failure("invalid part parameter");
    }
  }
  if (name.empty() || (filename && name != "file")) return failure("invalid form field name");
  return name;
}
} // namespace

Result<audio::Pcm16View> audio_input(std::span<const uint8_t> bytes) {
  ZERO_ASSIGN(pcm, audio::parse_wav(bytes, http_body_limit / 2));
  if (pcm.sample_rate != 16000 || pcm.frames < 201)
    return failure("audio requires 16 kHz PCM16 WAV with at least 201 samples");
  return pcm;
}

Result<AudioUpload> parse_upload(View type, View body) {
  if (body.size() > http_body_limit) return failure("audio upload exceeds 8 MiB");
  if (!same(take(type, ";"), "multipart/form-data"))
    return failure("expected multipart/form-data", ErrorCode::unsupported);
  if (!same(take(type, "="), "boundary")) return failure("missing multipart boundary");
  const auto boundary = unquote(trim(type));
  if (boundary.empty() || boundary.size() > 70 ||
      boundary.find_first_not_of("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'()+_,-./:=?") !=
          View::npos)
    return failure("invalid multipart boundary");
  const std::string marker = "--" + std::string(boundary);
  const std::string delimiter = "\r\n" + marker;
  if (!body.starts_with(marker)) return failure("missing multipart opening");
  body.remove_prefix(marker.size());
  AudioUpload out{};
  constexpr std::array<View, 5> fields{"file", "language", "prompt", "response_format", "model"};
  std::array<bool, fields.size()> seen{};
  while (!body.starts_with("--")) {
    if (!body.starts_with("\r\n")) return failure("invalid multipart separator");
    body.remove_prefix(2);
    const auto h = body.substr(0, 4096).find("\r\n\r\n");
    if (h == View::npos) return failure("missing or oversized multipart headers");
    ZERO_ASSIGN(name, field_name(body.substr(0, h)));
    const auto i = std::ranges::find(fields, name);
    if (i == fields.end() || std::exchange(seen[size_t(i - fields.begin())], true))
      return failure("unknown or duplicate multipart field");
    body.remove_prefix(h + 4);
    size_t pos = 0;
    for (;;) {
      pos = body.find(delimiter, pos);
      if (pos == View::npos) return failure("incomplete multipart request");
      const auto rest = body.substr(pos + delimiter.size());
      if (rest.starts_with("--") || rest.starts_with("\r\n")) break;
      ++pos;
    }
    const auto data = body.substr(0, pos);
    body.remove_prefix(pos + delimiter.size());
    if (name == "file") {
      ZERO_ASSIGN(pcm, audio_input({reinterpret_cast<const uint8_t*>(data.data()), data.size()}));
      out.pcm = pcm;
      continue;
    }
    if (data.size() > (name == "prompt" ? 4096u : 64u) || data.contains('\0') || !simdjson::validate_utf8(data))
      return failure("invalid or oversized transcription field");
    if (name == "language") {
      ZERO_ASSIGN(language, asr::normalize_language(data));
      out.language = std::move(language);
    } else if (name == "prompt")
      out.prompt = data;
    else if (name == "response_format") {
      if (data != "json" && data != "text") return failure("expected response_format json or text");
      out.plain = data == "text";
    } else if (data != "qwen3-asr")
      return failure("expected model qwen3-asr");
  }
  if (!seen[0] || (body != "--" && body != "--\r\n")) return failure("missing file or invalid multipart close");
  return out;
}
} // namespace zero::serve
