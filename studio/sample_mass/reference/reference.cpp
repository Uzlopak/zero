// What `sample_mass` computes (sampler mode 3), one work group per chunk of 4096 ids. The distance key of a logit
// is the bit pattern of its scaled distance below the peak (0 for the peak, infinity where the mass rounds to zero).
// partial[2c] is the sum of exp(-distance) over the chunk's ids with key below the boundary, and partial[2c+1] is the
// count of ids whose key equals the boundary, as a float's bit pattern. The sums are taken in the kernel's order:
// each of 128 lanes adds its ids in increasing order, each subgroup of 8 lanes is summed as a tree of pairs,
// and the 16 subgroups are added in pairs starting from zero.
#include "studio/reference.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>

namespace zero {
namespace {
constexpr uint32_t kChunk=4096, kLanes=128, kInf=0x7f800000u;

template<class T> T load(const std::vector<char>& bytes, size_t index) {
  T value;
  std::memcpy(&value,bytes.data()+index*4,4);
  return value;
}

uint32_t distance_key(float score, float peak, float inverse_fraction, int32_t inverse_exponent) {
  if (std::isinf(score)) return kInf;
  if (score == peak) return 0u;
  float diff;
  int32_t shift=inverse_exponent;
  if (score < 0.0f && peak > 0.0f && std::max(peak,-score) >= 1.7e38f) {
    diff=peak*0.5f-score*0.5f;
    ++shift;
  } else {
    diff=peak-score;
  }
  int exponent;
  const float fraction=std::frexp(diff,&exponent)*inverse_fraction;
  exponent+=shift;
  if (exponent > 10) return kInf;
  if (exponent < -149) return 0u;
  return std::bit_cast<uint32_t>(std::ldexp(fraction,exponent));
}

// exp(-d) as exp2 of the product with log2 e, the same operations as the kernel.
float mass(uint32_t key) { return std::exp2(-std::bit_cast<float>(key)*1.44269504f); }

float sum8(const float* a) { return ((a[0]+a[1])+(a[2]+a[3]))+((a[4]+a[5])+(a[6]+a[7])); }
}

Result<std::vector<char>> studio_reference_sample_mass(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || spec.outputs.size()!=1) return failure("studio: sample_mass takes logits, state, partial, params, result, vocab, mode and outputs partial");
  const auto logits=inputs.find(args[0]), state=inputs.find(args[1]), params=inputs.find(args[3]);
  ZERO_ASSIGN(vocab,parse_number<uint32_t>(args[5],"vocab"));
  if (logits==inputs.end() || state==inputs.end() || params==inputs.end() || state->second.size()<12 || params->second.size()<16)
    return failure("studio: sample_mass needs logits, state (peak, boundary) and params as inputs");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t chunks=(size_t(vocab)+kChunk-1)/kChunk;
  if (!vocab || spec.elements!=vocab || size_t(vocab)*4>logits->second.size() || chunks*8>size)
    return failure("studio: sample_mass needs elements = vocab, that many logits and two partial words per chunk");
  const float peak=load<float>(state->second,1);
  const float inverse_fraction=load<float>(params->second,0), top_p=load<float>(params->second,1);
  const int32_t inverse_exponent=load<int32_t>(params->second,3);
  const uint32_t boundary=top_p>=1.0f ? kInf : load<uint32_t>(state->second,2);
  std::vector<char> out(size,0);
  for (size_t c=0;c<chunks;++c) {
    const uint32_t first=uint32_t(c*kChunk), end=std::min<uint32_t>(first+kChunk,vocab);
    float lane_mass[kLanes];
    uint32_t ties=0;
    for (uint32_t lane=0;lane<kLanes;++lane) {
      float inside=0.0f;
      for (uint32_t id=first+lane;id<end;id+=kLanes) {
        const float score=load<float>(logits->second,id);
        const uint32_t key=distance_key(score,peak,inverse_fraction,inverse_exponent);
        if (key < boundary) inside+=mass(key);
        else if (key == boundary && key < kInf) ++ties;
      }
      lane_mass[lane]=inside;
    }
    float subgroup[kLanes/8];
    for (uint32_t s=0;s<kLanes/8;++s) subgroup[s]=sum8(lane_mass+8*s);
    float inside=0.0f;
    for (uint32_t s=0;s<kLanes/8;s+=2) inside+=subgroup[s]+subgroup[s+1];
    std::memcpy(out.data()+(2*c)*4,&inside,4);
    std::memcpy(out.data()+(2*c+1)*4,&ties,4);
  }
  return out;
}
}
