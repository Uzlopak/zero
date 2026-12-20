#include "bench/media_http.hpp"
#include "core/file_read.hpp"
#include "decoder_reference.hpp"
#include "encoder_reference.hpp"
#include "qwen-asr/output.hpp"
#include "qwen-asr/prompt.hpp"
#include "qwen-asr/tokenizer.hpp"
#include "reference_io.hpp"
#include <ATen/ATen.h>
#include <ATen/Parallel.h>
#include <algorithm>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <map>
#include <simdjson.h>
#include <span>
#include <string>
#include <utf8proc.h>
#include <vector>

namespace asr_ref {
namespace {
using zero::Tokenizer;
using zero::asr::Transcript;
using zero::media::quote;
constexpr size_t budget = 256;

std::string read(const fs::path& path) {
  std::ifstream input(path, std::ios::binary);
  return checked(zero::read_text(input, path.string()));
}
Tokenizer tokenizer(const fs::path& model) {
  return checked(zero::asr::load_tokenizer(read(model / "vocab.json"), read(model / "merges.txt"),
                                           read(model / "tokenizer_config.json")));
}
std::string utf8_replace(std::string_view text) {
  std::string result;
  for (size_t i = 0; i < text.size();) {
    utf8proc_int32_t cp = 0;
    auto n = utf8proc_iterate(reinterpret_cast<const utf8proc_uint8_t*>(text.data() + i),
                              utf8proc_ssize_t(text.size() - i), &cp);
    if (n > 0) {
      result.append(text.substr(i, size_t(n)));
      i += size_t(n);
      continue;
    }
    const auto c = uint8_t(text[i]);
    size_t width = c >= 0xc2 && c <= 0xdf ? 2 : c >= 0xe0 && c <= 0xef ? 3 : c >= 0xf0 && c <= 0xf4 ? 4 : 1;
    size_t take = 1;
    while (take < width && i + take < text.size() && (uint8_t(text[i + take]) & 0xc0) == 0x80) {
      const auto b = uint8_t(text[i + take]);
      if (take == 1 && ((c == 0xe0 && b < 0xa0) || (c == 0xed && b >= 0xa0) || (c == 0xf0 && b < 0x90) ||
                        (c == 0xf4 && b >= 0x90)))
        break;
      ++take;
    }
    result += "\xef\xbf\xbd";
    i += take;
  }
  return result;
}
std::string decode(const Tokenizer& tok, const std::vector<int32_t>& ids, bool skip_special) {
  std::vector<int32_t> filtered;
  for (auto id : ids)
    if (!skip_special || !tok.is_special(id))
      filtered.push_back(id);
  return utf8_replace(checked(tok.decode(filtered)));
}
std::string rollback(const Tokenizer& tok, std::string_view previous, bool tail) {
  auto ids = checked(zero::asr::encode_text(tok, previous));
  if (tail) {
    const size_t n = std::min(ids.size(), std::max(size_t(1), ids.size() > 5 ? ids.size() - 5 : 0));
    return decode(tok, std::vector<int32_t>(ids.begin(), ids.begin() + std::ptrdiff_t(n)), false);
  }
  size_t end = ids.size() > 5 ? ids.size() - 5 : 0;
  while (end) {
    auto prefix = decode(tok, std::vector<int32_t>(ids.begin(), ids.begin() + std::ptrdiff_t(end)), false);
    if (!prefix.contains("\xef\xbf\xbd"))
      return prefix;
    --end;
  }
  return {};
}
struct Result {
  std::vector<int32_t> tokens;
  std::string raw;
  Transcript parsed;
};
Result infer(const Weights& weights, const Tokenizer& tok, const Tensor& mel, bool eager,
             std::string_view language = {}, std::string_view prefix = {}, bool require_eos = true) {
  auto audio = encode(weights, mel, eager);
  auto prompt = checked(zero::asr::prepare_prompt(tok, "", language, size_t(audio.size(0)), budget));
  auto suffix = checked(zero::asr::encode_text(tok, prefix));
  TORCH_CHECK(prompt.ids.size() + suffix.size() + budget <= 65536, "stream prefix exceeds context");
  prompt.ids.insert(prompt.ids.end(), suffix.begin(), suffix.end());
  auto ids = generate(weights, audio, prompt.ids, eager);
  TORCH_CHECK(!ids.empty(), "empty generation");
  TORCH_CHECK(!require_eos || ids.back() == 151643 || ids.back() == 151645, "incomplete generation");
  auto raw = decode(tok, ids, true);
  auto parsed = zero::asr::parse_output(std::string(prefix) + raw, prompt.language);
  return {std::move(ids), std::move(raw), std::move(parsed)};
}
std::string tokens_json(const std::vector<int32_t>& tokens) {
  std::string result = "[";
  for (auto id : tokens) {
    if (result.size() > 1)
      result += ',';
    result += std::to_string(id);
  }
  return result + "]";
}
std::string result_json(const Result& result) {
  return "{\"tokens\":" + tokens_json(result.tokens) + ",\"language\":" + quote(result.parsed.language) +
         ",\"text\":" + quote(result.parsed.text) + "}";
}
bool same(const Result& a, const Result& b) {
  return a.tokens == b.tokens && a.parsed.language == b.parsed.language && a.parsed.text == b.parsed.text;
}
void print_stream(const fs::path& clip, int64_t frames, bool final, const Result& result) {
  std::cout << "{\"clip\":" << quote(clip.filename().string()) << ",\"frames\":" << frames
            << ",\"final\":" << (final ? "true" : "false")
            << ",\"language\":" << quote(result.parsed.language) << ",\"text\":" << quote(result.parsed.text)
            << ",\"ids\":" << tokens_json(result.tokens) << "}\n"
            << std::flush;
}
void stream(const Options& options, const Weights& weights, const Tokenizer& tok, const fs::path& clip) {
  auto pcm = waveform(clip, true);
  TORCH_CHECK(pcm.dim() == 1, "stream waveform must be mono");
  constexpr int64_t step = 32000;
  const auto count = pcm.numel();
  int64_t consumed = 0;
  size_t chunk_id = 0;
  std::string raw;
  Result last;
  auto update = [&](int64_t end, bool tail) {
    const auto prefix = chunk_id < 2 ? std::string{} : rollback(tok, raw, tail);
    auto current = pcm.slice(0, 0, end).contiguous();
    auto mel = features(current);
    if (!options.native_features.empty()) {
      auto [actual, pass] = native_mel(options.native_features, current, mel);
      TORCH_CHECK(pass, "native feature comparison failed");
      mel = std::move(actual);
    }
    last = infer(weights, tok, mel, true, options.language, prefix, false);
    raw = prefix + last.raw;
    ++chunk_id;
  };
  while (count - consumed >= step) {
    consumed += step;
    update(consumed, false);
    print_stream(clip, consumed, false, last);
  }
  if (consumed < count) {
    consumed = count;
    update(consumed, true);
  }
  print_stream(clip, consumed, true, last);
}
struct Expected {
  std::vector<uint32_t> ids;
  std::string language, text;
};
std::map<std::string, Expected> references(const fs::path& path) {
  std::ifstream input(path);
  TORCH_CHECK(input, "cannot open reference ", path.string());
  std::map<std::string, Expected> result;
  std::string line;
  while (std::getline(input, line)) {
    simdjson::dom::parser parser;
    simdjson::dom::element doc;
    std::string_view hash, language, text;
    simdjson::dom::array ids;
    TORCH_CHECK(!parser.parse(line).get(doc) && !doc["pcm_sha256"].get(hash) &&
                    !doc.at_pointer("/reference/language").get(language) &&
                    !doc.at_pointer("/reference/text").get(text) &&
                    !doc.at_pointer("/reference/tokens").get(ids),
                "invalid reference JSON line");
    Expected value;
    value.language = language;
    value.text = text;
    for (auto id : ids) {
      uint64_t n;
      TORCH_CHECK(!id.get(n) && n <= UINT32_MAX, "invalid reference token");
      value.ids.push_back(uint32_t(n));
    }
    TORCH_CHECK(!value.ids.empty(), "empty reference tokens");
    result[std::string(hash)] = std::move(value);
  }
  TORCH_CHECK(input.eof(), "reference read failed");
  return result;
}
void check_native(const Options& options) {
  const auto records = references(options.reference);
  TempDir temp(options.build);
  for (size_t i = 0; i < options.clips.size(); ++i) {
    auto pcm = waveform(options.clips[i], false).to(at::kFloat).contiguous();
    auto it = records.find(checksum(pcm));
    TORCH_CHECK(it != records.end(), "no reference for ", options.clips[i].string());
    const auto path = temp.path / std::to_string(i);
    save(path.string() + ".f32", pcm.data_ptr<float>(), size_t(pcm.numel()) * sizeof(float));
    save(path.string() + ".ids", it->second.ids.data(), it->second.ids.size() * sizeof(uint32_t));
    const auto text = it->second.language + "\n" + it->second.text;
    save(path.string() + ".txt", text.data(), text.size());
    std::cout << i << ' ' << options.clips[i].string() << '\n' << std::flush;
  }
  execute(options.build / "qwen_asr_transcriber_test",
          {{"ZERO_ASR_TEST_MODEL", options.model.string()}, {"ZERO_ASR_CORPUS", temp.path.string()}},
          std::to_string(options.clips.size()));
}
} // namespace

bool transcripts(const Options& options, const Weights& weights) {
  if (options.action == "check-native") {
    check_native(options);
    return true;
  }
  if (options.action != "window" && options.action != "stream" && options.action != "compare")
    return false;
  at::set_num_threads(4);
  const auto tok = tokenizer(options.model);
  bool passed = true;
  for (const auto& clip : options.clips) {
    if (options.action == "stream") {
      stream(options, weights, tok, clip);
      continue;
    }
    auto pcm = waveform(clip, false).to(at::kFloat).contiguous();
    auto mel = features(pcm);
    TORCH_CHECK(mel.dim() == 2 && mel.size(0) == 128 && mel.size(1) == pcm.numel() / 160 &&
                    at::isfinite(mel).all().item<bool>(),
                "invalid reference mel features");
    const auto expected = infer(weights, tok, mel, options.action == "window");
    if (options.action == "window") {
      std::cout << "{\"clip\":" << quote(clip.filename().string())
                << ",\"pcm_sha256\":" << quote(checksum(pcm)) << ",\"reference\":" << result_json(expected)
                << "}\n"
                << std::flush;
      continue;
    }
    auto [native, feature_pass] = native_mel(options.build, pcm, mel);
    TORCH_CHECK(native.sizes() == mel.sizes() && at::isfinite(native).all().item<bool>(),
                "invalid native mel features");
    auto delta = (native.to(at::kDouble) - mel.to(at::kDouble)).abs();
    const auto actual = infer(weights, tok, native, false);
    const bool exact = same(expected, actual);
    std::cout << std::setprecision(17) << "{\"clip\":" << quote(clip.filename().string())
              << ",\"pcm_sha256\":" << quote(checksum(pcm)) << ",\"frames\":" << mel.size(1)
              << ",\"max_abs\":" << delta.max().item<double>()
              << ",\"mean_abs\":" << delta.mean().item<double>()
              << ",\"feature_pass\":" << (feature_pass ? "true" : "false")
              << ",\"reference\":" << result_json(expected) << ",\"native\":" << result_json(actual)
              << ",\"exact\":" << (exact ? "true" : "false") << "}\n"
              << std::flush;
    passed &= feature_pass && exact;
  }
  return passed;
}
} // namespace asr_ref
