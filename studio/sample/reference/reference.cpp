// What `sample` computes for each row: temperature and top-p sampling with one uniform draw.
// Row r reads logits[r][0..vocab), params[r] = {inverse_fraction, top_p, draw, inverse_exponent} with 1/T = inverse_fraction * 2^inverse_exponent,
// and writes the drawn id as an int at sampled[r*16] (the rest of the 64-byte row stays zero).
// Masses are exp(-(peak - logit) / T) in double. The nucleus is the smallest prefix of ids ordered by that distance (ties by id)
// whose mass reaches top_p times the total; top_p 1 keeps every finite logit. The draw then walks the nucleus in id order.
#include "studio/reference.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>
#include <numeric>

namespace zero {
namespace {
float float_at(const std::vector<char>& bytes, size_t word) {
  uint32_t bits;
  std::memcpy(&bits, bytes.data() + word * 4, 4);
  return std::bit_cast<float>(bits);
}

uint32_t uint_at(const std::vector<char>& bytes, size_t word) {
  uint32_t bits;
  std::memcpy(&bits, bytes.data() + word * 4, 4);
  return bits;
}

// The id drawn from one row of logits.
Result<int32_t> draw_row(const float* logits, size_t vocab, double inverse_temperature, double top_p, double draw) {
  if (!(top_p > 0 && top_p <= 1) || !(draw >= 0 && draw < 1))
    return failure("studio: sample needs top_p in (0, 1] and a draw in [0, 1)");
  float peak = logits[0];
  for (size_t i = 0; i < vocab; ++i) {
    if (!std::isfinite(logits[i])) return failure("studio: sample reference needs finite logits");
    peak = std::max(peak, logits[i]);
  }
  std::vector<double> distance(vocab), mass(vocab);
  double total = 0;
  for (size_t i = 0; i < vocab; ++i) {
    distance[i] = (double(peak) - double(logits[i])) * inverse_temperature;
    mass[i] = std::exp(-distance[i]);
    total += mass[i];
  }
  std::vector<uint32_t> order(vocab);
  std::iota(order.begin(), order.end(), 0u);
  std::vector<char> kept(vocab, 0);
  double nucleus = 0;
  if (top_p >= 1) {
    for (size_t i = 0; i < vocab; ++i) kept[i] = 1;
    nucleus = total;
  } else {
    std::sort(order.begin(), order.end(), [&](uint32_t a, uint32_t b) {
      return distance[a] != distance[b] ? distance[a] < distance[b] : a < b;
    });
    const double cutoff = top_p * total;
    double cumulative = 0;
    for (uint32_t id : order) {
      kept[id] = 1;
      cumulative += mass[id];
      if (cumulative >= cutoff) break;
    }
    for (size_t i = 0; i < vocab; ++i)
      if (kept[i]) nucleus += mass[i];
  }
  double residual = draw * nucleus;
  int32_t last = -1;
  for (size_t i = 0; i < vocab; ++i) {
    if (!kept[i] || !(mass[i] > 0)) continue;
    last = int32_t(i);
    if (residual < mass[i]) return int32_t(i);
    residual -= mass[i];
  }
  return last;  // a draw that rounds past the total ends on the last kept id
}
}

Result<std::vector<char>> studio_reference_sample(const StudioCase& spec, const StudioBytes& inputs) {
  const StudioStage* stage=nullptr;
  for (const auto& s:spec.stages) if (s.kernel=="sample") stage=&s;
  if (!stage || stage->args.size()!=7 || spec.outputs.size()!=1)
    return failure("studio: sample takes logits, state, partial, params, result, vocab, mode and outputs result");
  const auto& args=stage->args;
  const auto logits=inputs.find(args[0]), params=inputs.find(args[3]);
  if (logits==inputs.end() || params==inputs.end()) return failure("studio: sample needs logits and params as inputs");
  ZERO_ASSIGN(vocab,parse_number<uint32_t>(args[5],"vocab"));
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t rows=stage->launch.grid[1];
  if (vocab==0 || rows==0 || size<rows*16 || logits->second.size()<rows*vocab*4 || params->second.size()<rows*16 ||
      spec.elements!=rows*vocab)
    return failure("studio: sample needs elements = rows * vocab (grid y = rows), within its buffers");
  std::vector<char> out(size,0);
  for (size_t r=0;r<rows;++r) {
    const double inverse_temperature=std::ldexp(double(float_at(params->second,r*4)),int(uint_at(params->second,r*4+3)));
    const double top_p=float_at(params->second,r*4+1), draw=float_at(params->second,r*4+2);
    std::vector<float> row(vocab);
    std::memcpy(row.data(),logits->second.data()+r*vocab*4,vocab*4);
    ZERO_ASSIGN(token,draw_row(row.data(),vocab,inverse_temperature,top_p,draw));
    std::memcpy(out.data()+r*16,&token,4);
  }
  return out;
}
}
