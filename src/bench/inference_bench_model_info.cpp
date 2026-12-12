#include "bench/inference_bench.hpp"
#include "format/gguf.hpp"
#include <map>
#include <set>

namespace zero {
Result<InferenceBenchModelInfo> inference_bench_model_info(std::span<const GgufTensor> tensors) {
  if (tensors.empty()) return failure("cannot describe a model without tensors");
  InferenceBenchModelInfo info;
  std::map<std::string,uint64_t> formats;
  std::set<std::string> quantized;
  for (const auto& tensor:tensors) {
    if (tensor.shape.empty()) return failure("model tensor has no dimensions");
    uint64_t elements=1;
    for (const auto dimension:tensor.shape) {
      if (!dimension || elements>UINT64_MAX/dimension) return failure("model parameter count overflow or empty dimension");
      elements*=dimension;
    }
    if (elements>UINT64_MAX-info.n_params || tensor.byte_size>UINT64_MAX-info.size_bytes)
      return failure("model size or parameter count overflow");
    info.n_params+=elements;
    info.size_bytes+=tensor.byte_size;
    const std::string format=gguf_type_name(tensor.type);
    ++formats[format];
    if (tensor.type!=GgufType::F32 && tensor.type!=GgufType::F16 && tensor.type!=GgufType::BF16)
      quantized.insert(format);
  }
  for (const auto& [format,count]:formats) {
    if (!info.quantization.empty()) info.quantization+=", ";
    info.quantization+=format+"="+std::to_string(count);
  }
  if (quantized.empty()) for (const auto& [format,count]:formats) quantized.insert(format);
  for (const auto& format:quantized) {
    if (!info.type_label.empty()) info.type_label+='/';
    info.type_label+=format;
  }
  return info;
}
}
