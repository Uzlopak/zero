#include "q8_head_weights.hpp"
#include "model_weights.hpp"
#include "q8_codec.hpp"
#include <algorithm>
#include <bit>
namespace zero {
Result<Q8HeadWeights> q8_head_weights(const GgufFile& file) {
  ZERO_ASSIGN(config,ModelConfig::create(file));
  const auto found=std::ranges::find(file.tensors(),"output.weight",&GgufTensor::name);
  if (found==file.tensors().end() || found->type!=GgufType::Q8_0 || found->shape.size()!=2 ||
      found->shape[0]!=config.hidden || found->shape[1]<config.vocab || found->shape[1]>1048576)
    return failure("INT8 head experiment requires an aligned Q8_0 output.weight",ErrorCode::unsupported);
  const uint32_t k=config.hidden,n=uint32_t(found->shape[1]);
  ZERO_ASSIGN(row_bytes,q8_row_bytes(k));
  if (found->byte_size!=uint64_t(n)*row_bytes || found->byte_offset>file.mapped_size() ||
      found->byte_size>file.mapped_size()-found->byte_offset)
    return failure("Q8_0 head payload exceeds its declared shape or file",ErrorCode::validation);
  const std::span raw(file.data()+found->byte_offset,size_t(found->byte_size));
  uint64_t identity=14695981039346656037ull;
  const auto byte=[&](uint8_t v){identity=(identity^v)*1099511628211ull;};
  for (uint32_t value:{k,n,config.vocab,std::bit_cast<uint32_t>(config.softcap)})
    for (uint32_t shift=0;shift<32;shift+=8) byte(uint8_t(value>>shift));
  for (uint8_t v:raw) byte(v);
  return Q8HeadWeights{k,n,config.vocab,config.softcap,raw,identity};
}
}
