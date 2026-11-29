#pragma once

#include "gguf.hpp"
#include "non_moe_gpu.hpp"
#include <deque>

namespace zero {
struct ModelConfig {
  uint32_t hidden, blocks, loop_start, loop_end, passes, rank, block_span;
  uint32_t intermediate, experts, top, taps, window, relative, extent, log_floor;
  uint32_t vocab, context;
  float epsilon, qk_clip, rel_clip, log_alpha, situ_beta, situ_linear_beta, route_scale, softcap;

  struct Attention {
    uint32_t heads, kv_heads, dim;
    bool sliding;
  };
  std::vector<Attention> attention;
  explicit ModelConfig(const GgufFile&);
  uint32_t state_slots() const;
};

struct ModelMatrix {
  const Buffer* payload;
  const Buffer* scales;
  uint32_t k, n;
  GgufType type;
};

class ModelWeights {
 public:
  ModelWeights(VkDeviceContext&, const GgufFile&);
  const GgufTensor& tensor(const std::string&) const;
  bool has(const std::string&) const;
  std::span<const uint8_t> raw(const std::string&, GgufType, std::initializer_list<uint64_t>) const;
  std::span<const float> f32(const std::string&, std::initializer_list<uint64_t>) const;
  ModelMatrix matrix(const std::string&, uint32_t k, uint32_t n);
  ModelMatrix qkv(const std::string& prefix, uint32_t k, uint32_t q, uint32_t kv);
 private:
  ModelMatrix upload_q8(std::span<const std::span<const uint8_t>>, uint32_t k, uint32_t n);
  VkDeviceContext& ctx_;
  const GgufFile& file_;
  std::unordered_map<std::string, const GgufTensor*> tensors_;
  std::unordered_map<std::string, ModelMatrix> loaded_;
  std::deque<Buffer> buffers_;
};
}
