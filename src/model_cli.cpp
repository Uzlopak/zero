#include "model_cli.hpp"

#include "gguf.hpp"
#include "model_runner.hpp"
#include "tokenizer.hpp"

#include <algorithm>
#include <charconv>
#include <chrono>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <limits>
#include <stdexcept>

namespace zero {
namespace model_cli_detail {
namespace {

bool is_inkling_template(std::string_view source) {
  constexpr std::string_view clauses[] = {
      R"("user": "<|message_user|>")", R"("assistant": "<|message_model|>")",
      R"("system": "<|message_system|>")",
      R"("<|message_system|><|content_text|>Thinking effort level: ")",
      "reasoning_effort", "emit_thinking_effort()", "num == 0.0 -%}0",
      R"(rtok ~ "<|content_text|>" ~ message.content ~ "<|end_message|>")",
      R"("<|content_model_end_sampling|>")",
  };
  return source.find("add_generation_prompt") == source.npos &&
         std::ranges::all_of(clauses, [&](auto clause) { return source.find(clause) != source.npos; });
}

std::string_view chat_template(const GgufFile& file) {
  constexpr uint32_t kString = 8, kArray = 9;
  const auto& metadata = file.metadata();
  for (const char* key : {"tokenizer.chat_template", "tokenizer.chat_template.default",
                          "tokenizer.chat_templates.default"}) {
    if (const auto it = metadata.find(key); it != metadata.end() && it->second.type == kString &&
        !it->second.text.empty()) return it->second.text;
  }
  const auto it = metadata.find("tokenizer.chat_templates");
  if (it == metadata.end()) return {};
  const auto& templates = it->second;
  if (templates.type == kString) return templates.text;
  if (templates.type != kArray || templates.array_type != kString) return {};
  std::string_view selected;
  for (auto entry : templates.strings) {
    // GGUF usually stores names here, with each source under tokenizer.chat_template.<name>.
    const auto named = metadata.find("tokenizer.chat_template." + std::string(entry));
    if (named != metadata.end() && named->second.type == kString) entry = named->second.text;
    if (!is_inkling_template(entry)) continue;
    if (!selected.empty() && selected != entry) throw std::runtime_error("ambiguous Inkling chat templates");
    selected = entry;
  }
  return selected;
}

int32_t special(const Tokenizer& tokenizer, std::string_view spelling) {
  if (const auto id = tokenizer.special_id(spelling)) return *id;
  throw std::runtime_error("missing Inkling special token " + std::string(spelling));
}

constexpr std::string_view replacement = "\xef\xbf\xbd";

std::string utf8_prefix(std::string& pending, std::string_view bytes) {
  pending.append(bytes);
  std::string ready;
  const auto byte = [&](size_t i) { return static_cast<unsigned char>(pending[i]); };
  size_t start = 0;
  while (start < pending.size()) {
    const unsigned lead = byte(start);
    const size_t width = lead < 0x80 ? 1 : lead >= 0xc2 && lead <= 0xdf ? 2 :
                         lead >= 0xe0 && lead <= 0xef ? 3 : lead >= 0xf0 && lead <= 0xf4 ? 4 : 0;
    size_t next = start + 1;
    for (; next < start + width && next < pending.size(); ++next) {
      const unsigned tail = byte(next);
      if (tail < 0x80 || tail > 0xbf) break;
      if (next == start + 1 && ((lead == 0xe0 && tail < 0xa0) || (lead == 0xed && tail > 0x9f) ||
                                (lead == 0xf0 && tail < 0x90) || (lead == 0xf4 && tail > 0x8f))) break;
    }
    if (width && next == start + width) ready.append(pending, start, width);
    else if (width && next == pending.size()) break;
    else ready.append(replacement);
    start = next;
  }
  pending.erase(0, start);
  return ready;
}

} // namespace

InklingChat::InklingChat(const GgufFile& file, const Tokenizer& tokenizer) : tokenizer_(tokenizer) {
  if (!is_inkling_template(chat_template(file)))
    throw std::runtime_error("GGUF requires the shipped Inkling single-user chat template");
  const auto tokenizer_model = file.metadata().find("tokenizer.ggml.model");
  if (tokenizer_model == file.metadata().end() || tokenizer_model->second.text != "gpt2")
    throw std::runtime_error("Inkling chat requires a byte-level GPT-2 tokenizer");
  system_ = special(tokenizer, "<|message_system|>");
  user_ = special(tokenizer, "<|message_user|>");
  model_ = special(tokenizer, "<|message_model|>");
  text_ = special(tokenizer, "<|content_text|>");
  end_ = special(tokenizer, "<|end_message|>");
  stop_ = special(tokenizer, "<|content_model_end_sampling|>");
  if ((tokenizer.eos_id() != stop_ && tokenizer.eot_id() != stop_) ||
      tokenizer.eos_id() == end_ || tokenizer.eot_id() == end_)
    throw std::runtime_error("GGUF EOS/EOT must identify Inkling's end of sampling");
}

std::vector<int32_t> InklingChat::prompt(std::string_view user_text, double effort) const {
  if (!std::isfinite(effort) || effort < 0 || effort > 0.99)
    throw std::invalid_argument("Inkling reasoning effort must be in [0, 0.99]");
  std::string instruction = "Thinking effort level: ";
  if (effort == 0) instruction += '0';
  else {
    char number[32];
    const auto format = effort >= 1e-4 ? std::chars_format::fixed : std::chars_format::scientific;
    const auto [end, error] = std::to_chars(number, number + sizeof(number), effort, format);
    if (error != std::errc{}) throw std::runtime_error("could not format Inkling reasoning effort");
    instruction.append(number, end);
  }
  std::vector<int32_t> tokens{system_, text_};
  const auto effort_tokens = tokenizer_.encode(instruction);
  tokens.insert(tokens.end(), effort_tokens.begin(), effort_tokens.end());
  tokens.insert(tokens.end(), {end_, user_, text_});
  const auto user_tokens = tokenizer_.encode(user_text);
  tokens.insert(tokens.end(), user_tokens.begin(), user_tokens.end());
  // The shipped template leaves the next model message header to the model.
  tokens.push_back(end_);
  return tokens;
}

std::vector<int32_t> InklingChat::begin_answer(std::string_view user_text) {
  auto ids = prompt(user_text);
  // Use the template's assistant text segment as the continuation so the
  // requested token budget goes to the visible answer.
  ids.insert(ids.end(), {model_, text_});
  content_ = Content::text;
  pending_utf8_.clear();
  return ids;
}

bool InklingChat::is_stop(int32_t token) const {
  return token == stop_ || token == tokenizer_.eos_id() || token == tokenizer_.eot_id();
}

std::string InklingChat::push(int32_t token) {
  if (token == model_) {
    content_ = Content::model_header;
    return finish();
  }
  if (token == end_ || is_stop(token)) {
    content_ = Content::outside;
    return finish();
  }
  if (content_ == Content::outside) return {};
  if (token == text_ && content_ == Content::model_header) {
    content_ = Content::text;
    return {};
  }
  const auto piece = tokenizer_.decode(std::span(&token, 1));
  if (tokenizer_.special_id(piece) == token) {
    if (piece.starts_with("<|content_") || piece.starts_with("<|message_")) {
      content_ = Content::outside;
      return finish();
    }
    return {};
  }
  return content_ == Content::text ? utf8_prefix(pending_utf8_, piece) : std::string{};
}

std::string InklingChat::finish() {
  if (pending_utf8_.empty()) return {};
  pending_utf8_.clear();
  return std::string(replacement);
}

int32_t sample(std::span<const float> logits, std::optional<double> top_p, std::mt19937_64& rng) {
  float maximum = -std::numeric_limits<float>::infinity();
  int32_t best = -1;
  for (size_t i = 0; i < logits.size(); ++i) {
    const float logit = logits[i];
    if (std::isnan(logit) || logit == std::numeric_limits<float>::infinity())
      throw std::runtime_error("invalid model logit");
    if (logit > maximum) {
      maximum = logit;
      best = static_cast<int32_t>(i);
    }
  }
  if (best < 0) throw std::runtime_error("no sampleable model logits");
  if (!top_p) return best;

  struct Candidate { double mass; int32_t token; };
  std::vector<Candidate> candidates;
  candidates.reserve(logits.size());
  double total = 0;
  for (size_t i = 0; i < logits.size(); ++i) {
    const double mass = std::exp(double(logits[i]) - maximum);
    if (mass == 0) continue;
    candidates.push_back({mass, static_cast<int32_t>(i)});
    total += mass;
  }
  if (*top_p < 1) {
    std::ranges::sort(candidates, [](const auto& a, const auto& b) {
      return a.mass != b.mass ? a.mass > b.mass : a.token < b.token;
    });
    const double cutoff = *top_p * total;
    total = 0;
    size_t kept = 0;
    do total += candidates[kept++].mass;
    while (kept < candidates.size() && total < cutoff);
    candidates.resize(kept);
  }
  double draw = double(rng() >> 11) * 0x1.0p-53 * total;
  for (const auto& candidate : candidates) {
    if (draw < candidate.mass) return candidate.token;
    draw -= candidate.mass;
  }
  return candidates.back().token;
}

} // namespace model_cli_detail

namespace {
using Clock = std::chrono::steady_clock;
using Seconds = std::chrono::duration<double>;

struct Options {
  std::string gguf;
  std::string_view prompt;
  uint32_t max_tokens;
  std::optional<double> top_p;
  uint64_t seed;
};

template <typename Number>
Number parse_number(std::string_view value, std::string_view flag) {
  Number number{};
  const char* end = value.data() + value.size();
  const auto [ptr, error] = std::from_chars(value.data(), end, number);
  if (error != std::errc{} || ptr != end) throw std::invalid_argument("invalid " + std::string(flag));
  return number;
}

Options parse_options(int argc, char** argv) {
  std::optional<std::string_view> file, prompt, limit, p, seed;
  for (int i = 1; i < argc; ++i) {
    const std::string_view flag = argv[i];
    auto* value = flag == "--gguf" ? &file : flag == "--prompt" ? &prompt :
                  flag == "--max-tokens" ? &limit : flag == "--top-p" ? &p :
                  flag == "--seed" ? &seed : nullptr;
    if (!value) throw std::invalid_argument("unknown option " + std::string(flag));
    if (value->has_value() || i == argc - 1)
      throw std::invalid_argument("duplicate option or missing value for " + std::string(flag));
    *value = argv[++i];
  }
  if (!file || file->empty() || !prompt || !limit)
    throw std::invalid_argument("--gguf, --prompt and --max-tokens are required");
  Options options{std::string(*file), *prompt, parse_number<uint32_t>(*limit, "--max-tokens"),
                  std::nullopt, seed ? parse_number<uint64_t>(*seed, "--seed") : 0};
  if (options.max_tokens == 0) throw std::invalid_argument("--max-tokens must be positive");
  if (p) {
    options.top_p = parse_number<double>(*p, "--top-p");
    if (!(*options.top_p > 0 && *options.top_p <= 1))
      throw std::invalid_argument("--top-p must be in (0, 1]");
  }
  return options;
}

int generate(const Options& options) {
  const auto load_start = Clock::now();
  const auto file = GgufFile::open(options.gguf);
  const Tokenizer tokenizer(file);
  const auto tokenizer_loaded = Clock::now();
  model_cli_detail::InklingChat chat(file, tokenizer);
  const auto prompt = chat.begin_answer(options.prompt);
  const auto positions = uint64_t(prompt.size()) + options.max_tokens - 1;
  if (positions > std::numeric_limits<uint32_t>::max())
    throw std::invalid_argument("prompt and generation exceed the position range");
  const auto runner_start = Clock::now();
  ModelRunner runner(file, static_cast<uint32_t>(positions));
  const auto prefill_start = Clock::now();
  for (const auto token : std::span(prompt).first(prompt.size() - 1)) runner.forward(token, false);
  const auto prefill_logits = runner.forward(prompt.back());
  const auto prefill_end = Clock::now();

  std::mt19937_64 rng(options.seed);
  const auto draw = [&](std::span<const float> logits) {
    // The checkpoint pads the LM head beyond the tokenizer's vocabulary.
    if (logits.size() < tokenizer.size()) throw std::runtime_error("LM head is smaller than the vocabulary");
    return model_cli_detail::sample(logits.first(tokenizer.size()), options.top_p, rng);
  };
  const auto stream = [&](const std::string& piece) {
    if (!piece.empty() && !(std::cout << piece << std::flush))
      throw std::runtime_error("streaming model output failed");
  };

  auto token = draw(prefill_logits);
  uint32_t generated = 0;
  Seconds decode_time{};
  std::vector<double> decode_gpu_ms;
  while (!chat.is_stop(token)) {
    stream(chat.push(token));
    if (++generated == options.max_tokens) break;
    const auto start = Clock::now();
    token = draw(runner.forward(token));
    decode_time += Clock::now() - start;
    decode_gpu_ms.push_back(runner.last_gpu_ms());
  }
  stream(chat.finish());

  // The first sample uses the prefill logits. Count only forward-and-sample pairs in decode throughput.
  const auto load_time = (tokenizer_loaded - load_start) + (prefill_start - runner_start);
  const auto rate = [](size_t tokens, Seconds time) { return time.count() > 0 ? tokens / time.count() : 0.0; };
  std::cerr << std::fixed << std::setprecision(3)
            << "load_ms=" << std::chrono::duration<double, std::milli>(load_time).count()
            << " prefill_tok_per_sec=" << rate(prompt.size(), prefill_end - prefill_start)
            << " decode_tok_per_sec=" << rate(decode_gpu_ms.size(), decode_time)
            << " prompt_tokens=" << prompt.size() << " generated_tokens=" << generated
            << " decode_steps=" << decode_gpu_ms.size() << " stop=" << (chat.is_stop(token) ? "eos" : "limit")
            << " U=" << runner.mean_active_experts() << " state_slots=" << runner.state_slots();
  if (!decode_gpu_ms.empty()) {
    std::ranges::sort(decode_gpu_ms);
    const auto percentile = [&](double p) {
      const auto last = decode_gpu_ms.size() - 1;
      const double rank = p * last;
      const auto lower = static_cast<size_t>(rank);
      return std::lerp(decode_gpu_ms[lower], decode_gpu_ms[std::min(lower + 1, last)], rank - lower);
    };
    std::cerr << " decode_gpu_p50_ms=" << percentile(0.50) << " decode_gpu_p95_ms=" << percentile(0.95);
  }
  std::cerr << '\n';
  return 0;
}
} // namespace

int run_model_cli(int argc, char** argv) {
  try {
    return generate(parse_options(argc, argv));
  } catch (const std::invalid_argument& error) {
    std::cerr << "model CLI: " << error.what() << '\n';
    return 2;
  } catch (const std::exception& error) {
    std::cerr << "model CLI: " << error.what() << '\n';
    return 1;
  }
}

} // namespace zero
