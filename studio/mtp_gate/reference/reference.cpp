// What `mtp_gate` computes: granit's draft-length rule over an MTP chain (src/speculation/draft_rule.hpp), in two
// dispatches. Stage 0 (mode 0), per group g of 1024 rows: 128 lanes each sum, in row order, exp2((v - peak) * log2 e)
// over rows first + lane + 128k, where v = exact[row] (screen[row] where exact[row] is -inf) and peak = exact[best]
// (0 when best < 0); the group's total goes to partials[g]. Stage 1 (mode 1): the lanes sum partials[lane + 128k]
// in order; the total is the probability denominator. Draft `draft` (unless the chain has stopped) gets probability
// 1 / total in state[4 + draft]; its chance is the product of the rates of probabilities 0..draft, and kept = draft + 1
// when best >= 0 and the chance reaches the threshold, else stopped = 1. The first 64 launch slots of `arguments`
// take their grids, or zeros once stopped. Sums of 128 lanes reduce as in the kernel: eight at a time (lane i with
// lane i + 4, then pairs), then the 16 subgroup totals in order.
#include "studio/reference.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstdint>
#include <cstring>

namespace zero {
namespace {
constexpr size_t kTile = 1024, kLanes = 128, kSlots = 64, kSubgroup = 8, kSubgroups = 16;

uint32_t word_at(const std::vector<char>& bytes, size_t index) {
  uint32_t value;
  std::memcpy(&value, bytes.data() + index * 4, 4);
  return value;
}

void set_word(std::vector<char>& bytes, size_t index, uint32_t value) { std::memcpy(bytes.data() + index * 4, &value, 4); }

float float_at(const std::vector<char>& bytes, size_t index) { return std::bit_cast<float>(word_at(bytes, index)); }

// granit's bins; the rate of a bin is state word 8 + bin, and NaN has none.
float acceptance(float p, const std::vector<char>& state) {
  if (std::isnan(p)) return 0.f;
  const size_t bin = p < 0.30f ? 0 : p < 0.50f ? 1 : p < 0.70f ? 2 : p < 0.80f ? 3 : p < 0.90f ? 4 : p < 0.95f ? 5 : p < 0.99f ? 6 : 7;
  return float_at(state, 8 + bin);
}

// The lanes' sums, reduced in the kernel's order.
float reduce(const float* lanes) {
  float total = 0.f;
  for (size_t s = 0; s < kSubgroups; ++s) {
    const float* l = lanes + kSubgroup * s;
    const float a0 = l[0] + l[4], a1 = l[1] + l[5], a2 = l[2] + l[6], a3 = l[3] + l[7];
    total += (a0 + a2) + (a1 + a3);
  }
  return total;
}

// The total of group g's rows: the lanes' exp2 terms, in row order per lane.
float group_total(const std::vector<char>& exact, const std::vector<char>& screen, float peak, size_t g, size_t n) {
  const size_t first = g * kTile, end = std::min(first + kTile, n);
  float lanes[kLanes];
  for (size_t lane = 0; lane < kLanes; ++lane) {
    float sum = 0.f;
    for (size_t row = first + lane; row < end; row += kLanes) {
      float v = float_at(exact, row);
      if (std::isinf(v) && v < 0.f) v = float_at(screen, row);
      sum += std::exp2((v - peak) * 1.442695f);
    }
    lanes[lane] = sum;
  }
  return reduce(lanes);
}
}

Result<std::vector<char>> studio_reference_mtp_gate(const StudioCase& spec, const StudioBytes& inputs) {
  if (spec.stages.size() != 2 || spec.outputs.size() != 3)
    return failure("studio: mtp_gate takes a mode 0 and a mode 1 stage and outputs partials, state, arguments");
  const auto& a = spec.stages[0].args;
  const auto& b = spec.stages[1].args;
  if (a.size() != 10 || b.size() != 10 || a[9] != "0" || b[9] != "1" || a[7] != b[7] || a[8] != b[8] || a[6] != b[6])
    return failure("studio: mtp_gate stages must share grids, draft and n, with modes 0 and 1");
  ZERO_ASSIGN(draft, parse_number<uint32_t>(a[7], "draft"));
  ZERO_ASSIGN(n, parse_number<uint32_t>(a[8], "n"));
  if (spec.elements != n || n == 0) return failure("studio: mtp_gate needs elements = n > 0");
  if (draft > 3) return failure("studio: mtp_gate has probability slots for drafts 0 to 3");

  const auto input = [&](const std::string& name) -> const std::vector<char>* {
    const auto it = inputs.find(name);
    return it == inputs.end() ? nullptr : &it->second;
  };
  const auto *screen = input(a[0]), *exact = input(a[1]), *best = input(a[2]), *state_in = input(a[4]), *grids = input(a[6]);
  if (!screen || !exact || !best || !state_in || !grids) return failure("studio: mtp_gate needs screen, exact, best, state and grids as inputs");
  size_t bytes[3] = {0, 0, 0};
  for (const auto& buffer : spec.buffers) {
    if (buffer.name == a[3]) bytes[0] = buffer.bytes;
    if (buffer.name == a[4]) bytes[1] = buffer.bytes;
    if (buffer.name == a[5]) bytes[2] = buffer.bytes;
  }
  const size_t tiles = (n + kTile - 1) / kTile;
  if (bytes[0] < tiles * 4 || bytes[1] < 64 || bytes[2] < kSlots * 16 || screen->size() < n * 4 || exact->size() < n * 4 ||
      best->size() < 4 || state_in->size() < 64 || grids->size() < kSlots * 16)
    return failure("studio: mtp_gate buffers are too small for n");

  const int32_t pick = std::bit_cast<int32_t>(word_at(*best, 0));
  if (pick >= int32_t(n)) return failure("studio: mtp_gate best is past the rows");
  const float peak = pick < 0 ? 0.f : float_at(*exact, size_t(pick));

  std::vector<char> partials(bytes[0], 0), state = *state_in, arguments(bytes[2], 0);
  state.resize(bytes[1], 0);
  std::vector<float> totals(tiles);
  for (size_t g = 0; g < tiles; ++g) {
    totals[g] = group_total(*exact, *screen, peak, g, n);
    set_word(partials, g, std::bit_cast<uint32_t>(totals[g]));
  }

  float lanes[kLanes];
  for (size_t lane = 0; lane < kLanes; ++lane) {
    float sum = 0.f;
    for (size_t t = lane; t < tiles; t += kLanes) sum += totals[t];
    lanes[lane] = sum;
  }
  const float total = reduce(lanes);

  if (draft == 0) {
    set_word(state, 0, 0);
    set_word(state, 1, 0);
  }
  if (word_at(state, 1) == 0) {
    set_word(state, 4 + draft, std::bit_cast<uint32_t>(1.f / total));
    float chance = 1.f;
    for (uint32_t i = 0; i <= draft; ++i) chance = chance * acceptance(float_at(state, 4 + i), state);
    if (pick >= 0 && chance >= float_at(state, 2)) set_word(state, 0, draft + 1);
    else set_word(state, 1, 1);
  }
  const uint32_t stopped = word_at(state, 1);
  for (size_t slot = 0; slot < kSlots; ++slot)
    for (size_t c = 0; c < 3; ++c) set_word(arguments, 4 * slot + c, stopped ? 0u : word_at(*grids, 4 * slot + c));

  const std::map<std::string, const std::vector<char>*> produced = {{a[3], &partials}, {a[4], &state}, {a[5], &arguments}};
  std::vector<char> out;
  for (const auto& id : spec.outputs) {
    const auto it = produced.find(id);
    if (it == produced.end()) return failure("studio: mtp_gate outputs partials, state and arguments");
    out.insert(out.end(), it->second->begin(), it->second->end());
  }
  return out;
}
}
