// What `qsa_select` computes: for each token t (grid x), with position = step[4t] and visible = (position + 1) / 4
// blocks of four positions, the dwords of cells[t] (`width` of them, stride-free): the count, then the positions.
// - visible <= blocks: the count position + 1, then every position 0..position in order.
// - otherwise: the `blocks` blocks with the largest scores (a score is ranked by its bits with the sign cleared,
//   a NaN counting as 0; on equal scores the lower block wins), their four positions in ascending block order,
//   then the positions of the unfinished tail (visible * 4 .. position). The count is blocks * 4 + the tail length.
// Dwords past the written part stay zero.
#include "studio/reference.hpp"
#include <algorithm>
#include <cstring>
#include <numeric>

namespace zero {
namespace {
uint32_t rank_key(uint32_t bits) {
  const uint32_t magnitude = bits & 0x7fffffffu;
  return magnitude > 0x7f800000u ? 0u : magnitude;
}
uint32_t load_u32(const std::vector<char>& bytes, size_t offset) {
  uint32_t value;
  std::memcpy(&value, bytes.data() + offset, 4);
  return value;
}
}

Result<std::vector<char>> studio_reference_qsa_select(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args = spec.stages.front().args;
  if (args.size() != 6 || spec.outputs.size() != 1) return failure("studio: qsa_select takes scores, cells, steps, blocks, stride, width and outputs cells");
  const auto scores = inputs.find(args[0]), steps = inputs.find(args[2]);
  if (scores == inputs.end() || steps == inputs.end()) return failure("studio: qsa_select needs scores and steps as inputs");
  ZERO_ASSIGN(blocks, parse_number<uint32_t>(args[3], "blocks"));
  ZERO_ASSIGN(stride, parse_number<uint32_t>(args[4], "stride"));
  ZERO_ASSIGN(width, parse_number<uint32_t>(args[5], "width"));
  if (width != (blocks + 1) * 4) return failure("studio: qsa_select width must be the row of blocks + 1 blocks");
  const uint32_t tokens = spec.stages.front().launch.grid[0];
  if (spec.elements != tokens) return failure("studio: qsa_select elements must equal the grid's token count");
  size_t size = 0;
  for (const auto& buffer : spec.buffers) if (buffer.name == spec.outputs[0]) size = buffer.bytes;
  if (steps->second.size() < size_t(tokens) * 16 || scores->second.size() < size_t(tokens) * stride * 4 ||
      size < size_t(tokens) * width * 4)
    return failure("studio: qsa_select needs 16 bytes of step per token and stride scores per token");
  std::vector<char> out(size, 0);
  for (uint32_t t = 0; t < tokens; ++t) {
    const uint32_t position = load_u32(steps->second, size_t(t) * 16);
    const uint64_t visible = (uint64_t(position) + 1) / 4;
    if (visible > stride) return failure("studio: qsa_select positions must fit in the score row");
    char* row = out.data() + size_t(t) * width * 4;
    auto put = [&](size_t index, uint32_t value) { std::memcpy(row + index * 4, &value, 4); };
    if (visible <= blocks) {
      put(0, position + 1);
      for (uint32_t c = 0; c <= position; ++c) put(1 + c, c);
      continue;
    }
    std::vector<uint32_t> keys(visible);
    for (uint64_t b = 0; b < visible; ++b) keys[b] = rank_key(load_u32(scores->second, (size_t(t) * stride + b) * 4));
    std::vector<uint32_t> order(visible);
    std::iota(order.begin(), order.end(), 0u);
    const auto better = [&](uint32_t a, uint32_t b) { return keys[a] != keys[b] ? keys[a] > keys[b] : a < b; };
    std::nth_element(order.begin(), order.begin() + blocks, order.end(), better);
    std::sort(order.begin(), order.begin() + blocks);
    for (uint32_t i = 0; i < blocks; ++i)
      for (uint32_t m = 0; m < 4; ++m) put(1 + i * 4 + m, order[i] * 4 + m);
    const uint32_t tail = uint32_t(visible * 4);
    for (uint32_t p = tail; p <= position; ++p) put(1 + blocks * 4 + (p - tail), p);
    put(0, blocks * 4 + position + 1 - tail);
  }
  return out;
}
}
