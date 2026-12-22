// What `moe_q4k_decode` computes: for each routed slot s and each row r below the live row count, the Q4_K dot
// product of expert ids[s]'s row r with the slot's 512 activations, stored as outputs[s * 2048 + r]. Then
// y[r] = shared[r] / (1 + exp(-gate)), folded with the eight slot sums in route order by fused multiply-adds
// with route weights. Rows past the live count stay zero in both outputs.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>

namespace zero {
namespace {
constexpr size_t kRows=2048, kSlots=8, kCols=512, kRecordBytes=2304, kExpertBytes=256*kRecordBytes;

uint32_t word_at(const std::vector<char>& bytes, size_t at) {
  uint32_t word;
  std::memcpy(&word,bytes.data()+at,4);
  return word;
}

float float_at(const std::vector<char>& bytes, size_t at) { return std::bit_cast<float>(word_at(bytes,at)); }

// fp16 to fp32 is exact.
float half_at(const std::vector<char>& bytes, size_t at) {
  uint16_t half;
  std::memcpy(&half,bytes.data()+at,2);
  const uint32_t sign=uint32_t(half&0x8000)<<16, exponent=(half>>10)&31, mantissa=half&1023;
  if (exponent==0) {
    const float magnitude=std::ldexp(float(mantissa),-24);
    return half&0x8000 ? -magnitude : magnitude;
  }
  if (exponent==31) return std::bit_cast<float>(sign|0x7F800000u|(mantissa<<13));
  return std::bit_cast<float>(sign|((exponent+112)<<23)|(mantissa<<13));
}

// Scale and minimum of sub-block j (0..7) from the three header words of one row.
void sub_block(uint32_t word0, uint32_t word1, uint32_t word2, unsigned j, uint32_t& scale, uint32_t& minimum) {
  if (j<4) {
    scale=(word0>>(8*j))&63u;
    minimum=(word1>>(8*j))&63u;
    return;
  }
  const unsigned shift=8*(j-4);
  const uint32_t byte=(word2>>shift)&255u;
  scale=(byte&15u)|((((word0>>shift)>>6)&3u)<<4);
  minimum=(byte>>4)|((((word1>>shift)>>6)&3u)<<4);
}

// One row of one expert. `record` is the byte offset of the eight-row record; the row is lane `lane` of it.
// Superblocks, then pairs of sub-blocks, then sub-blocks, then the eight words of 4 values, in the kernel's order.
float row_dot(const std::vector<char>& words, size_t record, size_t lane, const float* x) {
  float sum=0.f;
  for (size_t b=0;b<2;++b) {
    const size_t block=record+b*1152;
    const uint32_t word0=word_at(words,block+(8+lane)*4), word1=word_at(words,block+(16+lane)*4),
                   word2=word_at(words,block+(24+lane)*4);
    const float d=half_at(words,block+2*lane), dmin=half_at(words,block+16+2*lane);
    for (size_t pair=0;pair<4;++pair)
      for (size_t odd=0;odd<2;++odd) {
        const size_t j=2*pair+odd;
        uint32_t scale, minimum;
        sub_block(word0,word1,word2,unsigned(j),scale,minimum);
        const float step=d*float(scale), floor=dmin*float(minimum), negative_floor=-floor;
        for (size_t w=0;w<8;++w) {
          const uint32_t nibbles=word_at(words,block+128+pair*256+(8*w+lane)*4)>>(4*odd);
          float v[4];
          for (unsigned c=0;c<4;++c) v[c]=std::fma(float((nibbles>>(8*c))&15u),step,negative_floor);
          const float* xs=x+b*256+j*32+w*4;
          float dot=v[3]*xs[3];
          dot=std::fma(v[2],xs[2],dot);
          dot=std::fma(v[1],xs[1],dot);
          dot=std::fma(v[0],xs[0],dot);
          sum+=dot;
        }
      }
  }
  return sum;
}

float route_float(const std::vector<char>& routes, size_t word) { return float_at(routes,word*4); }
}

Result<std::vector<char>> studio_reference_moe_q4k_decode(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=8 || spec.outputs.size()!=2 || spec.outputs[0]!=args[3] || spec.outputs[1]!=args[7])
    return failure("studio: moe_q4k_decode takes x, words, ids, outputs, shared, gate, routes, y and outputs outputs, y");
  const auto x0=inputs.find(args[0]), words=inputs.find(args[1]), ids=inputs.find(args[2]),
             shared=inputs.find(args[4]), gate=inputs.find(args[5]), routes=inputs.find(args[6]);
  if (x0==inputs.end() || words==inputs.end() || ids==inputs.end() || shared==inputs.end() ||
      gate==inputs.end() || routes==inputs.end())
    return failure("studio: moe_q4k_decode needs x, words, ids, shared, gate and routes as inputs");
  const size_t rows=spec.elements;
  if (!rows || rows>kRows || rows%32)
    return failure("studio: moe_q4k_decode needs elements to be a multiple of 32, at most 2048");
  size_t outputs_bytes=0, y_bytes=0;
  for (const auto& buffer:spec.buffers) {
    if (buffer.name==args[3]) outputs_bytes=buffer.bytes;
    if (buffer.name==args[7]) y_bytes=buffer.bytes;
  }
  if (outputs_bytes<kSlots*kRows*4 || y_bytes<kRows*4 || x0->second.size()<kSlots*kCols*4 ||
      shared->second.size()<rows*4 || gate->second.size()<4 || routes->second.size()<64)
    return failure("studio: moe_q4k_decode buffers are too small for the shapes");
  std::vector<float> x(kSlots*kCols);
  for (size_t i=0;i<x.size();++i) x[i]=float_at(x0->second,i*4);
  // Expert IDs and route weights are the first eight and the next eight words of routes.
  std::vector<size_t> expert(kSlots);
  std::vector<float> weight(kSlots);
  for (size_t s=0;s<kSlots;++s) {
    expert[s]=word_at(routes->second,s*4);
    weight[s]=route_float(routes->second,8+s);
    if ((expert[s]+1)*kExpertBytes>words->second.size())
      return failure("studio: moe_q4k_decode expert ID is beyond words");
  }
  const float denominator=1.f+std::exp(-float_at(gate->second,0));
  std::vector<char> out(outputs_bytes+y_bytes,0);
  for (size_t r=0;r<rows;++r) {
    float sums[kSlots];
    for (size_t s=0;s<kSlots;++s) {
      sums[s]=row_dot(words->second,expert[s]*kExpertBytes+(r/8)*kRecordBytes,r%8,&x[s*kCols]);
      std::memcpy(out.data()+(s*kRows+r)*4,&sums[s],4);
    }
    float combined=float_at(shared->second,r*4)/denominator;
    for (size_t s=0;s<kSlots;++s) combined=std::fma(sums[s],weight[s],combined);
    std::memcpy(out.data()+outputs_bytes+r*4,&combined,4);
  }
  return out;
}
}
