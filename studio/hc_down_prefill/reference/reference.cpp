// What `hc_down_prefill` computes: for token t < m and output row o < 260, with v = 0.25 * sum over the
// four streams st of norms[t*4+st] * S(st), where S(st) is the sum of the 16 parts of Q8 row o dotted with
// the packed activations, y = SiLU(v) for o < 256 and y = v for the gate rows.
// The tiled output, tiled = 1, is the same values in another order; hc_tiled_test covers it.
// packed holds x*w per channel k = st*2048 + part*128 + lane*16 + j at packed[t*8192 + st*2048 + part*128 + j*8 + lane].
// Q8 weights are int8 bytes of words at row*8192 + k, with fp16 scales per 32 bytes at row*256 + k/32.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <stdfloat>

namespace zero {
namespace {
constexpr uint32_t kRows=260, kCols=8192, kStreams=4, kParts=16, kLanes=8, kOut=256;

template<class T> T load(const std::vector<char>& bytes, size_t index) {
  T value;
  std::memcpy(&value,bytes.data()+index*sizeof(T),sizeof(T));
  return value;
}

// One 4-element dot as the kernel orders it: the product of component 3, then fused multiply-adds of 2, 1, 0.
float dot4(const float w[4], const float a[4]) {
  float r=a[3]*w[3];
  r=std::fma(a[2],w[2],r);
  r=std::fma(a[1],w[1],r);
  return std::fma(a[0],w[0],r);
}

// Lane value for one part: four 4-element dots of 16 channels, added in order, scaled by the block scale.
float lane_value(const std::vector<char>& packed, const std::vector<char>& words, const std::vector<char>& scales,
                 uint32_t token, uint32_t row, uint32_t stream, uint32_t part, uint32_t lane) {
  const size_t block=size_t(stream)*2048+size_t(part)*128;
  const size_t first=block+size_t(lane)*16;
  float total=0.f;
  for (uint32_t chunk=0;chunk<4;++chunk) {
    float w[4], a[4];
    for (uint32_t i=0;i<4;++i) {
      const uint32_t j=chunk*4+i;
      w[i]=float(load<int8_t>(words,size_t(row)*kCols+first+j));
      a[i]=load<float>(packed,size_t(token)*kCols+block+size_t(j)*8+lane);
    }
    const float dot=dot4(w,a);
    total=chunk ? total+dot : dot;
  }
  const float scale=static_cast<float>(std::bit_cast<std::float16_t>(load<uint16_t>(scales,size_t(row)*(kCols/32)+first/32)));
  return total*scale;
}

// The part reduced over its eight lanes: pairs at distance 4, then (x0 + x2) + (x1 + x3).
float part_sum(const std::vector<char>& packed, const std::vector<char>& words, const std::vector<char>& scales,
               uint32_t token, uint32_t row, uint32_t stream, uint32_t part) {
  float v[kLanes];
  for (uint32_t lane=0;lane<kLanes;++lane) v[lane]=lane_value(packed,words,scales,token,row,stream,part,lane);
  float a[4];
  for (uint32_t i=0;i<4;++i) a[i]=v[i]+v[i+4];
  return (a[0]+a[2])+(a[1]+a[3]);
}
}

Result<std::vector<char>> studio_reference_hc_down_prefill(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=8 || args[7]!="0" || spec.outputs.size()!=1)
    return failure("studio: hc_down_prefill takes packed, norms, words, scales, y, m, tiles, tiled = 0 and outputs y");
  const auto packed=inputs.find(args[0]), norms=inputs.find(args[1]), words=inputs.find(args[2]), scales=inputs.find(args[3]);
  ZERO_ASSIGN(m,parse_number<uint32_t>(args[5],"m"));
  if (packed==inputs.end() || norms==inputs.end() || words==inputs.end() || scales==inputs.end())
    return failure("studio: hc_down_prefill needs packed, norms, words and scales as inputs");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t live=size_t(m)*kRows;
  if (spec.elements!=live || live*4>size || size_t(m)*kCols*4>packed->second.size() ||
      size_t(m)*kStreams*4>norms->second.size() || size_t(kRows)*kCols>words->second.size() ||
      size_t(kRows)*(kCols/32)*2>scales->second.size())
    return failure("studio: hc_down_prefill needs elements = m * 260, within its buffers");
  std::vector<char> out(size,0);
  for (uint32_t token=0;token<m;++token) {
    for (uint32_t row=0;row<kRows;++row) {
      float total=0.f;
      for (uint32_t stream=0;stream<kStreams;++stream) {
        float sum=0.f;
        for (uint32_t part=0;part<kParts;++part)
          sum+=part_sum(packed->second,words->second,scales->second,token,row,stream,part);
        total=std::fma(sum,load<float>(norms->second,size_t(token)*kStreams+stream),total);
      }
      const float v=total*0.25f;
      const float y=row<kOut ? v/(1.f+std::exp(-v)) : v;
      std::memcpy(out.data()+(size_t(token)*kRows+row)*4,&y,4);
    }
  }
  return out;
}
}
