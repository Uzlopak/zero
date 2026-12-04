#pragma once

#include "gguf.hpp"

namespace zero::model_runner_test {

inline constexpr uint32_t hidden = 64, heads = 6, kv_heads = 2, head_dim = 16;
inline constexpr uint32_t intermediate = 64, experts = 4, top = 2, rank = 8;
inline constexpr uint32_t layers = 24, block_size = 6, loop_start = 6, loop_end = 18;
inline constexpr uint32_t passes = 3, slots = 48, taps = 4, context = 8, window = 3;
inline constexpr uint32_t relative_width = 8, relative_extent = 5, log_floor = 2;
inline constexpr uint32_t vocab = 32, unpadded_vocab = 29;
inline constexpr float epsilon = 1e-6f, qk_clip = 2.4f, relative_clip = 1.3f;
inline constexpr float log_alpha = 0.35f, expert_scale = 1.7f;
inline constexpr float situ_beta = 1.2f, situ_linear_beta = 1.5f, logit_cap = 1.4f;

GgufFile open_fixture(uint32_t positions = context,uint32_t expert_top = top,bool missing_router = false,
                      bool bf16_dense = false,float route_scale = expert_scale,
                      std::string_view extra_scale = {});
GgufFile open_loop_down_fixture();
GgufFile open_integer_fixture(std::string_view key,uint32_t type,uint64_t bits,bool layer_array=false);
GgufFile open_float_fixture(std::string_view key,float value);
std::vector<float> decode_fixture_tensor(const GgufFile& file, const GgufTensor& tensor);

}  // namespace zero::model_runner_test
