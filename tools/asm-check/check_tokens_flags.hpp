#pragma once
#include "asm_program.hpp"
#include "check_tokens_counters.hpp"
#include <array>
#include <map>
#include <optional>
#include <tuple>

namespace zero {
// A scalar `(W&f)` or `(W&~f)`: the flag (2 * register + half) and whether it is negated.
[[nodiscard]] std::optional<std::pair<uint32_t,bool>> asm_scalar_guard(const AsmInstruction& in);

// What a route knows about the flags that `(W&f)` jumps, sends and compares test. Until the value is written again, such
// as a count from the header, a compare of it gives the same answer wherever it is made, and `x > 3` says `x > 1`. A
// constant written to it answers them, and after `add x x k` what was not above b is not above b + k, or, for a negative
// k, what was above b is above b + k. A counter whose bits are tested is followed by its value (AsmCounters).
// A context is a number; 0 is a route that knows nothing.
class AsmFlags {
 public:
  [[nodiscard]] static Result<AsmFlags> build(const AsmProgram& program);
  // The context behind instruction `at`: a flag it writes is forgotten, or stands for the compare it makes.
  [[nodiscard]] uint32_t written(uint32_t context, size_t at);
  // `context` as instruction `at` is walked with it. An instruction reached in more than kContexts ways drops what the
  // compares answered: the combinations grow with every value compared, and fewer answers only add routes.
  [[nodiscard]] uint32_t arriving(uint32_t context, size_t at);
  // Flag `flag` (2 * register + half) where the route knows it.
  [[nodiscard]] std::optional<bool> value(uint32_t context, uint32_t flag) const;
  // The context on the route where the flag has `value`.
  [[nodiscard]] uint32_t fixed(uint32_t context, uint32_t flag, bool value);

 private:
  static constexpr size_t kContexts=512;
  struct Condition {   // `x == bound`, or `x > bound`; x is the `bytes` at `at` of the register file, read as `sign`
    uint32_t at=0, bytes=0;
    bool sign=false, equal=false;
    int64_t bound=0;
    bool operator==(const Condition&) const=default;
  };
  struct Context {
    uint8_t known=0, values=0;               // flags that stand for no compare
    std::array<uint8_t,8> stands{};          // 0, or (condition + 1) * 2, plus 1 where the flag is its negation
    uint32_t asked=0, answers=0;             // the conditions the route knows
    AsmCounters::Values counts{};            // the counters' values
    auto operator<=>(const Context&) const=default;
  };
  [[nodiscard]] uint32_t number(const Context& context);
  [[nodiscard]] static std::optional<bool> answer(const Context& context, uint32_t flag);
  static void forget(Context& context, uint32_t conditions);
  AsmCounters counters_;
  std::vector<Condition> conditions_;
  std::vector<uint32_t> writes_;             // the flags each instruction writes, as bits
  std::vector<uint8_t> makes_;               // and what its flag then stands for, as in Context::stands
  std::vector<uint32_t> changes_;            // the conditions whose value it writes, as bits
  std::vector<std::pair<uint32_t,uint32_t>> sets_;   // the conditions a written constant answers, and the answers
  // For an added constant: a condition answered `above`, and those the sum then answers the same.
  struct Step { uint32_t from=0; bool above=false; uint32_t mask=0; };
  std::vector<std::vector<Step>> steps_;
  std::vector<uint32_t> live_;               // the conditions a compare can still ask about before their value is written
  std::vector<std::vector<uint32_t>> arrived_;   // the contexts each instruction is walked with
  std::vector<Context> contexts_;
  std::map<Context,uint32_t> numbers_;
};
}
