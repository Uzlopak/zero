#pragma once
#include <cstddef>
#include <cstdint>
#include <span>
#include <vector>

// Scores the math_sweep kernel's results against double precision, one tally a function and kind of input.
namespace zero::opcodes {
// Registers the kernel writes for a group of eight inputs; kFlagSlot holds invm's flag.
constexpr uint32_t kSweepSlots=12, kFlagSlot=9, kRawInvmSlot=8;
constexpr size_t kKinds=5;

// |got - exact| in units of the FP32 spacing at the exact value; infinity where only one of them is NaN or infinite.
[[nodiscard]] double ulp_error(float got, double exact);

struct Column {
  const char* name;
  uint32_t slot;
  double (*exact)(double x, double y);
  bool periodic=false, binary=false;
  int twin=-1;  // a slot whose bits this column's have to equal, or -1
};
[[nodiscard]] std::span<const Column> columns();
// For the variant `codes`: math functions 0 and 8 in the place of sqt and rsqt.
[[nodiscard]] std::span<const Column> code_columns();
[[nodiscard]] size_t kind_of(const Column&, float x, float y, double exact);
[[nodiscard]] const char* kind_name(const Column&, size_t kind);

struct Tally {
  // rounded: the bits of the correctly rounded value. wrong: NaN or infinity where a number is due, or the reverse.
  uint64_t count=0, rounded=0, over_one=0, wrong=0, differs=0;
  double worst=0;
  uint32_t worst_x=0, worst_y=0, worst_got=0, wrong_x=0, wrong_y=0;
  double off=0;  // the largest |got - exact| of finite pairs, which near a zero says more than ulps
  uint32_t off_x=0;
  void add(float x, float y, float got, double exact);
  void merge(const Tally&);
};

struct Score {
  explicit Score(std::span<const Column> scored=columns());
  std::span<const Column> scored;
  std::vector<std::vector<Tally>> tallies;  // [column][kind]
  uint64_t flags=0, flags_y_over_x=0;       // lanes invm(x, y) flagged, and those where it then wrote y / x
  // Inputs from..to (multiples of 8). out: kSweepSlots registers of eight lanes for each group of eight inputs.
  void add(std::span<const float> x, std::span<const float> y, std::span<const float> out, size_t from, size_t to);
  void merge(const Score&);
};
}
