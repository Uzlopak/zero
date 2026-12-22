// What `dflash2_conv_ze` computes: DFlash 2's grouped dynamic convolution over a block's rows, one side:
//   out[t][c] = sum over k < kernel with k <= t of fma(base[side][k][c] + dynamic[t][side*kernel*groups + k*groups + c/group], x[t-k][c], sum)
// in increasing k, from sum = 0, as the kernel fuses the product into its accumulator. rows = elements / hidden;
// the arguments are x, dynamic, base, out, hidden, kernel, group, side. Bytes of out past rows x hidden stay zero.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_dflash2_conv_ze(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=8 || spec.outputs.size()!=1) return failure("studio: dflash2_conv_ze takes x, dynamic, base, out, hidden, kernel, group, side and outputs out");
  const auto x=inputs.find(args[0]), dynamic=inputs.find(args[1]), base=inputs.find(args[2]);
  ZERO_ASSIGN(hidden,parse_number<uint32_t>(args[4],"hidden"));
  ZERO_ASSIGN(kernel,parse_number<uint32_t>(args[5],"kernel"));
  ZERO_ASSIGN(group,parse_number<uint32_t>(args[6],"group"));
  ZERO_ASSIGN(side,parse_number<uint32_t>(args[7],"side"));
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  if (x==inputs.end() || dynamic==inputs.end() || base==inputs.end()) return failure("studio: dflash2_conv_ze needs x, dynamic and base as inputs");
  if (!hidden || !kernel || !group || hidden%group || side>1 || spec.elements==0 || spec.elements%hidden)
    return failure("studio: dflash2_conv_ze needs hidden a multiple of group, side 0 or 1, and elements = rows * hidden");
  const size_t rows=spec.elements/hidden, groups=hidden/group, width=size_t(2)*kernel*groups;
  const size_t live=rows*hidden;
  if (live*4>size || live*4>x->second.size() || rows*width*4>dynamic->second.size() ||
      size_t(2)*kernel*hidden*4>base->second.size())
    return failure("studio: dflash2_conv_ze buffers are too small for the shape");
  std::vector<char> out(size,0);
  for (size_t t=0;t<rows;++t) {
    for (size_t c=0;c<hidden;++c) {
      float sum=0.f;
      for (size_t k=0;k<kernel && k<=t;++k) {
        float fixed,coefficient,source;
        std::memcpy(&fixed,base->second.data()+((size_t(side)*kernel+k)*hidden+c)*4,4);
        std::memcpy(&coefficient,dynamic->second.data()+(t*width+side*kernel*groups+k*groups+c/group)*4,4);
        std::memcpy(&source,x->second.data()+((t-k)*hidden+c)*4,4);
        sum=std::fma(fixed+coefficient,source,sum);
      }
      std::memcpy(out.data()+(t*hidden+c)*4,&sum,4);
    }
  }
  return out;
}
}
