// What `moe_router_decode` computes, for each token t < elements: logits[t][r] = dot(router row r, x[t]) for the 256
// expert rows, and gate_sum[t][0] = dot(shared gate row, x[t]). Each token's gate_sum takes 16 words; the other 15 stay zero.
// Each dot product runs in the kernel's order: 8 lanes, each with two fma chains over columns lane + 16k and lane + 8 + 16k,
// then the lane tree 4, 2, 1 of its 8-wide subgroup. Weights are BF16 (the high half of an FP32 word).
#include "studio/reference.hpp"
#include <cmath>
#include <cstdint>
#include <cstring>
#include <string>
#include <vector>

namespace zero {
namespace {
constexpr size_t kCols=2048, kRows=256, kLanes=8, kStride=16;

float load_f32(const std::vector<char>& data, size_t index) {
  float value;
  std::memcpy(&value,data.data()+index*4,4);
  return value;
}

std::vector<float> bf16_rows(const std::vector<char>& data, size_t rows) {
  std::vector<float> out(rows*kCols);
  for (size_t i=0;i<out.size();++i) {
    uint16_t half;
    std::memcpy(&half,data.data()+i*2,2);
    const uint32_t bits=uint32_t(half)<<16;
    std::memcpy(&out[i],&bits,4);
  }
  return out;
}

// One row of weights against one token's columns, in the kernel's order.
float dot(const float* row, const std::vector<char>& x, size_t token) {
  float sum[kLanes];
  for (size_t lane=0;lane<kLanes;++lane) {
    float lo=0.f, hi=0.f;
    for (size_t col=lane;col<kCols;col+=16) {
      lo=std::fma(row[col],load_f32(x,token*kCols+col),lo);
      hi=std::fma(row[col+8],load_f32(x,token*kCols+col+8),hi);
    }
    sum[lane]=lo+hi;
  }
  for (size_t stride=kLanes/2;stride>0;stride/=2) {
    float next[kLanes];
    for (size_t lane=0;lane<kLanes;++lane) next[lane]=sum[lane]+sum[lane^stride];
    std::memcpy(sum,next,sizeof sum);
  }
  return sum[0];
}
}  // namespace

Result<std::vector<char>> studio_reference_moe_router_decode(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=5 || spec.outputs.size()!=2)
    return failure("studio: moe_router_decode takes x, router, gate, logits, gate_sum and outputs logits, gate_sum");
  const auto x=inputs.find(args[0]), router=inputs.find(args[1]), gate=inputs.find(args[2]);
  if (x==inputs.end() || router==inputs.end() || gate==inputs.end())
    return failure("studio: moe_router_decode needs x, router and gate as inputs");
  size_t logits_size=0, sum_size=0;
  for (const auto& buffer:spec.buffers) {
    if (buffer.name==spec.outputs[0]) logits_size=buffer.bytes;
    if (buffer.name==spec.outputs[1]) sum_size=buffer.bytes;
  }
  const size_t tokens=spec.elements;
  if (tokens*kRows*4>logits_size || tokens*kStride*4>sum_size || tokens*kCols*4>x->second.size() ||
      kRows*kCols*2>router->second.size() || kCols*2>gate->second.size())
    return failure("studio: moe_router_decode needs elements tokens of x, logits and gate_sum, and 256 rows of router");
  const std::vector<float> router_rows=bf16_rows(router->second,kRows);
  const std::vector<float> gate_row=bf16_rows(gate->second,1);
  std::vector<char> logits(logits_size,0), sums(sum_size,0);
  for (size_t t=0;t<tokens;++t) {
    for (size_t r=0;r<kRows;++r) {
      const float value=dot(&router_rows[r*kCols],x->second,t);
      std::memcpy(logits.data()+(t*kRows+r)*4,&value,4);
    }
    const float shared=dot(gate_row.data(),x->second,t);
    std::memcpy(sums.data()+t*kStride*4,&shared,4);
  }
  logits.insert(logits.end(),sums.begin(),sums.end());
  return logits;
}
}  // namespace zero
