// What `f16_pack_tiled` computes: x holds m rows of k channels as float pairs. Each row is rounded to FP16 (the
// value, and the rounding error a - FP16(a) as a second FP16 value) and both are written in the eight-token tiled
// layout the matrix engine reads: tile t0/8 holds k*4 words; within it, channel group g (32 channels) is 128 words,
// its first 64 words cover channels 0..15 and the next 64 channels 16..31, and word token%8*8 + pair%8 holds the
// FP16 pair (channel 2p in the low half, 2p+1 in the high half). Rows from m up to the tile end repeat row m-1.
// Words past the written tiles stay zero.
#include "studio/reference.hpp"
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
uint16_t half_bits(float value) {
  const std::float16_t h=static_cast<std::float16_t>(value);
  uint16_t bits;
  std::memcpy(&bits, &h, 2);
  return bits;
}

uint32_t pack_pair(float low, float high) {
  return uint32_t(half_bits(low)) | uint32_t(half_bits(high)) << 16;
}
}  // namespace

Result<std::vector<char>> studio_reference_f16_pack_tiled(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=5 || spec.outputs.size()!=2) return failure("studio: f16_pack_tiled takes x, words, low, m, k and outputs words, low");
  const auto x=inputs.find(args[0]);
  if (x==inputs.end()) return failure("studio: f16_pack_tiled needs x as an input");
  ZERO_ASSIGN(m,parse_number<uint32_t>(args[3],"m"));
  ZERO_ASSIGN(k,parse_number<uint32_t>(args[4],"k"));
  if (m==0 || k==0 || k%32!=0) return failure("studio: f16_pack_tiled needs m > 0 and k a multiple of 32");
  size_t words_size=0, low_size=0;
  for (const auto& buffer:spec.buffers) {
    if (buffer.name==spec.outputs[0]) words_size=buffer.bytes;
    if (buffer.name==spec.outputs[1]) low_size=buffer.bytes;
  }
  const size_t tiles=(size_t(m)+7)/8, pairs=k/2;
  const size_t needed=tiles*k*4*4;
  if (needed>words_size || needed>low_size || size_t(m)*k*4>x->second.size())
    return failure("studio: f16_pack_tiled needs x for m rows and words and low for the tiles");
  std::vector<char> words(words_size,0), low(low_size,0);
  for (size_t token=0;token<tiles*8;++token) {
    const size_t source=token<m?token:m-1;
    for (size_t pair=0;pair<pairs;++pair) {
      float v[2];
      std::memcpy(v,x->second.data()+(source*pairs+pair)*8,8);
      const float e0=v[0]-static_cast<float>(static_cast<std::float16_t>(v[0]));
      const float e1=v[1]-static_cast<float>(static_cast<std::float16_t>(v[1]));
      const size_t word=(token/8)*k*4+(pair/16)*128+(pair%16/8)*64+(token%8)*8+pair%8;
      const uint32_t value=pack_pair(v[0],v[1]), error=pack_pair(e0,e1);
      std::memcpy(words.data()+word*4,&value,4);
      std::memcpy(low.data()+word*4,&error,4);
    }
  }
  std::vector<char> out=std::move(words);
  out.insert(out.end(),low.begin(),low.end());
  return out;
}
}  // namespace zero
