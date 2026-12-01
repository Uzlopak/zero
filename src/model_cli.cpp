#include "model_cli.hpp"

#include "gguf.hpp"
#include "loading_progress.hpp"
#include "model_ngram.hpp"
#include "mtp_model.hpp"
#include "model_runner.hpp"
#include "model_prefill.hpp"
#include "model_sampling.hpp"
#include "model_speculative.hpp"
#include "specialization_ids.hpp"
#include "tokenizer.hpp"

#include <algorithm>
#include <charconv>
#include <chrono>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <limits>
#include <map>
#include <unistd.h>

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

Result<std::string_view> chat_template(const GgufFile& file) {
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
    if (!selected.empty() && selected != entry) return failure("ambiguous Inkling chat templates", ErrorCode::validation);
    selected = entry;
  }
  return selected;
}

Result<int32_t> special(const Tokenizer& tokenizer, std::string_view spelling) {
  if (const auto id = tokenizer.special_id(spelling)) return *id;
  return failure("missing Inkling special token " + std::string(spelling), ErrorCode::validation);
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

Result<InklingChat> InklingChat::create(const GgufFile& file, const Tokenizer& tokenizer) {
  ZERO_ASSIGN(source, chat_template(file));
  if (!is_inkling_template(source))
    return failure("GGUF requires the shipped Inkling single-user chat template", ErrorCode::unsupported);
  InklingChat chat(tokenizer);
  const auto tokenizer_model = file.metadata().find("tokenizer.ggml.model");
  if (tokenizer_model == file.metadata().end() || tokenizer_model->second.text != "gpt2")
    return failure("Inkling chat requires a byte-level GPT-2 tokenizer", ErrorCode::unsupported);
  ZERO_ASSIGN(system, special(tokenizer, "<|message_system|>"));
  chat.system_ = system;
  ZERO_ASSIGN(user, special(tokenizer, "<|message_user|>"));
  chat.user_ = user;
  ZERO_ASSIGN(model, special(tokenizer, "<|message_model|>"));
  chat.model_ = model;
  ZERO_ASSIGN(text, special(tokenizer, "<|content_text|>"));
  chat.text_ = text;
  ZERO_ASSIGN(end, special(tokenizer, "<|end_message|>"));
  chat.end_ = end;
  ZERO_ASSIGN(stop, special(tokenizer, "<|content_model_end_sampling|>"));
  chat.stop_ = stop;
  if ((tokenizer.eos_id() != chat.stop_ && tokenizer.eot_id() != chat.stop_) ||
      tokenizer.eos_id() == chat.end_ || tokenizer.eot_id() == chat.end_)
    return failure("GGUF EOS/EOT must identify Inkling's end of sampling", ErrorCode::validation);
  return chat;
}

Result<std::vector<int32_t>> InklingChat::prompt(std::string_view user_text, double effort) const {
  if (!std::isfinite(effort) || effort < 0 || effort > 0.99)
    return failure("Inkling reasoning effort must be in [0, 0.99]");
  std::string instruction = "Thinking effort level: ";
  if (effort == 0) instruction += '0';
  else {
    char number[32];
    const auto format = effort >= 1e-4 ? std::chars_format::fixed : std::chars_format::scientific;
    const auto [end, error] = std::to_chars(number, number + sizeof(number), effort, format);
    if (error != std::errc{}) return failure("could not format Inkling reasoning effort", ErrorCode::internal);
    instruction.append(number, end);
  }
  std::vector<int32_t> tokens{system_, text_};
  ZERO_ASSIGN(effort_tokens, tokenizer_.encode(instruction));
  tokens.insert(tokens.end(), effort_tokens.begin(), effort_tokens.end());
  tokens.insert(tokens.end(), {end_, user_, text_});
  ZERO_ASSIGN(user_tokens, tokenizer_.encode(user_text));
  tokens.insert(tokens.end(), user_tokens.begin(), user_tokens.end());
  // The shipped template leaves the next model message header to the model.
  tokens.push_back(end_);
  return tokens;
}

Result<std::vector<int32_t>> InklingChat::begin_answer(std::string_view user_text) {
  ZERO_ASSIGN(ids, prompt(user_text));
  // Use the template's assistant text segment as the continuation so the
  // requested token budget goes to the visible answer.
  ids.insert(ids.end(), {model_, text_});
  content_ = Content::text;
  pending_utf8_.clear();
  return ids;
}

Result<std::vector<int32_t>> InklingChat::turn(std::string_view user_text,
    std::optional<std::string_view> system, bool first) {
  std::vector<int32_t> ids;
  if (first) {
    // The template renders system messages ahead of the effort preamble.
    if (system) {
      ZERO_ASSIGN(system_tokens, tokenizer_.encode(*system));
      ids = {system_, text_};
      ids.insert(ids.end(), system_tokens.begin(), system_tokens.end());
      ids.push_back(end_);
    }
    ZERO_ASSIGN(opening, prompt(user_text));
    ids.insert(ids.end(), opening.begin(), opening.end());
  } else {
    ZERO_ASSIGN(user_tokens, tokenizer_.encode(user_text));
    ids = {user_, text_};
    ids.insert(ids.end(), user_tokens.begin(), user_tokens.end());
    ids.push_back(end_);
  }
  ids.insert(ids.end(), {model_, text_});
  content_ = Content::text;
  pending_utf8_.clear();
  return ids;
}

bool InklingChat::is_stop(int32_t token) const {
  return token == stop_ || token == tokenizer_.eos_id() || token == tokenizer_.eot_id();
}

Result<std::string> InklingChat::push(int32_t token) {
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
  ZERO_ASSIGN(piece, tokenizer_.decode(std::span(&token, 1)));
  if (tokenizer_.special_id(piece) == token) {
    if (piece.starts_with("<|content_") || piece.starts_with("<|message_")) {
      content_ = Content::outside;
      return finish();
    }
    return {};
  }
  return content_ == Content::text ? utf8_prefix(pending_utf8_, piece) : std::string{};
}

Result<std::string> InklingChat::finish() {
  if (pending_utf8_.empty()) return {};
  pending_utf8_.clear();
  return std::string(replacement);
}


std::vector<KernelTotal> kernel_totals(const ModelProfile& profile) {
  std::map<std::string, KernelTotal> by_name;
  for (const auto& entry : profile.entries) {
    auto& total = by_name[entry.name];
    total.name = entry.name;
    total.gpu_ms += entry.gpu_ms;
    ++total.dispatches;
  }
  std::vector<KernelTotal> totals;
  totals.reserve(by_name.size());
  for (auto& item : by_name) totals.push_back(std::move(item.second));
  // The map yields name order, which a stable sort keeps for equal times.
  std::ranges::stable_sort(totals, std::ranges::greater{}, &KernelTotal::gpu_ms);
  return totals;
}
} // namespace model_cli_detail

namespace {
using Clock = std::chrono::steady_clock;
using Seconds = std::chrono::duration<double>;
using Milliseconds = std::chrono::duration<double, std::milli>;

enum class Drafter { none, model, ngram, early_exit, mtp };

struct Options {
  std::string gguf;
  std::string_view prompt;
  uint32_t max_tokens;
  std::optional<double> top_p;
  uint64_t seed;
  uint32_t draft_tokens = 0;
  Drafter drafter = Drafter::none;
  bool trace_ids = false;
  bool profile_e2e = false;
  bool expert_prefill = false;
  uint32_t prefill_batch=INKLING_DEFAULT_PREFILL_BATCH;
  bool prefill_fallback=true;
  std::string mtp{};  // DSpark speculator weights
};

Result<Options> parse_options(int argc, char** argv) {
  std::optional<std::string_view> file, prompt, limit, p, seed, draft, mtp_drafts, prefill;
  std::optional<Drafter> drafter;
  bool trace_ids = false;
  bool profile_e2e = false;
  bool expert_prefill = false,strict_prefill=false;
  std::string_view speculator;
  for (int i = 1; i < argc; ++i) {
    const std::string_view flag = argv[i];
    if (flag=="--no-prefill-fallback") {
      if (strict_prefill) return failure("duplicate --no-prefill-fallback");
      strict_prefill=true; continue;
    }
    if (flag == "--trace-token-ids") {
      if (trace_ids) return failure("duplicate --trace-token-ids");
      trace_ids = true;
      continue;
    }
    if (flag == "--profile-e2e") {
      if (profile_e2e) return failure("duplicate --profile-e2e");
      profile_e2e = true;
      continue;
    }
    if (flag == "--expert-prefill") {
      if (expert_prefill) return failure("duplicate --expert-prefill");
      expert_prefill = true;
      continue;
    }
    if (flag == "--mtp") {
      if (drafter) return failure("select only one decoding mode");
      if (i == argc - 1 || !*argv[i + 1]) return failure("--mtp needs a SafeTensors file");
      speculator = argv[++i];
      drafter = Drafter::mtp;
      continue;
    }
    if (flag == "--speculative" || flag == "--ngram-draft" ||
        flag == "--early-exit-draft" || flag == "--no-speculative") {
      if (drafter) return failure("select only one decoding mode");
      drafter = flag == "--speculative" ? Drafter::model
                : flag == "--ngram-draft" ? Drafter::ngram
                : flag == "--early-exit-draft" ? Drafter::early_exit : Drafter::none;
      continue;
    }
    auto* value = flag == "--gguf" ? &file : flag == "--prompt" ? &prompt :
                  flag == "--max-tokens" ? &limit : flag == "--top-p" ? &p :
                  flag == "--seed" ? &seed : flag == "--draft-tokens" ? &draft :
                  flag == "--mtp-drafts" ? &mtp_drafts : flag == "--prefill-batch" ? &prefill : nullptr;
    if (!value) return failure("unknown option " + std::string(flag));
    if (value->has_value() || i == argc - 1)
      return failure("duplicate option or missing value for " + std::string(flag));
    *value = argv[++i];
  }
  if (!file || file->empty() || !prompt || !limit)
    return failure("--gguf, --prompt and --max-tokens are required");
  ZERO_ASSIGN(max_tokens, parse_number<uint32_t>(*limit, "--max-tokens"));
  uint64_t seed_value = 0;
  if (seed) {
    ZERO_ASSIGN(parsed_seed, parse_number<uint64_t>(*seed, "--seed"));
    seed_value = parsed_seed;
  }
  Options options{std::string(*file), *prompt, max_tokens, std::nullopt, seed_value};
  if (options.max_tokens == 0) return failure("--max-tokens must be positive");
  if (p) {
    ZERO_ASSIGN(top_p, parse_number<double>(*p, "--top-p"));
    options.top_p = top_p;
    if (!(*options.top_p > 0 && *options.top_p <= 1))
      return failure("--top-p must be in (0, 1]");
  }
  options.drafter = drafter.value_or(options.top_p || options.max_tokens == 1 ? Drafter::none : Drafter::ngram);
  options.trace_ids = trace_ids;
  options.profile_e2e = profile_e2e;
  options.prefill_fallback=!strict_prefill && !profile_e2e;
  options.expert_prefill = expert_prefill || options.drafter!=Drafter::mtp;
  if (prefill) {
    ZERO_ASSIGN(width,parse_number<uint32_t>(*prefill,"--prefill-batch"));
    if (!packed_prefill_width(width)) return failure("prefill batch must be a multiple of 64 from 64 through 1024");
    if (!options.expert_prefill) return failure("--prefill-batch requires packed prefill");
    options.prefill_batch=width;
  }
  options.mtp = speculator;
  if (options.drafter == Drafter::mtp && options.top_p)
    return failure("--mtp with --prompt decodes greedily; sample with --chat");
  if (options.drafter == Drafter::mtp && options.expert_prefill)
    return failure("--mtp does not combine with --expert-prefill");
  if (mtp_drafts) {
    // The speculator's spelling of --draft-tokens.
    if (options.drafter != Drafter::mtp || draft)
      return failure("--mtp-drafts needs --mtp and replaces --draft-tokens");
    draft = mtp_drafts;
  }
  if (draft && options.drafter == Drafter::none)
    return failure("--draft-tokens requires a draft mode");
  if (options.drafter != Drafter::none) {
    const auto default_count = options.drafter == Drafter::model ? 5u
                             : options.drafter == Drafter::mtp ? INKLING_PREFILL_BATCH - 1u : 3u;
    options.draft_tokens = default_count;
    if (draft) {
      ZERO_ASSIGN(count, parse_number<uint32_t>(*draft, "--draft-tokens"));
      options.draft_tokens = count;
    }
    if (options.drafter == Drafter::ngram) {
      if (options.draft_tokens < 3 || options.draft_tokens >= INKLING_PREFILL_BATCH)
        return failure("--ngram-draft requires 3 to 7 draft tokens");
    } else if (options.draft_tokens == 0 || options.draft_tokens >= INKLING_PREFILL_BATCH) {
      return failure("--draft-tokens must be between 1 and 7");
    }
  }
  return options;
}

Status print_profile(std::string_view label, const ModelProfile& profile) {
  struct Total { double ms{}; uint64_t bytes{}; };
  std::map<std::string, Total> totals;
  for (const auto& entry : profile.entries) {
    std::string category = "Non-MoE";
    if (entry.name == "attention_boundary_route") category = "Boundary+Route";
    else if (entry.name == "embedding" || entry.name == "embedding_norm") category = "Embedding lookup";
    else if (entry.name == "final_rms" || entry.name.starts_with("lm_head")) category = "Final RMSNorm + Q8_0 LM-Head";
    else if (entry.name.find("greedy") != std::string::npos) category = "GPU route/token verification";
    else if (entry.name.find("moe router") != std::string::npos || entry.name == "moe_route") category = "Route";
    else if (entry.name == "moe_gate_up" || entry.name == "xmx gate and up" ||
             entry.name == "compact gate fallback" || entry.name == "split expert input") category = "Gate/Up";
    else if (entry.name.starts_with("moe_down") || entry.name == "xmx down" ||
             entry.name == "compact down fallback" || entry.name.starts_with("moe_reduce") ||
             entry.name.find("handoff") != std::string::npos) category = "Down";
    else if (entry.name.find("moe") != std::string::npos) category = "MoE other";
    auto& total = totals[category];
    total.ms += entry.gpu_ms;
    total.bytes += entry.modeled_bytes;
  }
  const auto emit = [&](std::string_view category) {
    const auto it = totals.find(std::string(category));
    const Total value = it == totals.end() ? Total{} : it->second;
    const double gbps = value.ms > 0.0 ? double(value.bytes) / value.ms / 1.0e6 : 0.0;
    std::cerr << "profile=" << label << " stage=\"" << category << "\" ms=" << value.ms
              << " modeled_GBps=" << gbps << " modeled_bytes=" << value.bytes << '\n';
  };
  std::cerr << "profile=" << label << " total_gpu_ms=" << profile.total_ms
            << " dispatches=" << profile.entries.size() << '\n';
  emit("Embedding lookup"); emit("Non-MoE"); emit("Route"); emit("Gate/Up"); emit("Down");
  emit("Boundary+Route");
  emit("MoE other"); emit("Final RMSNorm + Q8_0 LM-Head"); emit("GPU route/token verification");
  const auto& non_moe = totals["Non-MoE"];
  auto substage = [&](std::string_view name, auto predicate) {
    double ms = 0.0; uint64_t bytes = 0;
    for (const auto& entry : profile.entries)
      if (predicate(entry.name)) { ms += entry.gpu_ms; bytes += entry.modeled_bytes; }
    std::cerr << "profile=" << label << " substage=\"" << name << "\" ms=" << ms
              << " modeled_GBps=" << (ms > 0 ? double(bytes) / ms / 1.0e6 : 0.0) << '\n';
  };
  substage("QKV/O", [](std::string_view n) { return n == "qkv" || n.find("attention_project") != n.npos; });
  substage("ShortConv", [](std::string_view n) { return n.find("conv") != n.npos; });
  substage("GQA", [](std::string_view n) { return n.find("attention") != n.npos && n.find("project") == n.npos; });
  substage("Rank-64 Loop Gates", [](std::string_view n) { return n.find("control") != n.npos || n.find("loop") != n.npos; });
  std::cerr << "profile=" << label << " unaccounted_gpu_ms="
            << std::max(0.0, profile.total_ms - (totals["Embedding lookup"].ms + non_moe.ms + totals["Boundary+Route"].ms +
                                                 totals["Route"].ms + totals["Gate/Up"].ms + totals["Down"].ms +
                                                 totals["MoE other"].ms + totals["Final RMSNorm + Q8_0 LM-Head"].ms +
                                                 totals["GPU route/token verification"].ms)) << '\n';
  for (const auto& kernel : model_cli_detail::kernel_totals(profile))
    std::cerr << "profile=" << label << " kernel=\"" << kernel.name << "\" ms=" << kernel.gpu_ms
              << " dispatches=" << kernel.dispatches << '\n';
  if (!std::cerr) return failure("writing model profile failed", ErrorCode::io);
  return {};
}

Result<int> generate(const Options& options) {
  LoadingBar loading(std::cerr,isatty(STDERR_FILENO));
  const auto load_start = Clock::now();
  ZERO_ASSIGN(file, GgufFile::open(options.gguf));
  ZERO_ASSIGN(tokenizer, Tokenizer::create(file));
  const auto tokenizer_loaded = Clock::now();
  ZERO_ASSIGN(chat, model_cli_detail::InklingChat::create(file, tokenizer));
  ZERO_ASSIGN(prompt, chat.begin_answer(options.prompt));
  const auto positions = uint64_t(prompt.size()) + options.max_tokens - 1;
  if (positions > std::numeric_limits<uint32_t>::max())
    return failure("prompt and generation exceed the position range");
  const auto runner_start = Clock::now();
  const std::vector<uint32_t> prompt_ids(prompt.begin(),prompt.end());
  using Speculation = ModelRunner::Speculation;
  using DraftRouting = ModelRunner::DraftRouting;
  const bool ngram = options.drafter == Drafter::ngram;
  const bool early_exit = options.drafter == Drafter::early_exit;
  const bool model_draft = options.drafter == Drafter::model || early_exit;
  const bool mtp = options.drafter == Drafter::mtp;
  std::optional<MtpModel> speculator;
  if (mtp) {
    ZERO_ASSIGN(weights, MtpModel::open(options.mtp));
    if (!weights.has_config_file())
      std::cerr << "mtp: no config.json beside the weights; using the released mtp_config\n";
    speculator.emplace(std::move(weights));
  }
  const auto speculation = mtp ? Speculation::mtp
                         : ngram && !options.top_p ? Speculation::ngram
                         : !model_draft ? Speculation::disabled
                         : options.top_p ? Speculation::scalar : Speculation::batched;
  const uint32_t width = !mtp && options.draft_tokens < INKLING_SMALL_VERIFY_BATCH
                   ? INKLING_SMALL_VERIFY_BATCH : INKLING_PREFILL_BATCH;
  ZERO_ASSIGN(runner, ModelRunner::create(file, static_cast<uint32_t>(positions), speculation, width,
                     early_exit ? DraftRouting::full : DraftRouting::top_two,
                     options.top_p ? 0u : uint32_t(tokenizer.size()), options.expert_prefill,
                     std::nullopt, speculator ? &*speculator : nullptr,
                     mtp ? options.draft_tokens : INKLING_PREFILL_BATCH - 1,options.prefill_batch));
  runner.allow_prefill_fallback(options.prefill_fallback,[](uint32_t from,uint32_t to)->Status {
    std::cerr<<"GPU device lost during prefill at batch "<<from<<"; reloading and replaying at batch "<<to<<".\n";
    if (!std::cerr) return failure("writing prefill recovery notice failed",ErrorCode::io);
    return {};
  });
  runner.enable_profile(options.profile_e2e);
  if (options.draft_tokens) ZERO_CHECK(runner.warmup(prompt_ids.front()));
  const auto prefill_start = Clock::now();
  if (model_draft && options.max_tokens > 1) ZERO_CHECK(runner.draft_prefill(prompt_ids));
  NgramDraft history;
  if (ngram) history.append(prompt_ids);
  ZERO_ASSIGN(prefill_logits, runner.prefill(prompt_ids));
  const auto prefill_end = Clock::now();
  const auto prefill_profile = runner.profile();
  if (options.profile_e2e) runner.clear_profile();

  std::mt19937_64 rng(options.seed);
  const auto draw = [&](std::span<const float> logits) -> Result<int32_t> {
    // The checkpoint pads the LM head beyond the tokenizer's vocabulary.
    if (logits.size() < tokenizer.size()) return failure("LM head is smaller than the vocabulary", ErrorCode::validation);
    const auto visible = logits.first(tokenizer.size());
    return options.top_p ? model_cli_detail::sample(visible, options.top_p, rng)
                         : model_cli_detail::greedy_token(visible, runner);
  };
  std::string pending_text;
  std::string pending_trace;
  const auto flush = [&]() -> Status {
    if (!pending_trace.empty()) {
      if (!(std::cerr << pending_trace)) return failure("streaming token trace failed", ErrorCode::io);
      pending_trace.clear();
    }
    if (!pending_text.empty() && !(std::cout << pending_text << std::flush))
      return failure("streaming model output failed", ErrorCode::io);
    pending_text.clear();
    return {};
  };
  runner.on_submit(flush);

  ZERO_ASSIGN(token, draw(prefill_logits));
  uint32_t generated = 0;
  size_t decode_steps = 0, rounds = 0, proposed = 0, accepted = 0, matches = 0;
  std::array<size_t, 4> accepted_hist{};
  std::array<size_t, INKLING_PREFILL_BATCH> draft_hist{};
  double draft_ms = 0, verify_ms = 0, matched_verify_ms = 0;
  Seconds decode_time{};
  std::vector<double> decode_gpu_ms;
  const auto emit = [&](int32_t next, bool decoding) -> Status {
    token = next;
    if (!chat.is_stop(token)) {
      if (ngram) {
        const auto start = Clock::now();
        history.append(uint32_t(token));
        if (decoding) {
          const auto elapsed = Clock::now() - start;
          decode_time += elapsed;
          draft_ms += Milliseconds(elapsed).count();
        }
      }
      if (options.trace_ids) {
        char digits[16];
        const auto* end = std::to_chars(digits, digits + sizeof(digits), token).ptr;
        pending_trace.append("token_id=").append(digits, size_t(end - digits)).push_back('\n');
      }
      ZERO_ASSIGN(piece, chat.push(token));
      pending_text += piece;
      ++generated;
    }
    return {};
  };
  ZERO_CHECK(emit(token, false));
  while (!chat.is_stop(token) && generated < options.max_tokens) {
    const auto start = Clock::now();
    if (options.draft_tokens) {
      const auto k = std::min(options.draft_tokens, options.max_tokens - generated - 1);
      ZERO_ASSIGN(round, ([&]() -> Result<SpeculativeRound> {
        if (mtp) {
          std::vector<uint32_t> proposals;
          if (k) {
            ZERO_ASSIGN(drafted, runner.mtp_draft(uint32_t(token)));
            proposals.assign(drafted.begin(), drafted.begin() + k);
          }
          const double drafting = Milliseconds(Clock::now() - start).count();
          ZERO_ASSIGN(verified, verify_ngram(runner, uint32_t(token), proposals, tokenizer.size(), std::nullopt, rng));
          verified.draft_ms = drafting;
          return verified;
        }
        if (!ngram) return speculate(runner, uint32_t(token), k, tokenizer.size(), options.top_p, rng);
        const auto proposals = history.propose(k);
        draft_ms += Milliseconds(Clock::now() - start).count();
        return verify_ngram(runner, uint32_t(token), proposals, tokenizer.size(), options.top_p, rng);
      })());
      decode_time += Clock::now() - start;
      ++rounds;
      matches += round.proposed != 0;
      proposed += round.proposed;
      accepted += round.accepted;
      ++accepted_hist[std::min<size_t>(round.accepted, accepted_hist.size() - 1)];
      ++draft_hist[std::min<size_t>(round.accepted, draft_hist.size() - 1)];
      draft_ms += round.draft_ms;
      verify_ms += round.verify_ms;
      if (round.proposed) matched_verify_ms += round.verify_ms;
      for (const auto next : round.tokens) {
        ++decode_steps;
        ZERO_CHECK(emit(next, true));
        if (chat.is_stop(token)) break;
      }
    } else {
      ZERO_ASSIGN(logits, runner.forward(uint32_t(token)));
      ZERO_ASSIGN(next, draw(logits));
      decode_time += Clock::now() - start;
      ZERO_ASSIGN(gpu_ms, runner.last_gpu_ms());
      decode_gpu_ms.push_back(gpu_ms);
      ++decode_steps;
      ZERO_CHECK(emit(next, true));
    }
  }
  ZERO_ASSIGN(remaining, chat.finish());
  pending_text += remaining;
  ZERO_CHECK(flush());

  // The first sample uses the prefill logits. Count only forward-and-sample pairs in decode throughput.
  const auto load_time = (tokenizer_loaded - load_start) + (prefill_start - runner_start);
  const auto rate = [](size_t tokens, Seconds time) { return time.count() > 0 ? double(tokens) / time.count() : 0.0; };
  std::cerr << std::fixed << std::setprecision(3)
            << "load_ms=" << std::chrono::duration<double, std::milli>(load_time).count()
            << " prefill_tok_per_sec=" << rate(prompt.size(), prefill_end - prefill_start)
            << " decode_tok_per_sec=" << rate(decode_steps, decode_time)
            << " prompt_tokens=" << prompt.size() << " generated_tokens=" << generated
            << " decode_steps=" << decode_steps << " stop=" << (chat.is_stop(token) ? "eos" : "limit")
            << " U=" << runner.mean_active_experts() << " state_slots=" << runner.state_slots()
            << " prefill_batch=" << runner.prefill_batch();
  if (options.draft_tokens) {
    std::cerr << " drafter=" << (mtp ? "mtp" : ngram ? "ngram" : early_exit ? "early-exit" : "model")
              << " draft_tokens=" << options.draft_tokens << " rounds=" << rounds
              << " verification_width=" << runner.verification_width()
              << " draft_top_k=" << runner.draft_top_k()
              << " matched_rounds=" << matches
              << " proposed=" << proposed << " accepted=" << accepted
              << " mean_acceptance_rate=" << (proposed ? double(accepted) / double(proposed) : 0.0)
              << " mean_accepted_draft_tokens=" << (rounds ? double(accepted) / double(rounds) : 0.0)
              << " draft_ms=" << (rounds ? draft_ms / double(rounds) : 0.0)
              << " verify_ms=" << (rounds ? verify_ms / double(rounds) : 0.0)
              << " matched_verify_ms=" << (matches ? matched_verify_ms / double(matches) : 0.0);
    if (mtp) {
      std::cerr << " accepted_histogram=";
      for (size_t i = 0; i < draft_hist.size(); ++i) std::cerr << (i ? "," : "") << draft_hist[i];
    }
  } else if (decode_steps) {
    std::cerr << " verify_ms=" << Milliseconds(decode_time).count() / double(decode_steps);
  }
  if (options.profile_e2e) {
    ZERO_CHECK(print_profile("prefill", prefill_profile));
    ZERO_CHECK(print_profile("decode", runner.profile()));
    std::cerr << "profile=prompt prompt_tokens=" << prompt.size()
              << " prefill_ms=" << Milliseconds(prefill_end - prefill_start).count()
              << " prefill_batch=" << (prompt.size() > 1 ?
                  (options.expert_prefill ? runner.prefill_batch() : INKLING_PREFILL_BATCH) : 1)
              << " prefill_tok_per_sec=" << rate(prompt.size(), prefill_end - prefill_start) << '\n';
    if (options.draft_tokens) {
      std::cerr << "profile=ngram accepted_histogram_0_1_2_3=" << accepted_hist[0] << ','
                << accepted_hist[1] << ',' << accepted_hist[2] << ',' << accepted_hist[3]
                << " mean_accepted_per_round=" << (rounds ? double(accepted) / double(rounds) : 0.0)
                << " ceiling_k3_tok_per_sec="
                << (verify_ms > 0.0 ? 1000.0 * 4.0 / (verify_ms / double(rounds)) : 0.0)
                << " ceiling_k5_tok_per_sec="
                << (verify_ms > 0.0 ? 1000.0 * 6.0 / (verify_ms / double(rounds)) : 0.0) << '\n';
    }
  }
  if (!decode_gpu_ms.empty()) {
    std::ranges::sort(decode_gpu_ms);
    const auto percentile = [&](double p) {
      const auto last = decode_gpu_ms.size() - 1;
      const double rank = p * double(last);
      const auto lower = static_cast<size_t>(rank);
      return std::lerp(decode_gpu_ms[lower], decode_gpu_ms[std::min(lower + 1, last)], rank - double(lower));
    };
    std::cerr << " decode_gpu_p50_ms=" << percentile(0.50) << " decode_gpu_p95_ms=" << percentile(0.95);
  }
  std::cerr << '\n';
  if (!std::cerr) return failure("writing model timing summary failed", ErrorCode::io);
  return 0;
}
} // namespace

int run_model_cli(int argc, char** argv) {
  const auto result = [&]() -> Result<int> {
    ZERO_ASSIGN(options, parse_options(argc, argv));
    return generate(options);
  }();
  if (result) return *result;
  std::cerr << "model CLI: " << result.error().message << '\n';
  return result.error().code == ErrorCode::invalid_argument ? 2 : 1;
}

} // namespace zero
