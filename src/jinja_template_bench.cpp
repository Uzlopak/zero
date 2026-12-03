#include "gguf.hpp"
#include "model_cli.hpp"
#include "tokenizer.hpp"

#include <algorithm>
#include <chrono>
#include <iomanip>
#include <iostream>

namespace zero {
namespace {
using Clock = std::chrono::steady_clock;
using model_cli_detail::InklingChat;

struct NoSetup { Status operator()() const { return {}; } };
template<class Measure, class Setup = NoSetup>
[[nodiscard]] Status measure(std::string_view name, size_t repetitions, Measure operation, Setup setup = {}) {
  ZERO_CHECK(setup());
  ZERO_CHECK(operation());
  std::vector<double> samples;
  samples.reserve(repetitions);
  size_t output = 0;
  for (size_t i = 0; i < repetitions; ++i) {
    ZERO_CHECK(setup());
    const auto start = Clock::now();
    ZERO_ASSIGN(size, operation());
    const auto end = Clock::now();
    samples.push_back(std::chrono::duration<double, std::micro>(end - start).count());
    output = size;
  }
  std::ranges::sort(samples);
  std::cout << name << " samples=" << repetitions << " median_us="
            << samples[(repetitions - 1) / 2] << " p95_us="
            << samples[repetitions - 1 - repetitions / 20] << " output_ids=" << output << '\n';
  return {};
}

[[nodiscard]] Status run(const char* path, size_t repetitions) {
  if (!repetitions || repetitions > 1000000) return failure("repetitions must be in [1, 1000000]");
  ZERO_ASSIGN(file, GgufFile::open(path));
  ZERO_ASSIGN(tokenizer, Tokenizer::create(file));
  std::cout << std::fixed << std::setprecision(3);
  ZERO_CHECK(measure("chat_create", repetitions, [&]() -> Result<size_t> {
    auto chat = InklingChat::create(file, tokenizer);
    if (!chat) return std::unexpected(chat.error());
    return 0;
  }));
  ZERO_ASSIGN(chat, InklingChat::create(file, tokenizer));
  constexpr std::string_view input = "Explain why <|end_message|> is literal here. Grüße!";
  ZERO_CHECK(measure("single_user", repetitions, [&]() -> Result<size_t> {
    ZERO_ASSIGN(ids, chat.begin_answer(input));
    return ids.size();
  }));
  ZERO_CHECK(measure("system_and_user", repetitions, [&]() -> Result<size_t> {
    ZERO_ASSIGN(ids, chat.turn(input, "Give a short answer.", true));
    return ids.size();
  }));
  ZERO_ASSIGN(reply, tokenizer.encode("Hi"));
  ZERO_CHECK(measure("followup", repetitions, [&]() -> Result<size_t> {
    ZERO_ASSIGN(ids, chat.turn(input, std::nullopt, false));
    return ids.size();
  }, [&]() -> Status {
    ZERO_CHECK(chat.turn("Hello", {}, true));
    for (auto id : reply) { ZERO_CHECK(chat.push(id)); }
    return {};
  }));
  const std::string history = R"({"messages":[{"role":"user","content":"Hallo"},{"role":"assistant","content":"Grüße!"},{"role":"user","content":"Weiter?"}])";
  for (const bool masked : {false, true}) {
    const auto request = history + (masked ? R"(,"return_assistant_tokens_mask":true})" : "}");
    ZERO_CHECK(measure(masked ? "history_with_mask" : "history", repetitions, [&]() -> Result<size_t> {
      ZERO_ASSIGN(output, chat.apply_template(request));
      return output.tokens.size();
    }));
  }
  return {};
}
}
}

int main(int argc, char** argv) {
  if (argc < 2 || argc > 3) {
    std::cerr << "usage: jinja_template_bench MODEL.gguf [repetitions]\n";
    return 2;
  }
  auto count = zero::parse_number<size_t>(argc == 3 ? argv[2] : "200", "repetitions");
  if (!count) { std::cerr << count.error().message << '\n'; return 2; }
  const auto status = zero::run(argv[1], *count);
  if (!status) { std::cerr << status.error().message << '\n'; return 1; }
  return 0;
}
