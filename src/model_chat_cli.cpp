#include "file_read.hpp"
#include "model_chat.hpp"

#include "gguf.hpp"
#include "loading_progress.hpp"
#include "model_chat_draft.hpp"
#include "model_cli.hpp"
#include "model_runner.hpp"
#include "model_prefill.hpp"
#include "model_weights.hpp"
#include "mtp_model.hpp"
#include "terminal.hpp"
#include "tokenizer.hpp"

#include <algorithm>
#include <cmath>
#include <fstream>
#include <iostream>

namespace zero {
Result<ChatOptions> parse_chat_options(int argc, const char* const* argv) {
  bool chat = false, plain = false, ngram = false, strict_prefill = false;
  std::optional<std::string_view> file, system, request, temperature, top_p, seed, limit, speculator, drafts, prefill;
  std::optional<std::string_view> jinja_dir;
  std::optional<std::string_view> verify_width;
  bool apply_template = false;
  for (int i = 1; i < argc; ++i) {
    const std::string_view flag = argv[i];
    if (flag == "--apply-chat-template") {
      if (apply_template) return failure("duplicate --apply-chat-template");
      apply_template = true;
      continue;
    }
    if (flag=="--no-prefill-fallback") {
      if (strict_prefill) return failure("duplicate --no-prefill-fallback");
      strict_prefill=true; continue;
    }
    if (flag == "--conversation") {
      if (chat) return failure("duplicate --conversation");
      chat = true;
      continue;
    }
    if (flag == "--no-speculative" || flag == "--ngram-draft") {
      auto& mode = flag == "--ngram-draft" ? ngram : plain;
      if (mode) return failure("duplicate " + std::string(flag));
      mode = true;
      continue;
    }
    auto* value = flag == "--model" ? &file : flag == "--system-prompt" ? &system :
                  flag == "--chat-request" ? &request : flag == "--jinja-dir" ? &jinja_dir :
                  flag == "--temp" ? &temperature : flag == "--top-p" ? &top_p :
                  flag == "--seed" ? &seed : flag == "--predict" ? &limit :
                  flag == "--mtp" ? &speculator : flag == "--mtp-drafts" || flag == "--spec-draft-n-max" ? &drafts :
                  flag == "--mtp-verify-width" ? &verify_width :
                  flag == "--prefill-batch" ? &prefill : nullptr;
    if (!value) return failure("unknown chat option " + std::string(flag));
    if (value->has_value() || i == argc - 1)
      return failure("duplicate option or missing value for " + std::string(flag));
    *value = argv[++i];
  }
  if (!chat || !file || file->empty())
    return failure("usage: zero --conversation --model FILE [--system-prompt TEXT | --chat-request FILE|-] [--temp T] "
                   "[--apply-chat-template] [--jinja-dir DIR] [--top-p P] [--seed N] [--predict N] [--prefill-batch N] [--no-prefill-fallback] "
                   "[--no-speculative | --ngram-draft | --mtp FILE [--mtp-drafts K] [--mtp-verify-width 4|8]]");
  if (speculator && speculator->empty()) return failure("--mtp needs a SafeTensors file");
  if (int(plain) + int(ngram) + int(speculator.has_value()) > 1)
    return failure("select only one chat decoding mode");
  if (drafts && !speculator) return failure("--mtp-drafts needs --mtp");
  if (verify_width && !speculator) return failure("--mtp-verify-width needs --mtp");
  if (prefill && speculator) return failure("--prefill-batch cannot be combined with --mtp");
  ChatOptions options;
  if (apply_template && !request) return failure("--apply-chat-template requires --chat-request");
  if (jinja_dir && jinja_dir->empty()) return failure("--jinja-dir requires a directory");
  if (jinja_dir) options.jinja_dir = *jinja_dir;
  options.apply_template = apply_template;
  if (request && (request->empty() || system))
    return failure("--chat-request needs a file or '-' and takes system messages from the request");
  if (request) options.request = *request;
  options.gguf = *file;
  if (system) options.system = *system;
  if (speculator) options.mtp = *speculator;
  options.ngram = ngram;
  options.prefill_fallback=!strict_prefill;
  if (prefill) {
    ZERO_ASSIGN(width,parse_number<uint32_t>(*prefill,"--prefill-batch"));
    if (!packed_prefill_width(width)) return failure("prefill batch must be a multiple of 64 from 64 through 1024");
    options.prefill_batch=width;
  }
  if (drafts) {
    ZERO_ASSIGN(count, parse_number<uint32_t>(*drafts, "--mtp-drafts"));
    if (!count || count >= INKLING_PREFILL_BATCH) return failure("--mtp-drafts must be between 1 and 7");
    options.mtp_drafts = count;
  }
  options.mtp_verify_width=options.mtp_drafts<INKLING_SMALL_VERIFY_BATCH?INKLING_SMALL_VERIFY_BATCH:INKLING_PREFILL_BATCH;
  if (verify_width) {
    ZERO_ASSIGN(width,parse_number<uint32_t>(*verify_width,"--mtp-verify-width"));
    if ((width!=INKLING_SMALL_VERIFY_BATCH && width!=INKLING_PREFILL_BATCH) || options.mtp_drafts>=width)
      return failure("--mtp-verify-width must be 4 or 8 and exceed --mtp-drafts");
    options.mtp_verify_width=width;
  }
  if (temperature) {
    ZERO_ASSIGN(parsed, parse_number<double>(*temperature, "--temp"));
    options.temperature = parsed;
  }
  if (!std::isfinite(options.temperature) || options.temperature < 0)
    return failure("--temp must be finite and non-negative");
  if (top_p) {
    ZERO_ASSIGN(parsed, parse_number<double>(*top_p, "--top-p"));
    options.top_p = parsed;
  }
  if (!(options.top_p > 0 && options.top_p <= 1)) return failure("--top-p must be in (0, 1]");
  if (seed) {
    ZERO_ASSIGN(parsed, parse_number<uint32_t>(*seed, "--seed"));
    options.seed = parsed;
  }
  if (limit) {
    ZERO_ASSIGN(parsed, parse_number<uint32_t>(*limit, "--predict"));
    options.max_tokens = parsed;
  }
  if (!options.max_tokens) return failure("--predict must be positive");
  return options;
}

namespace {
Result<std::string> read_request(const std::string& path) {
  std::ifstream file;
  if (path != "-") {
    file.open(path, std::ios::binary);
    if (!file) return failure("cannot open chat request: " + path, ErrorCode::io);
  }
  std::istream& in = path == "-" ? std::cin : static_cast<std::istream&>(file);
  return read_text(in, "chat request");
}

Status chat(const ChatOptions& options) {
  const bool terminal = is_terminal(stderr);
  LoadingBar loading(std::cerr,terminal);
  ZERO_ASSIGN(file, GgufFile::open(options.gguf));
  ZERO_ASSIGN(tokenizer, Tokenizer::create(file));
  ZERO_ASSIGN(format, model_cli_detail::InklingChat::create(file, tokenizer, options.jinja_dir));
  if (options.apply_template) {
    ZERO_ASSIGN(json, read_request(*options.request));
    ZERO_ASSIGN(result, format.apply_template(json));
    const auto array = [](const auto& values) {
      std::cout << '[';
      for (size_t i = 0; i < values.size(); ++i) {
        if (i) std::cout << ',';
        std::cout << +values[i];
      }
      std::cout << ']';
    };
    std::cout << "{\"input_ids\":";
    array(result.tokens);
    if (result.assistant_masks) {
      std::cout << ",\"assistant_masks\":";
      array(*result.assistant_masks);
    }
    if (!(std::cout << "}\n" << std::flush)) return failure("writing template output failed", ErrorCode::io);
    return {};
  }
  ZERO_ASSIGN(config, ModelConfig::create(file));
  auto context = std::min(config.window, config.context);
  std::optional<ChatRequest> request;
  if (options.request) {
    ZERO_ASSIGN(json, read_request(*options.request));
    ZERO_ASSIGN(parsed, format.request(json));
    if (parsed.assistant_masks) return failure("use --apply-chat-template to return assistant_masks");
    if (parsed.tokens.size() > config.context) return failure("chat request exceeds model context");
    context = static_cast<uint32_t>(std::min<uint64_t>(config.context,
        uint64_t(parsed.tokens.size()) + options.max_tokens));
    request.emplace(std::move(parsed));
  }
  std::optional<MtpModel> speculator;
  if (options.mtp) {
    ZERO_ASSIGN(weights, MtpModel::open(*options.mtp));
    speculator.emplace(std::move(weights));
  }
  if (!terminal) std::cerr << "loading " << options.gguf << std::endl;
  // The GPU selects every token: argmax at zero temperature, a draw otherwise.
  const auto vocab = uint32_t(tokenizer.size());
  std::optional<ModelSampling> sampling;
  if (options.temperature > 0)
    sampling = ModelSampling{options.temperature, options.top_p, options.seed};
  // Chat decodes one token per step unless asked to draft. History n-grams
  // propose three tokens for the four-row verifier.
  constexpr uint32_t ngram_drafts = INKLING_SMALL_VERIFY_BATCH - 1;
  using Speculation = ModelRunner::Speculation;
  const auto speculation = speculator ? Speculation::mtp
                           : options.ngram ? Speculation::ngram : Speculation::disabled;
  const uint32_t width = speculator ? options.mtp_verify_width
                         : speculation == Speculation::ngram ? INKLING_SMALL_VERIFY_BATCH
                                                           : INKLING_PREFILL_BATCH;
  ZERO_ASSIGN(runner, ModelRunner::create(file, context, speculation, width,
      ModelRunner::DraftRouting::top_two, vocab, !speculator, sampling,
      speculator ? &*speculator : nullptr, options.mtp_drafts,options.prefill_batch));
  runner.allow_prefill_fallback(options.prefill_fallback,[](uint32_t from,uint32_t to)->Status {
    std::cerr<<"GPU device lost during prefill at batch "<<from<<"; reloading and replaying at batch "<<to<<".\n";
    if (!std::cerr) return failure("writing prefill recovery notice failed",ErrorCode::io);
    return {};
  });
  ChatControls controls{uint32_t(format.end_id()), uint32_t(format.stop_id()),
      [&](int32_t id) { return format.is_stop(id); },
      [&](std::span<const float>) -> Result<int32_t> {
        // Read back one token ID; the logits stay on the GPU.
        const auto selected = runner.greedy_tokens(vocab);
        if (selected.empty() || selected.back() < 0)
          return failure("the GPU selected no token", ErrorCode::validation);
        return selected.back();
      }, {}, {}, {}};
  std::optional<ChatDrafting> drafting;
  if (speculation != Speculation::disabled) {
    drafting.emplace(runner, vocab, speculator ? ChatDrafting::Source::mtp : ChatDrafting::Source::ngram,
                     speculator ? options.mtp_drafts : ngram_drafts);
    controls = drafting->attach(std::move(controls));
  }
  ChatTurns turns(runner, context, std::move(controls));
  if (request) {
    if (drafting) drafting->start_reply();
    const std::vector<uint32_t> input(request->tokens.begin(), request->tokens.end());
    std::vector<int32_t> generated;
    ZERO_ASSIGN(stats, turns.run(input, options.max_tokens, [&](int32_t id) -> Status {
      generated.push_back(id);
      return {};
    }));
    if (stats.finish != ChatFinish::stop) return failure("assistant response exceeded the token or context limit");
    ZERO_ASSIGN(message, format.reply(*request, generated));
    if (!(std::cout << message << '\n' << std::flush)) return failure("writing assistant response failed", ErrorCode::io);
    return {};
  }
  const ChatBackend backend{
      [&](std::string_view user, const ChatStream& stream) -> Result<ChatReply> {
        ZERO_ASSIGN(ids, format.turn(user, options.system, turns.empty(), context));
        if (format.needs_replay()) { ZERO_CHECK(turns.reset()); }
        if (drafting) drafting->start_reply();
        const std::vector<uint32_t> message(ids.begin(), ids.end());
        ZERO_ASSIGN(stats, turns.run(message, options.max_tokens, [&](int32_t token) -> Status {
          ZERO_ASSIGN(piece, format.push(token));
          return stream(piece);
        }));
        if (!turns.pending().empty()) format.close_turn(static_cast<int32_t>(turns.pending().back()));
        ZERO_ASSIGN(rest, format.finish());
        ZERO_CHECK(stream(rest));
        ChatReply reply{stats, runner.position(), context, {}, "mtp"};
        if (drafting) {
          reply.accepted_per_round = drafting->accepted_per_round();
          reply.drafter = drafting->name();
        }
        return reply;
      },
      [&]() { return turns.reset(); }};
  std::cerr << "chat ready (context " << context << "). /reset clears the history; "
               "/exit, /quit or Ctrl+D leave." << std::endl;
  return run_chat_loop(std::cin, std::cout, std::cerr,
                       {is_terminal(stdin), terminal}, backend);
}
}

int run_model_chat_cli(int argc, char** argv) {
  const auto options = parse_chat_options(argc, argv);
  if (!options) {
    std::cerr << "chat: " << options.error().message << '\n';
    return 2;
  }
  const auto status = chat(*options);
  if (status) return 0;
  std::cerr << "chat: " << status.error().message << '\n';
  return 1;
}
}
