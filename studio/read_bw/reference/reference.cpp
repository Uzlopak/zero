// What `read_bw` computes: a grid-stride sum of float4 elements per work-item, then out[g] = sum.x only where the
// four components add up to exactly 123456. Work-item g sums elements g, g + G, g + 2G, ... (G = total work-items),
// each component in element order from 0, and the components combine as ((x + y) + z) + w, as the kernel does.
// Outputs the kernel never writes stay zero.
#include "studio/reference.hpp"
#include <charconv>
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_read_bw(const StudioCase& spec, const StudioBytes& inputs) {
  if (spec.stages.empty() || spec.stages.front().args.size()!=3 || spec.outputs.size()!=1)
    return failure("studio: read_bw takes data, out and count and outputs out");
  const auto& args=spec.stages.front().args;
  const auto data=inputs.find(args[0]);
  uint32_t count=0;
  const std::string& text=args[2];
  if (std::from_chars(text.data(),text.data()+text.size(),count).ec!=std::errc{} || count!=spec.elements)
    return failure("studio: read_bw count must equal elements");
  size_t out_bytes=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) out_bytes=buffer.bytes;
  const auto& launch=spec.stages.front().launch;
  const size_t total=size_t(launch.grid[0])*launch.group[0];
  if (data==inputs.end() || data->second.size()<size_t(count)*16 || total*4>out_bytes)
    return failure("studio: read_bw needs count float4 in data and one float per work-item in out");
  std::vector<char> out(out_bytes,0);
  for (size_t g=0;g<total;++g) {
    float sx=0.f, sy=0.f, sz=0.f, sw=0.f;
    for (size_t i=g;i<count;i+=total) {
      float v[4];
      std::memcpy(v,data->second.data()+i*16,16);
      sx+=v[0]; sy+=v[1]; sz+=v[2]; sw+=v[3];
    }
    const float sum=((sx+sy)+sz)+sw;
    if (sum==123456.0f) std::memcpy(out.data()+g*4,&sx,4);
  }
  return out;
}
}
