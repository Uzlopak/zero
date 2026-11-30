#include "mtp_bench.hpp"

#include "gguf.hpp"
#include "model_cli.hpp"
#include "model_runner.hpp"
#include "model_speculative.hpp"
#include "mtp_model.hpp"
#include "specialization_ids.hpp"
#include "tokenizer.hpp"

#include <algorithm>
#include <chrono>
#include <iomanip>
#include <iostream>
#include <optional>

namespace zero {
namespace {
constexpr uint32_t kWarmupRounds = 4, kDrafts = INKLING_PREFILL_BATCH - 1;
using Clock = std::chrono::steady_clock;

struct Options {
  std::string gguf, mtp;
  std::string_view prompt = "Explain in three short sentences how a mixture-of-experts language model works.";
  uint32_t rounds = 16;
};

Result<Options> parse(int argc, char** argv) {
  std::optional<std::string_view> gguf, mtp, prompt, rounds;
  for (int i = 1; i < argc; ++i) {
    const std::string_view flag = argv[i];
    if (flag == "--bench-mtp") continue;
    auto* value = flag == "--gguf" ? &gguf : flag == "--mtp" ? &mtp :
                  flag == "--prompt" ? &prompt : flag == "--rounds" ? &rounds : nullptr;
    if (!value || value->has_value() || i == argc - 1)
      return failure("usage: megakernel_bench --bench-mtp --gguf FILE --mtp FILE [--prompt TEXT] [--rounds N]");
    *value = argv[++i];
  }
  if (!gguf || gguf->empty() || !mtp || mtp->empty()) return failure("--bench-mtp requires --gguf and --mtp");
  Options options;
  options.gguf = *gguf;
  options.mtp = *mtp;
  if (prompt) options.prompt = *prompt;
  if (rounds) {
    ZERO_ASSIGN(count, parse_number<uint32_t>(*rounds, "--rounds"));
    if (!count || count > 256) return failure("--rounds must be between 1 and 256");
    options.rounds = count;
  }
  return options;
}

double median(std::vector<double> values) {
  std::ranges::sort(values);
  const size_t middle = values.size() / 2;
  return values.size() % 2 ? values[middle] : 0.5 * (values[middle - 1] + values[middle]);
}

Status bench(const Options& options) {
  ZERO_ASSIGN(file, GgufFile::open(options.gguf));
  ZERO_ASSIGN(tokenizer, Tokenizer::create(file));
  ZERO_ASSIGN(chat, model_cli_detail::InklingChat::create(file, tokenizer));
  ZERO_ASSIGN(encoded, chat.begin_answer(options.prompt));
  ZERO_ASSIGN(speculator, MtpModel::open(options.mtp));
  const std::vector<uint32_t> prompt(encoded.begin(), encoded.end());
  const uint64_t positions = prompt.size() + uint64_t(options.rounds + kWarmupRounds + 1) * INKLING_PREFILL_BATCH;
  if (positions > UINT32_MAX) return failure("prompt exceeds the position range");
  const auto vocab = tokenizer.size();
  ZERO_ASSIGN(runner, ModelRunner::create(file, uint32_t(positions), ModelRunner::Speculation::mtp,
      INKLING_PREFILL_BATCH, ModelRunner::DraftRouting::top_two, uint32_t(vocab), false, {}, &speculator));
  ZERO_CHECK(runner.prefill(prompt));
  const auto first = runner.greedy_tokens(vocab);
  if (first.empty() || first.back() < 0) return failure("the GPU selected no token", ErrorCode::validation);
  uint32_t token = uint32_t(first.back());
  std::vector<double> draft_ms, verify_ms;
  size_t accepted = 0;
  for (uint32_t round = 0; round < options.rounds + kWarmupRounds; ++round) {
    // Warmup rounds stay outside the timings and the profile.
    if (round == kWarmupRounds) runner.enable_profile();
    const auto start = Clock::now();
    ZERO_ASSIGN(drafted, runner.mtp_draft(token));
    const std::vector<uint32_t> proposals(drafted.begin(), drafted.end());
    const auto middle = Clock::now();
    ZERO_ASSIGN(selected, verify_selected(runner, token, proposals, vocab));
    const auto end = Clock::now();
    ZERO_CHECK(runner.rewind(runner.position() - kDrafts - 1 + uint32_t(selected.size())));
    token = uint32_t(selected.back());
    if (round < kWarmupRounds) continue;
    draft_ms.push_back(std::chrono::duration<double, std::milli>(middle - start).count());
    verify_ms.push_back(std::chrono::duration<double, std::milli>(end - middle).count());
    accepted += selected.size() - 1;
  }
  const auto profile = runner.profile();
  const double mean = double(accepted) / options.rounds;
  const double round_ms = median(draft_ms) + median(verify_ms);
  std::cout << std::fixed << std::setprecision(3) << "mtp_bench prompt_tokens=" << prompt.size()
            << " rounds=" << options.rounds << " mean_accepted_draft_tokens=" << mean
            << " draft_ms_median=" << median(draft_ms) << " verify_ms_median=" << median(verify_ms)
            << " projected_tok_per_sec=" << 1000.0 * (mean + 1) / round_ms << '\n';
  double drafter = 0;
  for (const auto& kernel : model_cli_detail::kernel_totals(profile))
    if (kernel.name.starts_with("mtp") || kernel.name.starts_with("embedding_norm")) {
      std::cout << "mtp_bench kernel=\"" << kernel.name << "\" ms_per_round=" << kernel.gpu_ms / options.rounds
                << " dispatches_per_round=" << kernel.dispatches / options.rounds << '\n';
      drafter += kernel.gpu_ms;
    }
  std::cout << "mtp_bench drafter_gpu_ms_per_round=" << drafter / options.rounds
            << " total_gpu_ms_per_round=" << profile.total_ms / options.rounds << '\n';
  if (!std::cout) return failure("writing the speculator benchmark failed", ErrorCode::io);
  return {};
}
}

int run_mtp_bench_cli(int argc, char** argv) {
  const auto options = parse(argc, argv);
  if (!options) {
    std::cerr << "mtp bench: " << options.error().message << '\n';
    return 2;
  }
  const auto status = bench(*options);
  if (status) return 0;
  std::cerr << "mtp bench: " << status.error().message << '\n';
  return 1;
}
}
