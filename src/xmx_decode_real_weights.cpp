#include "xmx_decode_real_weights.hpp"
#include "model_weights.hpp"
#include <algorithm>
#include <cmath>

namespace zero {
Result<XmxDecodeRealWeights> xmx_decode_real_weights(const GgufFile& file,uint32_t layer) {
  ZERO_ASSIGN(config,ModelConfig::create(file));
  if (layer>=config.blocks || config.hidden!=2304 || config.intermediate!=1152 ||
      config.experts!=128 || config.top!=8)
    return failure("real M1 fixture requires an existing H2304/I1152/Top8 layer",ErrorCode::unsupported);
  const std::string prefix="blk."+std::to_string(layer)+".";
  const auto raw=[&](std::string_view suffix,GgufType type,
      std::initializer_list<uint64_t> shape)->Result<std::span<const uint8_t>> {
    const auto name=prefix+std::string(suffix);
    const auto found=std::ranges::find(file.tensors(),name,&GgufTensor::name);
    if (found==file.tensors().end() || found->type!=type || !std::ranges::equal(found->shape,shape))
      return failure("real M1 fixture tensor has unexpected type or shape: "+name,ErrorCode::validation);
    if (found->byte_offset>file.mapped_size() || found->byte_size>file.mapped_size()-found->byte_offset)
      return failure("real M1 fixture tensor exceeds GGUF mapping",ErrorCode::validation);
    return std::span(file.data()+found->byte_offset,found->byte_size);
  };
  ZERO_ASSIGN(weights,raw("ffn_gate_up_exps.weight",GgufType::NVFP4,{2304,2304,128}));
  ZERO_ASSIGN(scales,raw("ffn_gate_up_exps.scale",GgufType::F32,{128}));
  if (weights.size()!=382205952 || scales.size()!=128*sizeof(float) ||
      reinterpret_cast<uintptr_t>(scales.data())%alignof(float))
    return failure("real M1 fixture payload extent or scale alignment is invalid",ErrorCode::validation);
  const std::span<const float> gate_scale(reinterpret_cast<const float*>(scales.data()),128);
  if (!std::ranges::all_of(gate_scale,[](float s){return std::isfinite(s);}))
    return failure("real M1 fixture has nonfinite expert scales",ErrorCode::validation);
  return XmxDecodeRealWeights{128,weights,gate_scale,
      {config.situ_beta,config.situ_linear_beta,config.route_scale}};
}
}
