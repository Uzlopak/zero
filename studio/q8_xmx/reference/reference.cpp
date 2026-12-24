// What the q8_xmx kernels (a16, row, verify) compute: y[t*n + r] for t < step[1] and r < n, the projection of token t's activations onto
// row r of n Q8_0 rows of k weights (k/32 blocks each). Block b of activation t is packed as q16_pack lays it out:
// with m tokens, the scale of (b, t) is the float word at b*m + t, and the 32 channels e of the block are
// 256 * high + low, where high is the signed byte e%4 of word m*blocks + ((t/8)*blocks + b)*128 + (t%8)*8 + e/4
// and low is the unsigned byte of the same position 64 words later. The weight of (r, b, e) is the signed byte
// r*k + b*32 + e, and row r's half scale of block b is at index r*blocks + b, once the rows are put in order: they come
// in tiles of eight (studio/q8_rows.hpp). Per block the integer dot is exact;
// the sum over blocks runs in order, each step fma(dot, weight_scale * activation_scale, sum), from +0.
#include "studio/q8_rows.hpp"
#include "studio/reference.hpp"
#include <algorithm>
#include <cmath>
#include <cstring>

namespace zero {
namespace {
uint32_t word_at(const std::vector<char>& bytes, size_t index) {
  uint32_t value;
  std::memcpy(&value,bytes.data()+index*4,4);
  return value;
}

float float_at(const std::vector<char>& bytes, size_t index) {
  float value;
  std::memcpy(&value,bytes.data()+index*4,4);
  return value;
}

float half_at(const std::vector<char>& bytes, size_t index) {
  _Float16 value;
  std::memcpy(&value,bytes.data()+index*2,2);
  return float(value);
}
}

Result<std::vector<char>> studio_reference_q8_xmx(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=8 || spec.outputs.size()!=1)
    return failure("studio: q8_xmx takes words, weights, scales, y, step, m, k and n and outputs y");
  const auto words=inputs.find(args[0]), weights=inputs.find(args[1]), scales=inputs.find(args[2]), step=inputs.find(args[4]);
  if (words==inputs.end() || weights==inputs.end() || scales==inputs.end() || step==inputs.end() || step->second.size()<8)
    return failure("studio: q8_xmx needs words, weights, scales and step as inputs");
  ZERO_ASSIGN(given,parse_number<uint32_t>(args[5],"m"));
  // The packing width, a multiple of eight. row and a16 are given it; verify is given the live count instead
  // and assumes a width of eight.
  const uint32_t m=(given+7)/8*8;
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[6],"k"));
  ZERO_ASSIGN(n,parse_number<uint32_t>(args[7],"n"));
  if (m==0 || n==0 || k==0 || k%256)
    return failure("studio: q8_xmx needs m and n > 0 and k a multiple of 256");
  uint32_t tokens;
  std::memcpy(&tokens,step->second.data()+4,4);
  const uint32_t live=std::min(given,tokens);
  const size_t blocks=k/32;
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t live_outputs=size_t(live)*n;
  const size_t word_count=size_t(m)*blocks+size_t((m+7)/8)*blocks*128;
  if (live_outputs!=spec.elements || live_outputs*4>size || word_count*4>words->second.size() ||
      studio_q8_stored(n)*k>weights->second.size() || studio_q8_stored(n)*blocks*2>scales->second.size())
    return failure("studio: q8_xmx needs elements = step[1] * n, and buffers that hold m, k and n");

  // Activation values and block scales, decoded once from the packed layout.
  std::vector<int> activation(size_t(live)*k);
  std::vector<float> act_scale(size_t(live)*blocks);
  for (uint32_t t=0;t<live;++t) {
    for (size_t b=0;b<blocks;++b) {
      act_scale[t*blocks+b]=float_at(words->second,b*m+t);
      const size_t tile=size_t(m)*blocks+((size_t(t)/8)*blocks+b)*128+(t%8)*8;
      for (size_t e=0;e<32;++e) {
        const uint32_t high=word_at(words->second,tile+e/4), low=word_at(words->second,tile+64+e/4);
        const int hi=int8_t(high>>((e%4)*8)), lo=int(uint8_t(low>>((e%4)*8)));
        activation[t*k+b*32+e]=256*hi+lo;
      }
    }
  }

  const auto rows=studio_q8_rows(weights->second,n,k), halves=studio_q8_row_scales(scales->second,n,k);
  std::vector<char> out(size,0);
  for (uint32_t t=0;t<live;++t) {
    for (uint32_t r=0;r<n;++r) {
      float sum=0.f;
      for (size_t b=0;b<blocks;++b) {
        const size_t row_block=size_t(r)*blocks+b;
        int dot=0;
        for (size_t e=0;e<32;++e)
          dot+=activation[t*k+b*32+e]*int(int8_t(rows[row_block*32+e]));
        const float scale=half_at(halves,row_block)*act_scale[t*blocks+b];
        sum=std::fma(float(dot),scale,sum);
      }
      std::memcpy(out.data()+(size_t(t)*n+r)*4,&sum,4);
    }
  }
  return out;
}
}
