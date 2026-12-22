// What `ple_accept` computes: the engram history after committing the first n = step[1] tokens of a run. The
// history is a window of rows = (taps - 1) * dilation rows of `channels` floats, followed by the n normed input
// rows. Row r of the new history is row r + n of that window, so rows past the window's end come from the inputs.
// The reference reads the window as it was before the call. Bytes past the written rows keep their input value.
#include "studio/reference.hpp"
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_ple_accept(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=6 || spec.outputs.size()!=1 || spec.outputs[0]!=args[1])
    return failure("studio: ple_accept takes normed, history, step, channels, taps, dilation and outputs history");
  const auto normed=inputs.find(args[0]), history=inputs.find(args[1]), step=inputs.find(args[2]);
  if (normed==inputs.end() || history==inputs.end() || step==inputs.end() || step->second.size()<8)
    return failure("studio: ple_accept needs normed, history and step as inputs");
  ZERO_ASSIGN(channels,parse_number<uint32_t>(args[3],"channels"));
  ZERO_ASSIGN(taps,parse_number<uint32_t>(args[4],"taps"));
  ZERO_ASSIGN(dilation,parse_number<uint32_t>(args[5],"dilation"));
  uint32_t tokens;
  std::memcpy(&tokens,step->second.data()+4,4);
  const size_t rows=size_t(taps-1)*dilation, width=size_t(channels)*4;
  if (!channels || spec.elements!=channels || taps<1 || !dilation)
    return failure("studio: ple_accept needs elements = channels, taps >= 1 and dilation >= 1");
  if (rows*width>history->second.size() || size_t(tokens)*width>normed->second.size())
    return failure("studio: ple_accept needs the history rows and the n input rows inside their buffers");
  std::vector<char> out=history->second;
  for (size_t r=0;r<rows;++r) {
    const size_t at=r+tokens;
    const char* source=at<rows ? history->second.data()+at*width : normed->second.data()+(at-rows)*width;
    std::memcpy(out.data()+r*width,source,width);
  }
  return out;
}
}
