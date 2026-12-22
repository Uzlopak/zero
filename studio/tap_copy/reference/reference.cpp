// What `tap_copy` computes: the rows of src, one per token t < elements / width, go to the tap ring at row
// (position + t) % capacity, slot `slot` of `taps`: dst[((row * taps + slot) * width) + c] = src[t * width + c].
// Everything else in dst stays zero. Rows must not wrap onto each other (tokens <= capacity), since the order of
// two writes to one row is not defined on the GPU.
#include "studio/reference.hpp"
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_tap_copy(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || spec.outputs.size()!=1)
    return failure("studio: tap_copy takes src, dst, position, width, capacity, taps, slot and outputs dst");
  const auto src=inputs.find(args[0]), position=inputs.find(args[2]);
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[3],"width"));
  ZERO_ASSIGN(capacity,parse_number<uint32_t>(args[4],"capacity"));
  ZERO_ASSIGN(taps,parse_number<uint32_t>(args[5],"taps"));
  ZERO_ASSIGN(slot,parse_number<uint32_t>(args[6],"slot"));
  if (src==inputs.end() || position==inputs.end() || position->second.size()<4)
    return failure("studio: tap_copy needs src and position as inputs");
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  if (!width || !capacity || !taps || slot>=taps || spec.elements % width)
    return failure("studio: tap_copy needs elements = tokens * width, with slot < taps");
  const size_t tokens=spec.elements/width;
  if (tokens>capacity) return failure("studio: tap_copy writes its tokens to distinct rows, so tokens <= capacity");
  const size_t bytes=spec.elements*4;
  if (bytes>src->second.size() || size_t(capacity)*taps*width*4>size)
    return failure("studio: tap_copy needs the source rows and the whole ring inside their buffers");
  uint32_t start;
  std::memcpy(&start,position->second.data(),4);
  std::vector<char> out(size,0);
  for (size_t t=0;t<tokens;++t) {
    // Unsigned 32-bit wrap, as the kernel's position + token.
    const uint32_t row=uint32_t(start+uint32_t(t))%capacity;
    std::memcpy(out.data()+((size_t(row)*taps+slot)*width)*4,src->second.data()+t*width*4,size_t(width)*4);
  }
  return out;
}
}
