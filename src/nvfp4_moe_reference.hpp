#pragma once

#include "status.hpp"

#include <cstdint>
#include <vector>

namespace zero {

// The fixture uses the real NVFP4 block geometry while keeping the tensor
// dimensions small enough for a fast CPU TDD test.  Production Inkling tensors
// use the same layouts with hidden=2304, intermediate=1152, experts=128,
// and top_k=8.
struct Nvfp4MoeShape {
  uint32_t hidden = 128;
  uint32_t intermediate = 64;
  uint32_t experts = 8;
  uint32_t top_k = 2;
};

struct Nvfp4MoeFixture {
  Nvfp4MoeShape shape{};
  uint32_t batch = 1;

  // Row-major [batch][hidden], [hidden], and [expert][hidden].
  std::vector<float> input;
  std::vector<float> norm_weight;
  std::vector<float> router_weight;

  // Raw GGUF-compatible NVFP4 bytes.  gate_up is [expert][2*I][H], with
  // gate row r at r and Up row r at I+r.  down is [expert][H][I].
  std::vector<uint8_t> gate_up;
  std::vector<uint8_t> down;

  // Flattened [batch][top_k], in descending logit order.  Weights are the
  // selected probabilities from the all-expert softmax; they are not renormed.
  std::vector<uint32_t> routed_experts;
  std::vector<float> route_weights;
};

[[nodiscard]] Result<Nvfp4MoeFixture> make_nvfp4_moe_fixture(uint32_t batch,
                                       Nvfp4MoeShape shape = {});

uint32_t nvfp4_block_count(uint32_t values);
[[nodiscard]] Result<uint64_t> nvfp4_gate_up_byte_offset(const Nvfp4MoeShape& shape,
                                   uint32_t expert, uint32_t row,
                                   uint32_t block);
[[nodiscard]] Result<uint64_t> nvfp4_down_byte_offset(const Nvfp4MoeShape& shape,
                                uint32_t expert, uint32_t row,
                                uint32_t block);

// Computes RMSNorm, router logits, stable Top-K, all-expert softmax, fused
// Gate/Up SwiGLU, and weighted Down accumulation in FP32.
[[nodiscard]] Status nvfp4_moe_reference(const Nvfp4MoeFixture& fixture,
                         std::vector<float>& output);

float nvfp4_max_abs_error(const std::vector<float>& actual,
                          const std::vector<float>& expected);
uint32_t nvfp4_distinct_experts(const Nvfp4MoeFixture& fixture);

// Recomputes routing from input so tests can compare stored route metadata
// against the reference rather than trusting fixture construction state.
[[nodiscard]] Status nvfp4_route_reference(const Nvfp4MoeFixture& fixture,
                           std::vector<uint32_t>& experts,
                           std::vector<float>& weights);

bool nvfp4_moe_reference_tests();

}  // namespace zero
