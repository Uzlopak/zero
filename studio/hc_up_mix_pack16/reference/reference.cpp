// What `hc_up_mix_pack16` computes: hc_up_mix_batch16 fused with the FP16 pack of its output. For token t < full and
// channel c < hidden, gate[s] is the dot product of the Q6_K row s * hidden + c with the first 256 values of low[t]
// (tiles of eight tokens: value i of token t is float (t / 8) * 8 * lows + i * 8 + t % 8). Each quarter of 32 values is eight FMAs from zero, scaled and added into the gate with one
// FMA, in the order half, octet, quarter. The mix is the mean over the four streams of (residual * norms) * w / (1 + exp(-gate)).
// Its FP32 value is rounded to FP16 (x16) and the FP32 rounding error to FP16 (x16lo), both in f16_pack_tiled order:
// element (t, c) sits at byte (t / 8) * 16 * hidden + 16 * (c & ~15) + (t % 8) * 32 + 2 * (c & 15) of each plane.
// Planes are written for t < full only; the rest of each output stays zero.
#include "studio/reference.hpp"
#include <array>
#include <cmath>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
constexpr uint32_t kValues = 256, kBlock = 212, kStreams = 4;

// One Q6_K row decoded once: its 256 values as exact integers in FP32 (value index 128h + 32q + l), and its
// 16 scales d * int8 (scale index 8h + 2q + l / 16).
struct Row {
  std::array<float, kValues> values;
  std::array<float, 16> scales;
};

// Value l of quarter q in half h: the 4-bit ql nibble (low for q < 2) with the 2-bit qh pair at bits 4..5, minus 32.
// ql holds 64 bytes per half (quarters 1 and 3 read its second 32 bytes), qh 32 bytes per half.
float q6_value(const char* block, uint32_t h, uint32_t q, uint32_t l) {
  const uint32_t ql = uint8_t(block[64 * h + 32 * (q & 1) + l]);
  const uint32_t qh = uint8_t(block[128 + 32 * h + l]);
  const uint32_t nibble = q < 2 ? ql & 15u : ql >> 4;
  const uint32_t high = ((qh >> (2 * q)) & 3u) << 4;
  return float(int(nibble | high) - 32);
}

Row decode(const char* block) {
  Row row;
  uint16_t d_bits;
  std::memcpy(&d_bits, block + 208, 2);
  const float d = float(std::bit_cast<std::float16_t>(d_bits));
  for (uint32_t h = 0; h < 2; ++h)
    for (uint32_t q = 0; q < 4; ++q)
      for (uint32_t l = 0; l < 32; ++l) row.values[128 * h + 32 * q + l] = q6_value(block, h, q, l);
  for (uint32_t i = 0; i < 16; ++i) row.scales[i] = d * float(int8_t(block[192 + i]));
  return row;
}

// The gate of a decoded row against the 256 activations of one token.
float gate(const Row& row, const float* x) {
  float acc = 0.0f;
  for (uint32_t h = 0; h < 2; ++h)
    for (uint32_t o = 0; o < 4; ++o)
      for (uint32_t q = 0; q < 4; ++q) {
        const float scale = row.scales[8 * h + 2 * q + o / 2];
        float part = 0.0f;
        for (uint32_t j = 0; j < 8; ++j) {
          const uint32_t i = 128 * h + 32 * q + 8 * o + j;
          part = std::fma(row.values[i], x[i], part);
        }
        acc = std::fma(part, scale, acc);
      }
  return acc;
}

// The FP16 plane offset of element (token, channel) in f16_pack_tiled order.
size_t plane_offset(uint32_t token, uint32_t channel, uint32_t hidden) {
  return size_t(token / 8) * 16 * hidden + size_t(channel & ~15u) * 16 + size_t(token % 8) * 32 + size_t(channel & 15u) * 2;
}

void store_half(std::vector<char>& plane, size_t offset, float value) {
  const std::float16_t h = std::float16_t(value);
  std::memcpy(plane.data() + offset, &h, 2);
}

float float_at(const std::vector<char>& bytes, size_t index) {
  float x;
  std::memcpy(&x, bytes.data() + index * 4, 4);
  return x;
}
}

Result<std::vector<char>> studio_reference_hc_up_mix_pack16(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args = spec.stages.front().args;
  if (args.size() != 10 || spec.outputs.size() != 2)
    return failure("studio: hc_up_mix_pack16 takes low, up, residual, norm, norms, x16, x16lo, full, hidden, lows and outputs x16 and x16lo");
  const auto low = inputs.find(args[0]), up = inputs.find(args[1]), residual = inputs.find(args[2]),
             norm = inputs.find(args[3]), norms = inputs.find(args[4]);
  if (low == inputs.end() || up == inputs.end() || residual == inputs.end() || norm == inputs.end() || norms == inputs.end())
    return failure("studio: hc_up_mix_pack16 needs low, up, residual, norm and norms as inputs");
  ZERO_ASSIGN(full, parse_number<uint32_t>(args[7], "full"));
  ZERO_ASSIGN(hidden, parse_number<uint32_t>(args[8], "hidden"));
  ZERO_ASSIGN(lows, parse_number<uint32_t>(args[9], "lows"));
  if (full == 0 || hidden == 0 || hidden % 64 != 0 || lows < kValues)
    return failure("studio: hc_up_mix_pack16 needs full >= 1, hidden a multiple of 64, lows >= 256");

  const size_t plane_bytes = ((size_t(full) + 7) / 8) * 16 * hidden;
  size_t x16_size = 0, x16lo_size = 0;
  for (const auto& buffer : spec.buffers) {
    if (buffer.name == args[5]) x16_size = buffer.bytes;
    if (buffer.name == args[6]) x16lo_size = buffer.bytes;
  }
  if (x16_size < plane_bytes || x16lo_size < plane_bytes)
    return failure("studio: hc_up_mix_pack16 output planes must hold full tokens in f16_pack_tiled order");
  if (low->second.size() < ((size_t(full) + 7) / 8 * 8) * lows * 4 ||
      up->second.size() < size_t(kStreams) * hidden * kBlock ||
      residual->second.size() < size_t(full) * kStreams * hidden * 4 ||
      norm->second.size() < size_t(kStreams) * hidden * 4 ||
      norms->second.size() < size_t(full) * kStreams * 4)
    return failure("studio: hc_up_mix_pack16 inputs are shorter than full, hidden and lows imply");

  // Each output buffer is laid end to end in the order of spec.outputs.
  size_t total = 0, base_hi = 0, base_lo = 0;
  for (const auto& id : spec.outputs) {
    size_t bytes = 0;
    for (const auto& buffer : spec.buffers) if (buffer.name == id) bytes = buffer.bytes;
    if (id == args[5]) base_hi = total;
    if (id == args[6]) base_lo = total;
    total += bytes;
  }
  std::vector<char> out(total, 0);
  std::vector<char> hi(x16_size, 0), lo(x16lo_size, 0);

  std::vector<Row> rows(size_t(kStreams) * hidden);
  for (uint32_t s = 0; s < kStreams; ++s)
    for (uint32_t c = 0; c < hidden; ++c)
      rows[size_t(s) * hidden + c] = decode(up->second.data() + (size_t(s) * hidden + c) * kBlock);

  std::array<float, kValues> x;
  for (uint32_t t = 0; t < full; ++t) {
    for (uint32_t i = 0; i < kValues; ++i) x[i] = float_at(low->second, size_t(t / 8) * 8 * lows + i * 8 + t % 8);
    for (uint32_t c = 0; c < hidden; ++c) {
      float sum = 0.0f;
      for (uint32_t s = 0; s < kStreams; ++s) {
        const float g = gate(rows[size_t(s) * hidden + c], x.data());
        const float r = float_at(residual->second, (size_t(t) * kStreams + s) * hidden + c);
        const float n = float_at(norms->second, size_t(t) * kStreams + s);
        const float w = float_at(norm->second, size_t(s) * hidden + c);
        const float normed = r * n * w;
        sum = sum + normed / (1.0f + std::exp(-g));
      }
      const float value = sum * 0.25f;
      const size_t at = plane_offset(t, c, hidden);
      store_half(hi, at, value);
      store_half(lo, at, value - float(std::float16_t(value)));
    }
  }
  std::memcpy(out.data() + base_hi, hi.data(), hi.size());
  std::memcpy(out.data() + base_lo, lo.data(), lo.size());
  return out;
}
}
