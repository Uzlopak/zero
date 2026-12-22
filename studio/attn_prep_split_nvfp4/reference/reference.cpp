// What `attn_prep_split_nvfp4` computes: attn_prep_nvfp4 writing into a private span of the NVFP4 KV cache. Query rows
// q = RMS-normed, weighted and rotated (float). Key rows get the same norm and rotation; value rows are not normed or
// rotated. Keys and values are rounded to BF16 and stored per token and KV head as 144 bytes: 128 bytes of E2M1 codes
// (byte b holds value 2b in its low nibble, 2b + 1 in its high one; bit 3 of a code is the sign), then one E4M3 scale
// per group of 16. The span starts at boundary: row (position + token, KV head) sits at byte
// (((position + token) - boundary) * kv + head) * 144, and the cache holds capacity rows. The whole append is rejected
// (nothing written, not even q) when position < boundary, tokens > capacity or position - boundary > capacity - tokens.
// Tokens at or past step[1] and the rest of each output stay zero. Summation and fused operations follow the kernel's
// .asm: the 16-lane sum is a tree over lanes (a0+a1)+(a2+a3)..., the 8 subgroup partials add in order,
// scale = 1 / sqrt(fma(total, 1 / width, eps)), squares are fma(x, x, y * y), rotation is fma(result, cos, partner * sin).
#include "studio/reference.hpp"
#include <algorithm>
#include <cmath>
#include <cstring>
#include <vector>

namespace zero {
namespace {
float float_at(const std::vector<char>& bytes, size_t index) {
  float x;
  std::memcpy(&x, bytes.data() + index * 4, 4);
  return x;
}
uint32_t word_at(const std::vector<char>& bytes, size_t index) {
  uint32_t x;
  std::memcpy(&x, bytes.data() + index * 4, 4);
  return x;
}
// x rounded to the nearest BF16, ties to even.
float round_bf16(float x) {
  if (std::isnan(x)) return x;
  uint32_t bits;
  std::memcpy(&bits, &x, 4);
  bits = (bits + 0x7fffu + ((bits >> 16) & 1u)) & 0xffff0000u;
  std::memcpy(&x, &bits, 4);
  return x;
}
// E4M3 value of a byte 0..126: subnormal below 2^-6, else (1 + m / 8) * 2^(e - 7).
double e4m3_value(uint32_t byte) {
  const uint32_t exponent = (byte >> 3) & 15u, mantissa = byte & 7u;
  if (exponent == 0) return std::ldexp(double(mantissa), -9);
  return std::ldexp(1.0 + mantissa / 8.0, int(exponent) - 7);
}
// The E4M3 byte nearest f (in [2^-9, 448]), ties to the even byte.
uint32_t e4m3_nearest(float f) {
  uint32_t best = 0;
  double best_error = INFINITY;
  for (uint32_t byte = 0; byte <= 126; ++byte) {
    const double error = std::fabs(e4m3_value(byte) - double(f));
    if (error < best_error || (error == best_error && (byte & 1u) == 0)) {
      best = byte;
      best_error = error;
    }
  }
  return best;
}
// The E2M1 code of x for a group whose scale is s: magnitudes 0, .5, 1, 1.5, 2, 3, 4, 6 times s, nearest, ties to the
// even code. The midpoints are exact in FP32.
uint32_t e2m1_code(float x, float s) {
  static constexpr float magnitude[8] = {0.0f, 0.5f, 1.0f, 1.5f, 2.0f, 3.0f, 4.0f, 6.0f};
  const float a = std::fabs(x);
  uint32_t code = 0;
  for (uint32_t k = 0; k < 7; ++k) {
    const float midpoint = 0.5f * (magnitude[k] + magnitude[k + 1]) * s;
    if (a > midpoint || (a == midpoint && ((k + 1) & 1u) == 0)) ++code;
  }
  return code | (std::signbit(x) ? 8u : 0u);
}
// sum16: the 16 lanes' values in the order of the kernel's lane tree.
float sum16(const float* a) {
  const float low = ((a[0] + a[1]) + (a[2] + a[3])) + ((a[4] + a[5]) + (a[6] + a[7]));
  return low + (((a[8] + a[9]) + (a[10] + a[11])) + ((a[12] + a[13]) + (a[14] + a[15])));
}
// One 144-byte row from 256 BF16-rounded values: codes, then one scale per group of 16.
void store_row(const float* x, uint8_t* row) {
  uint32_t codes[256];
  for (uint32_t g = 0; g < 16; ++g) {
    float amax = 0.0f;
    for (uint32_t j = 0; j < 16; ++j) amax = std::max(amax, std::fabs(x[16 * g + j]));
    const float scaled = std::min(std::max(amax * (1.0f / 6.0f), 0x1p-9f), 448.0f);
    const uint32_t scale = e4m3_nearest(scaled);
    const float s = float(e4m3_value(scale));
    for (uint32_t j = 0; j < 16; ++j) codes[16 * g + j] = e2m1_code(x[16 * g + j], s);
    row[128 + g] = uint8_t(scale);
  }
  for (uint32_t b = 0; b < 128; ++b) row[b] = uint8_t(codes[2 * b] | (codes[2 * b + 1] << 4));
}
}  // namespace

Result<std::vector<char>> studio_reference_attn_prep_split_nvfp4(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args = spec.stages.front().args;
  if (args.size() != 15 || spec.outputs.size() != 3)
    return failure("studio: attn_prep_split_nvfp4 takes qg, q_w, k_w, q, k, v, keys, values, step, heads, kv, width, "
                   "rope, boundary, capacity and outputs q, keys, values");
  const auto input = [&](size_t index) -> const std::vector<char>* {
    const auto it = inputs.find(args[index]);
    return it == inputs.end() ? nullptr : &it->second;
  };
  const auto size_of = [&](const std::string& name) {
    size_t size = 0;
    for (const auto& buffer : spec.buffers)
      if (buffer.name == name) size = buffer.bytes;
    return size;
  };
  const auto *qg = input(0), *q_w = input(1), *k_w = input(2), *k = input(4), *v = input(5), *step = input(8);
  if (!qg || !q_w || !k_w || !k || !v || !step || step->size() < 16)
    return failure("studio: attn_prep_split_nvfp4 needs qg, q_w, k_w, k, v and step as inputs");
  ZERO_ASSIGN(heads, parse_number<uint32_t>(args[9], "heads"));
  ZERO_ASSIGN(kv, parse_number<uint32_t>(args[10], "kv"));
  ZERO_ASSIGN(width, parse_number<uint32_t>(args[11], "width"));
  ZERO_ASSIGN(rope, parse_number<uint32_t>(args[12], "rope"));
  ZERO_ASSIGN(boundary, parse_number<uint32_t>(args[13], "boundary"));
  ZERO_ASSIGN(capacity, parse_number<uint32_t>(args[14], "capacity"));
  if (width != 256 || heads == 0 || kv == 0 || rope == 0 || rope % 2 != 0 || rope > width)
    return failure("studio: attn_prep_split_nvfp4 needs width 256, heads and kv above 0, an even rope within width");
  const uint32_t position = word_at(*step, 0), tokens = word_at(*step, 1);
  const float epsilon = float_at(*step, 2), base = float_at(*step, 3);
  if (spec.elements != tokens) return failure("studio: attn_prep_split_nvfp4 needs elements = step[1] (the tokens)");

  const size_t q_size = size_of(spec.outputs[0]), keys_size = size_of(spec.outputs[1]),
               values_size = size_of(spec.outputs[2]);
  const size_t rows_end = size_t(capacity) * kv;  // rows of the private span: capacity per KV head
  if (q_size < size_t(tokens) * heads * width * 4 || keys_size < rows_end * 144 || values_size < rows_end * 144 ||
      qg->size() < size_t(tokens) * heads * 2 * width * 4 || k->size() < size_t(tokens) * kv * width * 4 ||
      v->size() < size_t(tokens) * kv * width * 4 || q_w->size() < width * 4 || k_w->size() < width * 4)
    return failure("studio: attn_prep_split_nvfp4 needs its inputs and outputs to cover the tokens and rows it writes");

  std::vector<char> out(q_size + keys_size + values_size, 0);
  // The kernel's guard: the append is rejected as a whole, so the outputs stay zero.
  if (position < boundary || tokens > capacity || position - boundary > capacity - tokens) return out;
  char* q_out = out.data();
  char* keys_out = out.data() + q_size;
  char* values_out = keys_out + keys_size;
  const uint32_t half = rope / 2;
  const float inverse_width = 1.0f / float(width), inverse_rope = 1.0f / float(rope);
  const float log2_base = std::log2(base);

  for (uint32_t token = 0; token < tokens; ++token) {
    const uint32_t at = position + token;
    for (uint32_t head = 0; head < heads + kv; ++head) {
      const bool query = head < heads;
      const uint32_t slot = query ? head : head - heads;
      const std::vector<char>& raw = query ? *qg : *k;
      const std::vector<char>& weight = query ? *q_w : *k_w;
      const size_t source = query ? (size_t(token) * heads + slot) * 2 * width : (size_t(token) * kv + slot) * width;

      // Work-item lane owns raw[lane] and raw[lane + 128]; subgroup s holds lanes 16s .. 16s + 15.
      float square[128];
      for (uint32_t lane = 0; lane < 128; ++lane) {
        const float own0 = float_at(raw, source + lane), own1 = float_at(raw, source + lane + 128);
        square[lane] = std::fma(own0, own0, own1 * own1);
      }
      float total = 0.0f;
      for (uint32_t s = 0; s < 8; ++s) total += sum16(square + 16 * s);
      const float scale = 1.0f / std::sqrt(std::fma(total, inverse_width, epsilon));

      float result[256];
      for (uint32_t i = 0; i < width; ++i) {
        result[i] = (float_at(raw, source + i) * scale) * float_at(weight, i);
        if (i >= rope) continue;
        const uint32_t pair = i < half ? i : i - half, other = i < half ? i + half : i - half;
        const float angle = std::exp2(((-2.0f * float(pair)) * inverse_rope) * log2_base) * float(at);
        const float partner = (float_at(raw, source + other) * scale) * float_at(weight, other);
        const float signed_partner = i < half ? -partner : partner;
        result[i] = std::fma(result[i], std::cos(angle), signed_partner * std::sin(angle));
      }

      if (query) {
        for (uint32_t i = 0; i < width; ++i) {
          const size_t at_q = (size_t(token) * heads + slot) * width + i;
          std::memcpy(q_out + at_q * 4, &result[i], 4);
        }
        continue;
      }
      float key_row[256], value_row[256];
      for (uint32_t i = 0; i < width; ++i) {
        key_row[i] = round_bf16(result[i]);
        value_row[i] = round_bf16(float_at(*v, source + i));
      }
      const size_t row = (size_t(at - boundary) * kv + slot) * 144;
      uint8_t packed[144];
      store_row(key_row, packed);
      std::memcpy(keys_out + row, packed, 144);
      store_row(value_row, packed);
      std::memcpy(values_out + row, packed, 144);
    }
  }
  return out;
}
}  // namespace zero
