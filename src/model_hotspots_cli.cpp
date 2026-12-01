#include "model_hotspots.hpp"

#include "gguf.hpp"
#include "loading_progress.hpp"
#include "model_cli.hpp"
#include "model_runner.hpp"
#include "model_weights.hpp"
#include "tokenizer.hpp"

#include <algorithm>
#include <array>
#include <iostream>
#include <optional>
#include <unistd.h>

namespace zero {
namespace {
constexpr uint32_t kWarmup = 4;
struct Options {
  std::string gguf;
  std::string_view prompt = "Erkläre in drei kurzen Sätzen, wie ein Mixture-of-Experts Sprachmodell funktioniert.";
  uint32_t steps = 32;
};

Result<Options> parse(int argc, char** argv) {
  Options options;
  std::optional<std::string_view> gguf, prompt, steps;
  for (int i = 1; i < argc; ++i) {
    const std::string_view flag = argv[i];
    if (flag == "--profile-hotspots") continue;
    auto* value = flag == "--gguf" ? &gguf : flag == "--prompt" ? &prompt : flag == "--steps" ? &steps : nullptr;
    if (!value || value->has_value() || i == argc - 1)
      return failure("usage: megakernel_bench --profile-hotspots --gguf FILE [--prompt TEXT] [--steps N]");
    *value = argv[++i];
  }
  if (!gguf || gguf->empty()) return failure("--profile-hotspots requires --gguf FILE");
  options.gguf = *gguf;
  if (prompt) options.prompt = *prompt;
  if (steps) {
    ZERO_ASSIGN(count, parse_number<uint32_t>(*steps, "--steps"));
    if (!count || count > 256) return failure("--steps must be between 1 and 256");
    options.steps = count;
  }
  return options;
}

Status audit(const Options& options) {
  LoadingBar loading(std::cerr,isatty(STDERR_FILENO));
  ZERO_ASSIGN(file, GgufFile::open(options.gguf));
  ZERO_ASSIGN(tokenizer, Tokenizer::create(file));
  ZERO_ASSIGN(chat, model_cli_detail::InklingChat::create(file, tokenizer));
  ZERO_ASSIGN(encoded, chat.begin_answer(options.prompt));
  ZERO_ASSIGN(config, ModelConfig::create(file));
  const std::vector<uint32_t> prompt(encoded.begin(), encoded.end());
  // M=1 consumes one position per step; the M=4 batch is rewound after each.
  const uint64_t needed = prompt.size() + 2ull * (kWarmup + options.steps) + 8;
  if (needed > std::min(config.context, config.window))
    return failure("prompt and steps exceed one sliding window of context");
  const auto vocab = uint32_t(tokenizer.size());
  // The production greedy path: one-token decode and the four-row verifier.
  ZERO_ASSIGN(runner, ModelRunner::create(file, uint32_t(needed), ModelRunner::Speculation::ngram, 4,
                      ModelRunner::DraftRouting::top_two, vocab));
  const auto selected = [&]() -> Result<uint32_t> {
    const auto ids = runner.greedy_tokens(vocab);
    if (ids.empty() || ids.back() < 0) return failure("the GPU selected no token", ErrorCode::validation);
    return uint32_t(ids.back());
  };
  ZERO_ASSIGN(logits, runner.prefill(prompt));
  ZERO_ASSIGN(token, selected());
  std::vector<uint32_t> history = prompt;
  std::cout << "context=" << needed << " prompt_tokens=" << prompt.size() << " warmup_steps=" << kWarmup << "\n\n";
  ZERO_ASSIGN(single, hotspots::measure(runner, config, 1, options.steps, kWarmup, [&]() -> Status {
    ZERO_ASSIGN(row, runner.forward(token));
    history.push_back(token);
    ZERO_ASSIGN(next, selected());
    token = next;
    return {};
  }));
  std::cout << hotspots::render(single) << std::endl;
  // Verify the pending token with recent tokens as proposals, then rewind.
  const std::array<uint32_t, 4> batch{token, history.end()[-3], history.end()[-2], history.end()[-1]};
  ZERO_ASSIGN(verified, hotspots::measure(runner, config, 4, options.steps, kWarmup, [&]() -> Status {
    const auto position = runner.position();
    ZERO_ASSIGN(rows, runner.verify(batch));
    return runner.rewind(position);
  }));
  std::cout << hotspots::render(verified);
  if (!std::cout.flush()) return failure("writing the hotspot report failed", ErrorCode::io);
  return {};
}
}

int run_model_hotspots_cli(int argc, char** argv) {
  const auto options = parse(argc, argv);
  if (!options) {
    std::cerr << "hotspots: " << options.error().message << '\n';
    return 2;
  }
  const auto status = audit(*options);
  if (status) return 0;
  std::cerr << "hotspots: " << status.error().message << '\n';
  return 1;
}
}
