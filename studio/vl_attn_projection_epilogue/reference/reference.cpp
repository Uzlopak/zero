// What `vl_attn_projection_epilogue` computes: values is updated in place, values[i] = values[i] + bias[i % 1152],
// plus residual[i] when mode is 2, for i < count. Mode 0 is never launched; the other bytes of values keep their input.
#include "studio/reference.hpp"
#include <cstring>

namespace zero {
Result<std::vector<char>> studio_reference_vl_attn_projection_epilogue(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=5 || spec.outputs.size()!=1 || spec.outputs[0]!=args[0])
    return failure("studio: vl_attn_projection_epilogue takes values, bias, residual, count, mode and outputs values");
  const auto values=inputs.find(args[0]), bias=inputs.find(args[1]), residual=inputs.find(args[2]);
  ZERO_ASSIGN(count,parse_number<uint32_t>(args[3],"count"));
  ZERO_ASSIGN(mode,parse_number<uint32_t>(args[4],"mode"));
  if (values==inputs.end() || bias==inputs.end() || residual==inputs.end())
    return failure("studio: vl_attn_projection_epilogue needs values, bias and residual as inputs");
  if (mode!=1 && mode!=2) return failure("studio: vl_attn_projection_epilogue mode is 1 or 2");
  if (spec.elements!=count) return failure("studio: vl_attn_projection_epilogue needs elements = count");
  const size_t need=size_t(count)*4;
  if (need>values->second.size() || need>residual->second.size() || bias->second.size()<1152*4)
    return failure("studio: vl_attn_projection_epilogue: count exceeds values or residual, or bias is short");
  std::vector<char> out=values->second;
  for (size_t i=0;i<count;++i) {
    float value,b,r=0.f;
    std::memcpy(&value,values->second.data()+i*4,4);
    std::memcpy(&b,bias->second.data()+(i%1152)*4,4);
    value=value+b;
    if (mode==2) {
      std::memcpy(&r,residual->second.data()+i*4,4);
      value=value+r;
    }
    std::memcpy(out.data()+i*4,&value,4);
  }
  return out;
}
}
