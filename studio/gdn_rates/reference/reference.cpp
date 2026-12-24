// What gdn_rates computes: the DeltaNet beta and alpha gates, one Q8_0 dot product per (token, gate head).
// The 64 weight rows, in tiles of eight (studio/q8_rows.hpp), are beta rows 0..31 then alpha rows 32..63, each a row of 64 Q8_0 blocks (int8 quants q and
// an FP16 scale s). Each block's dot product is taken with x = hi + lo, where hi and lo are the FP16 activation and
// its FP16 rounding error, as f16_pack_tiled stores them: channel c is half c&1 of word c/2, and words of an
// eight-token tile are laid out in 128-word blocks of 32 channels. The output for token t is beta[t*32+h] and
// alpha[t*32+h] for h < 32. Summation: eight subgroups each sum blocks part, part+8, ...; the partials then add
// in order 0..7. Within a block, the hi activations then the lo activations accumulate as in studio/dpas.hpp, and
// the block sum is fused with its scale. A precise case (truth: double) adds the channels in order in double.
#include "studio/dpas.hpp"
#include "studio/q8_rows.hpp"
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>
#include <type_traits>
#include <vector>

namespace zero {
namespace {
constexpr uint32_t kRows=64, kBlocks=64;
constexpr size_t kTileWords=8192;

// Two packed FP16 halves per word; f16_pack_tiled writes channel pair p of token t at this word index.
size_t word_index(uint32_t token, uint32_t pair) {
  return size_t(token/8)*kTileWords + (pair/16)*128 + ((pair%16)/8)*64 + (token%8)*8 + pair%8;
}

float half_to_float(uint16_t h) {
  const float sign=(h&0x8000)?-1.f:1.f;
  const int e=(h>>10)&31;
  const int m=h&1023;
  if (e==0) return sign*std::ldexp(float(m),-24);
  return sign*std::ldexp(1.f+float(m)/1024.f,e-15);
}

float channel(const std::vector<char>& words, uint32_t token, uint32_t c) {
  uint32_t word;
  std::memcpy(&word,words.data()+word_index(token,c/2)*4,4);
  return half_to_float(uint16_t((c&1) ? word>>16 : word&0xffff));
}

float scale_of(const std::vector<char>& scales, uint32_t block) {
  uint16_t bits;
  std::memcpy(&bits,scales.data()+size_t(block)*2,2);
  return half_to_float(bits);
}

struct Inputs {
  const std::vector<char>& words;
  const std::vector<char>& low;
  const std::vector<char>& weights;
  const std::vector<char>& scales;
};

// One gate value: token t, weight row `row`, in the summation order described above.
template<typename T>
T rate(const Inputs& in, uint32_t t, uint32_t row) {
  T partial[8];
  for (uint32_t part=0;part<8;++part) {
    T sum=0;
    for (uint32_t j=part;j<kBlocks;j+=8) {
      T p=0;
      for (const auto* activations:{&in.words,&in.low}) {
        float x[32], q[32];
        for (uint32_t k=0;k<32;++k) {
          x[k]=channel(*activations,t,32*j+k);
          q[k]=float(int8_t(in.weights[(size_t(row)*kBlocks+j)*32+k]));
        }
        if constexpr (std::is_same_v<T,float>) p=Dpas::add32(p,x,q);
        else for (uint32_t k=0;k<32;++k) p=std::fma(T(x[k]),T(q[k]),p);
      }
      sum=std::fma(p,T(scale_of(in.scales,row*kBlocks+j)),sum);
    }
    partial[part]=sum;
  }
  T total=partial[0];
  for (uint32_t part=1;part<8;++part) total+=partial[part];
  return total;
}
}

Result<std::vector<char>> studio_reference_gdn_rates(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=6 || spec.outputs.size()!=2 || spec.outputs[0]!=args[4] || spec.outputs[1]!=args[5])
    return failure("studio: gdn_rates takes words, low, weights, scales, beta, alpha and outputs beta, alpha");
  const auto words=inputs.find(args[0]), low=inputs.find(args[1]), weights=inputs.find(args[2]),
             scales=inputs.find(args[3]);
  if (words==inputs.end() || low==inputs.end() || weights==inputs.end() || scales==inputs.end())
    return failure("studio: gdn_rates needs words, low, weights and scales as inputs");
  const uint32_t tokens=uint32_t(spec.elements);
  if (tokens==0 || tokens%8!=0) return failure("studio: gdn_rates covers whole eight-token tiles only");
  size_t beta_size=0, alpha_size=0;
  for (const auto& buffer:spec.buffers) {
    if (buffer.name==spec.outputs[0]) beta_size=buffer.bytes;
    if (buffer.name==spec.outputs[1]) alpha_size=buffer.bytes;
  }
  constexpr uint32_t heads=32;
  const size_t live=size_t(tokens)*heads*4;
  const size_t packed=size_t(tokens/8)*kTileWords*4;
  if (live>beta_size || live>alpha_size || packed>words->second.size() || packed>low->second.size() ||
      size_t(kRows)*kBlocks*32>weights->second.size() || size_t(kRows)*kBlocks*2>scales->second.size())
    return failure("studio: gdn_rates needs elements (a multiple of 8) within its buffers");
  const auto rows=studio_q8_rows(weights->second,kRows,kBlocks*32);
  const auto halves=studio_q8_row_scales(scales->second,kRows,kBlocks*32);
  const Inputs in{words->second,low->second,rows,halves};
  std::vector<char> beta(beta_size,0), alpha(alpha_size,0);
  for (uint32_t t=0;t<tokens;++t) {
    for (uint32_t row=0;row<kRows;++row) {
      const float value=spec.precise ? float(rate<double>(in,t,row)) : rate<float>(in,t,row);
      std::vector<char>& out=row<heads?beta:alpha;
      std::memcpy(out.data()+(size_t(t)*heads+row%heads)*4,&value,4);
    }
  }
  beta.insert(beta.end(),alpha.begin(),alpha.end());
  return beta;
}
}
