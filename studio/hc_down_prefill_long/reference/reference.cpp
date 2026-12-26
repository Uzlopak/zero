// What `hc_down_prefill_long` computes: for token t < m and output row o < 260, with v = 0.25 * sum over the four streams
// st of norms[t*4+st] * sum over the 64 blocks of 32 channels of scale * dot(Q8 row o, x * w), y = SiLU(v) for o < 256
// and y = v for the gate rows. x is the residual at x[t*8192 + c], w the norm weights at w[c]. The order of the
// additions, bit for bit:
// - A channel enters as a = (x*w) * (norm*32), split into the FP16 value and the FP16 rounding error of a.
// - A block is four `dpas` of 16 channels: errors of the channels 0-7 and 16-23, errors of 8-15 and 24-31, then the values.
// - Rank rows: sum = fma(block, scale, sum) over the blocks in order, started anew every four chunks of 8 blocks, and the
//   partial sums added in order. A group of up to 32 tokens that is no multiple of 8 keeps one sum.
// - Gate rows: one sum for each block position of a chunk, the eight added as (g0+g4)+(g2+g6) and so on.
// - v = sum * 2^-7.
// Q8 weights are int8 bytes of words in pack_q8_interleaved's order, with FP16 scales per 32 channels at
// row*256 + c/32. `hc_down_prefill`, the kernel below 128 tokens, computes the same. The tiled output,
// tiled = 1, is the same values in another order; hc_tiled_test covers it. The kernel's SiLU rounds differently from this.
#include "studio/dpas.hpp"
#include "studio/parallel.hpp"
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
constexpr uint32_t kRows=260, kCols=8192, kBlocks=256, kRank=256, kGroup=32;

template<class T> T load(const std::vector<char>& bytes, size_t index) {
  T value;
  std::memcpy(&value,bytes.data()+index*sizeof(T),sizeof(T));
  return value;
}

float to_hf(float v) { return static_cast<float>(static_cast<std::float16_t>(v)); }

struct Token { std::vector<float> value=std::vector<float>(kCols), error=std::vector<float>(kCols); };

Token split(const std::vector<char>& x, const std::vector<char>& w, const std::vector<char>& norms, uint32_t t) {
  Token token;
  for (uint32_t c=0;c<kCols;++c) {
    const float a=load<float>(x,size_t(t)*kCols+c)*load<float>(w,c)*(load<float>(norms,size_t(t)*4+c/2048)*32.f);
    token.value[c]=to_hf(a);
    token.error[c]=to_hf(a-token.value[c]);
  }
  return token;
}

float block_dot(const Token& token, const std::vector<float>& weights, uint32_t first) {
  float sum=0.f;
  for (const auto* part:{&token.error,&token.value})
    for (uint32_t half=0;half<2;++half) {
      float a[16], w[16];
      for (uint32_t j=0;j<8;++j)
        for (uint32_t side=0;side<2;++side) {
          const uint32_t c=first+side*16+half*8+j;
          a[2*j+side]=(*part)[c];
          w[2*j+side]=weights[c];
        }
      sum=Dpas::add16(sum,a,w);
    }
  return sum;
}
}

Result<std::vector<char>> studio_reference_hc_down_prefill_long(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=9 || args[7]!="0" || spec.outputs.size()!=1)
    return failure("studio: hc_down_prefill_long takes residual, norms, words, scales, y, m, tiles, tiled = 0, w and outputs y");
  const auto x=inputs.find(args[0]), norms=inputs.find(args[1]), words=inputs.find(args[2]), scales=inputs.find(args[3]), w=inputs.find(args[8]);
  ZERO_ASSIGN(m,parse_number<uint32_t>(args[5],"m"));
  if (x==inputs.end() || norms==inputs.end() || words==inputs.end() || scales==inputs.end() || w==inputs.end())
    return failure("studio: hc_down_prefill_long needs residual, norms, words, scales and w as inputs");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t live=size_t(m)*kRows;
  if (spec.elements!=live || live*4>size || size_t(m)*kCols*4>x->second.size() || size_t(m)*4*4>norms->second.size() ||
      size_t(kRows)*kCols>words->second.size() || size_t(kRows)*kBlocks*2>scales->second.size() || size_t(kCols)*4>w->second.size())
    return failure("studio: hc_down_prefill_long needs elements = m * 260, within its buffers");
  std::vector<Token> tokens(m);
  studio_parallel(m,[&](size_t t) { tokens[t]=split(x->second,w->second,norms->second,uint32_t(t)); });
  std::vector<char> out(size,0);
  studio_parallel(kRows,[&](size_t row) {
    std::vector<float> weights(kCols), scale(kBlocks);
    // Rows 8g..8g+7 take turns block by block (the last four rows among themselves).
    const uint32_t first=uint32_t(row)/8*8, members=std::min(8u,kRows-first);
    for (uint32_t c=0;c<kCols;++c)
      weights[c]=float(load<int8_t>(words->second,size_t(first*kBlocks+c/32*members+uint32_t(row)-first)*32+c%32));
    for (uint32_t b=0;b<kBlocks;++b) scale[b]=float(std::bit_cast<std::float16_t>(load<uint16_t>(scales->second,row*kBlocks+b)));
    for (uint32_t t=0;t<m;++t) {
      float y;
      if (row<kRank) {
        const uint32_t group=std::min(kGroup,m-t/kGroup*kGroup);
        const bool anew=group%8==0;
        float total=0.f, part=0.f;
        for (uint32_t b=0;b<kBlocks;++b) {
          part=std::fma(block_dot(tokens[t],weights,b*32),scale[b],part);
          if (anew && b%32==31) {
            total=b==31?part:part+total;
            part=0.f;
          }
        }
        const float v=(anew?total:part)*0.0078125f;
        y=v/(1.f+std::exp(-v));
      } else {
        float g[8]={};
        for (uint32_t b=0;b<kBlocks;++b) g[b%8]=std::fma(block_dot(tokens[t],weights,b*32),scale[b],g[b%8]);
        y=(((g[0]+g[4])+(g[2]+g[6]))+((g[1]+g[5])+(g[3]+g[7])))*0.0078125f;
      }
      std::memcpy(out.data()+(size_t(t)*kRows+row)*4,&y,4);
    }
  });
  return out;
}
}
