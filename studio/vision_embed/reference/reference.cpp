// What `vision_embed` computes: for each token t < elements / hidden, with row = positions[step[0] + t].w,
// a nonzero row copies image row (row - 1) into every one of the `streams` residual rows of token t.
// A zero row leaves that token's residual untouched (zero). Bytes past the written part stay zero.
#include "studio/reference.hpp"
#include <cstring>

namespace zero {
namespace {
uint32_t word_at(const std::vector<char>& bytes, size_t at) {
  uint32_t value;
  std::memcpy(&value, bytes.data() + at, 4);
  return value;
}
}

Result<std::vector<char>> studio_reference_vision_embed(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=6 || spec.outputs.size()!=1 || spec.outputs[0]!=args[0])
    return failure("studio: vision_embed takes residual, image, positions, step, hidden, streams and outputs residual");
  const auto image=inputs.find(args[1]), positions=inputs.find(args[2]), step=inputs.find(args[3]);
  if (image==inputs.end() || positions==inputs.end() || step==inputs.end() || step->second.size()<4)
    return failure("studio: vision_embed needs image, positions and step as inputs");
  ZERO_ASSIGN(hidden,parse_number<uint32_t>(args[4],"hidden"));
  ZERO_ASSIGN(streams,parse_number<uint32_t>(args[5],"streams"));
  if (hidden==0 || hidden%128 || streams==0) return failure("studio: vision_embed needs hidden a multiple of 128 and streams > 0");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t tokens=spec.elements/hidden;
  if (tokens==0 || tokens*hidden!=spec.elements)
    return failure("studio: vision_embed needs elements = tokens * hidden");
  const size_t first=word_at(step->second,0);
  if ((first+tokens)*16>positions->second.size())
    return failure("studio: vision_embed positions do not cover the tokens");
  if (tokens*streams*hidden*4>size) return failure("studio: vision_embed residual is too small for the tokens");
  std::vector<char> out(size,0);
  for (size_t t=0;t<tokens;++t) {
    const uint32_t row=word_at(positions->second,(first+t)*16+12);
    if (!row) continue;
    if (size_t(row)*hidden*4>image->second.size()) return failure("studio: vision_embed row is past the image");
    for (uint32_t s=0;s<streams;++s)
      std::memcpy(out.data()+((t*streams+s)*hidden)*4, image->second.data()+(size_t(row-1)*hidden)*4, size_t(hidden)*4);
  }
  return out;
}
}
