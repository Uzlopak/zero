// What `embed_q5k` computes: for each token t < elements / (hidden * streams), the row ids[t] of the Q5_K table
// (vocab rows of hidden values, 256 to a 176-byte block) dequantised to y[t][s][c] for every stream s.
// Dequantisation follows the Q5_K definition: value = d * scale * q - dmin * min, with q a 5-bit value.
#include "studio/reference.hpp"
#include <cstring>

namespace zero {
namespace {
float half_to_float(uint16_t h) {
  const uint32_t sign=uint32_t(h>>15)<<31, exponent=(h>>10)&31, mantissa=h&1023;
  uint32_t bits;
  if (exponent==0) bits=sign;  // zero and denormals: the fill never makes them
  else bits=sign|((exponent+112)<<23)|(mantissa<<13);
  float f;
  std::memcpy(&f,&bits,4);
  return f;
}
// Scale and minimum of sub-block j (0..7) from the twelve packed 6-bit fields.
void scale_min(const unsigned char* s, int j, uint32_t& scale, uint32_t& minimum) {
  if (j<4) {
    scale=s[j]&63u;
    minimum=s[j+4]&63u;
  } else {
    scale=(s[j+4]&15u)|((s[j-4]>>6)<<4);
    minimum=(s[j+4]>>4)|((s[j]>>6)<<4);
  }
}
}

Result<std::vector<char>> studio_reference_embed_q5k(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=6 || spec.outputs.size()!=1) return failure("studio: embed_q5k takes ids, table, y, hidden, streams, vocab and outputs y");
  const auto ids=inputs.find(args[0]), table=inputs.find(args[1]);
  if (ids==inputs.end() || table==inputs.end()) return failure("studio: embed_q5k needs ids and table as inputs");
  ZERO_ASSIGN(hidden,parse_number<uint32_t>(args[3],"hidden"));
  ZERO_ASSIGN(streams,parse_number<uint32_t>(args[4],"streams"));
  ZERO_ASSIGN(vocab,parse_number<uint32_t>(args[5],"vocab"));
  if (!hidden || hidden%256 || !streams || !vocab) return failure("studio: embed_q5k needs hidden a multiple of 256, streams and vocab");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t row_bytes=size_t(hidden/256)*176;
  const size_t per_token=size_t(hidden)*streams;
  if (!per_token || spec.elements%per_token || spec.elements*4>size) return failure("studio: embed_q5k needs elements = tokens * hidden * streams");
  const size_t tokens=spec.elements/per_token;
  if (tokens*4>ids->second.size() || vocab*row_bytes>table->second.size())
    return failure("studio: embed_q5k: ids or table too short for the case");
  std::vector<char> out(size,0);
  for (size_t t=0;t<tokens;++t) {
    uint32_t row;
    std::memcpy(&row,ids->second.data()+t*4,4);
    if (row>=vocab) return failure("studio: embed_q5k: token id outside the vocabulary");
    for (uint32_t c=0;c<hidden;++c) {
      const auto* block=reinterpret_cast<const unsigned char*>(table->second.data())+(size_t(row)*(hidden/256)+c/256)*176;
      uint16_t dh,dminh;
      std::memcpy(&dh,block,2);
      std::memcpy(&dminh,block+2,2);
      const float d=half_to_float(dh), dmin=half_to_float(dminh);
      const uint32_t j=(c%256)/32, l=c%32;
      uint32_t scale, minimum;
      scale_min(block+4,int(j),scale,minimum);
      const uint32_t byte=block[48+(j/2)*32+l];
      const uint32_t nibble=(j&1)?byte>>4:byte&15u;
      const uint32_t high=(block[16+l]>>j)&1u;
      const uint32_t q=nibble|(high<<4);
      const float value=d*float(scale)*float(q)-dmin*float(minimum);
      for (uint32_t s=0;s<streams;++s) {
        const size_t index=(t*streams+s)*hidden+c;
        std::memcpy(out.data()+index*4,&value,4);
      }
    }
  }
  return out;
}
}
