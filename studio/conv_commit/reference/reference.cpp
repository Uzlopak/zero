// What `conv_commit` computes: for each channel c < channels, the last three inputs of the deferred conv run are
// committed into history[c][0..2]: starting from history[c], each of the first step[1] tokens shifts the window and
// appends x[t * channels + c]. With step[1] == 0 the history is unchanged. Bytes past 3 * channels floats are not
// written by the kernel, so they keep their input value.
#include "studio/reference.hpp"
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_conv_commit(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=4 || spec.outputs.size()!=1 || spec.outputs[0]!=args[1])
    return failure("studio: conv_commit takes x, history, step, channels and outputs history");
  const auto x=inputs.find(args[0]), history=inputs.find(args[1]), step=inputs.find(args[2]);
  ZERO_ASSIGN(channels,parse_number<uint32_t>(args[3],"channels"));
  if (x==inputs.end() || history==inputs.end() || step==inputs.end() || step->second.size()<8)
    return failure("studio: conv_commit needs x, history and step as inputs");
  uint32_t tokens;
  std::memcpy(&tokens,step->second.data()+4,4);
  const size_t live=size_t(channels)*3*4, rows=size_t(tokens)*channels*4;
  if (spec.elements!=channels || live>history->second.size() || rows>x->second.size())
    return failure("studio: conv_commit needs elements = channels, history of 3 per channel and x of tokens rows");
  std::vector<char> out=history->second;
  for (uint32_t c=0;c<channels;++c) {
    float past[3];
    std::memcpy(past,history->second.data()+size_t(c)*12,12);
    for (uint32_t t=0;t<tokens;++t) {
      float value;
      std::memcpy(&value,x->second.data()+(size_t(t)*channels+c)*4,4);
      past[0]=past[1];
      past[1]=past[2];
      past[2]=value;
    }
    std::memcpy(out.data()+size_t(c)*12,past,12);
  }
  return out;
}
}
