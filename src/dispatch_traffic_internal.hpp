#pragma once
#include "dispatch_traffic.hpp"
#include <algorithm>
#include <limits>

namespace zero::traffic_detail {
[[nodiscard]] inline Result<uint64_t> product(std::initializer_list<uint64_t> factors) {
  uint64_t value=1;
  for(auto factor:factors) {
    if(factor && value>UINT64_MAX/factor) return failure("traffic model tensor size overflow");
    value*=factor;
  }
  return value;
}
[[nodiscard]] inline Result<uint64_t> add(uint64_t a,uint64_t b) {
  if(a>UINT64_MAX-b) return failure("traffic model sum overflow");
  return a+b;
}
inline uint64_t groups(uint64_t n,uint64_t tile) { return n/tile+(n%tile!=0); }
inline bool matrix_type(uint32_t type) { return type==0 || type==1 || type==8 || type==30; }
[[nodiscard]] inline Result<uint64_t> weight_bytes(uint64_t k,uint64_t rows,uint32_t type) {
  if(type==8) {
    if(k%32) return failure("Q8 traffic requires K divisible by 32");
    return product({k/32,rows,34}); // 32 INT8 values and one original FP16 scale.
  }
  return product({k,rows,type==0?4u:2u});
}
struct Model {
  const RecordedDispatch& dispatch;
  ModeledTraffic value;
  uint64_t capacity(uint32_t binding) const {
    const auto b=std::ranges::find(dispatch.buffers,binding,&DispatchBufferUse::binding);
    return b==dispatch.buffers.end()?0:b->bytes;
  }
  [[nodiscard]] Status require(uint32_t binding,std::initializer_list<uint64_t> factors) const {
    ZERO_ASSIGN(bytes,product(factors));
    if(capacity(binding)<bytes) return failure(dispatch.shader+" traffic tensor smaller than access shape at binding "+std::to_string(binding));
    return {};
  }
  [[nodiscard]] Status accumulate(uint64_t& total,std::initializer_list<uint64_t> factors) {
    ZERO_ASSIGN(bytes,product(factors)); ZERO_ASSIGN(sum,add(total,bytes)); total=sum; return {};
  }
  [[nodiscard]] Status read(std::initializer_list<uint64_t> factors) { return accumulate(value.bytes_read,factors); }
  [[nodiscard]] Status write(std::initializer_list<uint64_t> factors) { return accumulate(value.bytes_written,factors); }
  [[nodiscard]] Status weights(uint32_t payload,uint32_t scale,uint64_t k,uint64_t rows,uint32_t type) const {
    ZERO_CHECK(require(payload,{k,rows,type==8?1u:type==0?4u:2u}));
    if(type==8) {
      ZERO_ASSIGN(blocks,product({k/32,rows}));
      ZERO_CHECK(require(scale,{groups(blocks,2),4}));
    }
    return {};
  }
  [[nodiscard]] Status projection(uint64_t k,uint64_t rows,uint32_t type,uint64_t copies,
                                 uint64_t computed,uint64_t active,uint64_t input_tile=1) {
    ZERO_ASSIGN(bytes,weight_bytes(k,rows,type));
    ZERO_CHECK(read({copies,bytes}));
    ZERO_CHECK(read({computed,groups(rows,input_tile),k,4}));
    return write({active,rows,4});
  }
};
[[nodiscard]] Result<std::optional<ModeledTraffic>> dense(const RecordedDispatch&,TrafficContext);
[[nodiscard]] Result<std::optional<ModeledTraffic>> attention(const RecordedDispatch&,TrafficContext);
[[nodiscard]] Result<std::optional<ModeledTraffic>> moe(const RecordedDispatch&,TrafficContext);
[[nodiscard]] Result<std::optional<ModeledTraffic>> qwen35(const RecordedDispatch&,TrafficContext);
}
