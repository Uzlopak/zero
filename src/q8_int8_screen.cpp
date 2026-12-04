#include "q8_int8_screen.hpp"
#include "int8_activation_planes.hpp"
#include "q8_codec.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <limits>
#include <stdfloat>
namespace zero {
Result<std::array<Q8Int8Numerics,4>> screen_q8_int8(const Q8HeadWeights& w,const ModelHeadCapture& c) {
  if (!w.k || w.k%32 || !w.n || !w.visible || w.visible>w.n || !w.identity || c.weight_identity!=w.identity ||
      c.input.size()!=w.k || c.logits.size()!=w.n || !std::isfinite(w.softcap) ||
      !std::ranges::all_of(c.logits,[](float x){return std::isfinite(x);}))
    return failure("Q8 integer screen capture does not match the output head",ErrorCode::validation);
  ZERO_ASSIGN(row_bytes,q8_row_bytes(w.k));
  if (w.raw.size()!=uint64_t(w.n)*row_bytes) return failure("Q8 integer screen weight extent mismatch");
  ZERO_ASSIGN(split,split_int8_activations(c.input,4));
  std::array<Q8Int8Numerics,4> out{};
  for (uint32_t j=0;j<w.k;++j) {
    double reconstructed=0;
    for (uint32_t p=0;p<4;++p) {
      reconstructed+=std::ldexp(double(split.values[((j/32)*4+p)*32+j%32]),split.exponent[j/32]-7*int(p));
      out[p].activation_error=std::max(out[p].activation_error,std::abs(reconstructed-c.input[j]));
    }
  }
  const auto capped=[&](double value){return w.softcap>0?w.softcap*std::tanh(value/w.softcap):value;};
  double reference_peak=-std::numeric_limits<double>::infinity(),gpu_peak=reference_peak;
  std::array<double,4> peak{};peak.fill(reference_peak);
  std::vector<float> decoded(w.k);
  for (uint32_t row=0;row<w.visible;++row) {
    const auto raw=w.raw.subspan(size_t(row)*row_bytes,row_bytes);
    // Independent scalar Q8 decoder and FP64 dot establish the floating
    // reference; the candidate below uses original signed bytes and INT32 dots.
    ZERO_CHECK(q8_decode_row(raw,decoded));
    double exact=0;
    for (uint32_t j=0;j<w.k;++j) exact+=double(decoded[j])*c.input[j];
    std::array<double,4> approximate{};
    for (uint32_t group=0;group<w.k/32;++group) {
      const auto* block=raw.data()+size_t(group)*34;
      const uint16_t bits=uint16_t(uint16_t(block[0])|(uint16_t(block[1])<<8));
      const double scale=float(std::bit_cast<std::float16_t>(bits));
      if (!std::isfinite(scale)) return failure("Q8 head has a nonfinite block scale",ErrorCode::validation);
      std::array<int32_t,4> dots{};
      for (uint32_t j=0;j<32;++j) {
        const int32_t weight=std::bit_cast<int8_t>(block[2+j]);
        for (uint32_t p=0;p<4;++p) dots[p]+=weight*split.values[(size_t(group)*4+p)*32+j];
      }
      double sum=0;
      for (uint32_t p=0;p<4;++p) {
        sum+=scale*std::ldexp(double(dots[p]),split.exponent[group]-7*int(p));
        approximate[p]+=sum;
      }
    }
    exact=capped(exact);
    if (!std::isfinite(exact)) return failure("Q8 reference projection is not finite",ErrorCode::validation);
    const double gpu=c.logits[row];
    const bool reference_best=float(exact)>reference_peak,gpu_best=gpu>gpu_peak;
    if (reference_best) reference_peak=float(exact);
    if (gpu_best) gpu_peak=gpu;
    for (uint32_t p=0;p<4;++p) {
      const double candidate=capped(approximate[p]);
      if (!std::isfinite(candidate)) return failure("Q8 integer projection is not finite",ErrorCode::validation);
      out[p].quantization_error=std::max(out[p].quantization_error,std::abs(candidate-exact));
      out[p].gpu_error=std::max(out[p].gpu_error,std::abs(double(float(candidate))-gpu));
      out[p].reference_gpu_error=std::max(out[p].reference_gpu_error,std::abs(double(float(exact))-gpu));
      if (reference_best) out[p].reference_token=row;
      if (gpu_best) out[p].gpu_token=row;
      if (float(candidate)>peak[p]) {peak[p]=float(candidate);out[p].candidate_token=row;}
    }
  }
  return out;
}
}
