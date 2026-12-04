#include "xmx_decode_replay.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
namespace zero {
uint64_t xmx_decode_weight_identity(const XmxDecodeRealWeights& w) {
  uint64_t hash=14695981039346656037ull;
  const auto byte=[&](uint8_t v){hash=(hash^v)*1099511628211ull;};
  const auto word=[&](uint32_t v){for (uint32_t shift=0;shift<32;shift+=8) byte(uint8_t(v>>shift));};
  word(w.experts);
  for (uint8_t v:w.raw) byte(v);
  for (float v:w.gate_scale) word(std::bit_cast<uint32_t>(v));
  for (float v:w.parameters) word(std::bit_cast<uint32_t>(v));
  return hash;
}
Status validate_xmx_decode_capture(const ModelMoeCapture& c,const XmxDecodeRealWeights& w,uint32_t layer) {
  if (c.experts!=128 || w.experts!=128 || c.input.size()!=2304 || c.routes.size()!=8 ||
      c.physical_layer!=layer || !c.weight_identity || c.weight_identity!=xmx_decode_weight_identity(w))
    return failure("captured M1 row does not match the layer, weights or H2304/I1152/Top8 workload",ErrorCode::validation);
  if (!std::ranges::all_of(c.input,[](float x){return std::isfinite(x);}))
    return failure("captured M1 row has nonfinite activations",ErrorCode::validation);
  for (size_t i=0;i<c.routes.size();++i) {
    if (c.routes[i].expert>=c.experts || !std::isfinite(c.routes[i].weight))
      return failure("captured M1 route is invalid",ErrorCode::validation);
    for (size_t j=0;j<i;++j) if (c.routes[j].expert==c.routes[i].expert)
      return failure("captured M1 routing repeats an expert",ErrorCode::validation);
  }
  return {};
}
}
