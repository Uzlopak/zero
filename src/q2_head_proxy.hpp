#pragma once
#include "status.hpp"
#include <span>
#include <vector>

namespace zero {
struct Q2HeadProxy {
  uint32_t k{},n{};
  std::vector<uint32_t> payload,scales;
};
// Approximate draft candidate search only; original Q8 rows remain the rescore oracle.
[[nodiscard]] Result<Q2HeadProxy> make_q2_head_proxy(std::span<const uint8_t> q8,uint32_t k,uint32_t n);
[[nodiscard]] Result<std::vector<float>> score_q2_head(const Q2HeadProxy&,std::span<const float>,
                                                     uint32_t visible,float softcap);
[[nodiscard]] Result<std::vector<uint32_t>> q2_head_candidates(const Q2HeadProxy&,std::span<const float>,
                                                             uint32_t visible,uint32_t budget,float softcap);
}
