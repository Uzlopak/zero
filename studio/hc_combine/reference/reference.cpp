// What `hc_combine` computes: residual[t][s][c] = fma(block[t][c], 2 / (1 + exp(-inject[t * stride + s])),
// residual[t][s][c]) for the tokens t and streams s that elements covers, with width channels each. The kernel
// fuses the multiply and the add into one rounding (its mad), and the weight is 2 / (1 + exp(-x)) as written in the
// .cl. Bytes the kernel does not write keep their input value, so the residual buffer's tail is copied through.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_hc_combine(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=6 || spec.outputs.size()!=1)
    return failure("studio: hc_combine takes residual, block, inject, width, streams, stride and outputs residual");
  const auto residual=inputs.find(args[0]), block=inputs.find(args[1]), inject=inputs.find(args[2]);
  if (residual==inputs.end() || block==inputs.end() || inject==inputs.end())
    return failure("studio: hc_combine needs residual, block and inject as inputs");
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[3],"width"));
  ZERO_ASSIGN(streams,parse_number<uint32_t>(args[4],"streams"));
  ZERO_ASSIGN(stride,parse_number<uint32_t>(args[5],"stride"));
  if (!width || !streams || spec.elements==0 || spec.elements%(size_t(width)*streams))
    return failure("studio: hc_combine needs elements = tokens * streams * width");
  const size_t tokens=spec.elements/(size_t(width)*streams);
  const size_t need_residual=spec.elements*4;
  const size_t need_block=tokens*width*4;
  const size_t need_inject=((tokens-1)*size_t(stride)+streams)*4;
  if (need_residual>residual->second.size() || need_block>block->second.size() || need_inject>inject->second.size())
    return failure("studio: hc_combine inputs are smaller than elements, width, streams and stride need");
  std::vector<char> out(residual->second);
  for (size_t t=0;t<tokens;++t) {
    for (size_t s=0;s<streams;++s) {
      float x;
      std::memcpy(&x,inject->second.data()+(t*stride+s)*4,4);
      const float weight=2.f/(1.f+std::exp(-x));
      for (size_t c=0;c<width;++c) {
        const size_t row=(t*streams+s)*width+c;
        float r,b;
        std::memcpy(&r,out.data()+row*4,4);
        std::memcpy(&b,block->second.data()+(t*width+c)*4,4);
        const float y=std::fma(b,weight,r);
        std::memcpy(out.data()+row*4,&y,4);
      }
    }
  }
  return out;
}
}
