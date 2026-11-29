#include "model_weights.hpp"
#include "q8_codec.hpp"

#include <cmath>
#include <cstring>
#include <stdexcept>

namespace zero {
namespace {
void require(bool valid, std::string_view detail) {
  if (!valid) throw std::invalid_argument("Inkling GGUF: " + std::string(detail));
}

uint32_t integer(const GgufMetadata& m) {
  const bool scalar = m.type == 0 || m.type == 1 || m.type == 2 ||
                      m.type == 3 || m.type == 4 || m.type == 5;
  require(scalar && m.integer <= UINT32_MAX, "expected a 32-bit integer");
  return uint32_t(m.integer);
}

uint32_t layer_value(const GgufMetadata& m, size_t i) {
  if (m.type != 9) return integer(m);
  require(i < m.array_size && (m.array_type == 4 || m.array_type == 5), "invalid layer array");
  uint32_t value;
  std::memcpy(&value, m.array_bytes.data() + i * sizeof(value), sizeof(value));
  return value;
}
}

ModelConfig::ModelConfig(const GgufFile& file) {
  const auto& meta = file.metadata();
  require(meta.at("general.architecture").text == "inkling2_loop", "expected inkling2_loop");
  auto entry = [&](std::string_view key) -> const GgufMetadata& {
    return meta.at("inkling2_loop." + std::string(key));
  };
  auto u32 = [&](std::string_view key) { return integer(entry(key)); };
  auto f32 = [&](std::string_view key) {
    const auto& m = entry(key);
    require((m.type == 6 || m.type == 12) && std::isfinite(float(m.real)), key);
    return float(m.real);
  };
  hidden = u32("embedding_length");
  blocks = u32("block_count");
  loop_start = u32("loop.start");
  loop_end = u32("loop.end");
  passes = u32("loop.count");
  rank = u32("loop.gate_rank");
  block_span = u32("attn_res.block_size");
  intermediate = u32("expert_feed_forward_length");
  experts = u32("expert_count");
  top = u32("expert_used_count");
  taps = u32("shortconv.l_cache");
  window = u32("attention.sliding_window");
  relative = u32("attention.relative_length");
  extent = u32("attention.relative_extent");
  log_floor = u32("attention.log_scale_floor");
  epsilon = f32("attention.layer_norm_rms_epsilon");
  qk_clip = f32("attention.qk_clip");
  rel_clip = f32("attention.relative_clip");
  log_alpha = f32("attention.log_scale_alpha");
  situ_beta = f32("activation.situ_beta");
  situ_linear_beta = f32("activation.situ_linear_beta");
  route_scale = f32("expert_weights_scale");
  softcap = f32("final_logit_softcapping");
  const auto vocab_entry = meta.find("inkling2_loop.vocab_size_unpadded");
  vocab = vocab_entry == meta.end() ? u32("vocab_size") : integer(vocab_entry->second);
  context = u32("context_length");
  require(u32("rope.dimension_count") == 0, "rotary positions are unsupported");
  require(hidden && hidden % 64 == 0 && intermediate && intermediate % 64 == 0 &&
          experts && top && top <= experts && rank && vocab && context &&
          taps >= 2 && window && relative && extent && log_floor &&
          epsilon > 0 && qk_clip > 0 && rel_clip > 0 && situ_beta > 0, "unsupported model dimensions");
  const auto& varying = entry("loop.varying");
  require(varying.type == 7 && !varying.boolean && block_span && loop_start && loop_start < loop_end && loop_end <= blocks &&
          passes >= 2 && passes <= 8 && loop_start % block_span == 0 && loop_end % block_span == 0 &&
          blocks % block_span == 0 && blocks / block_span <= 4, "unsupported loop topology");
  const auto& pattern = entry("attention.sliding_window_pattern");
  require(pattern.type == 9 && pattern.array_type == 7 && pattern.array_size == blocks,
          "invalid sliding-window pattern");
  for (uint32_t i = 0; i < blocks; ++i) {
    const bool sliding = pattern.array_bytes[i] != 0;
    const auto heads = layer_value(entry("attention.head_count"),i);
    const auto kv = layer_value(entry("attention.head_count_kv"),i);
    const auto dim = u32(sliding ? "attention.key_length_swa" : "attention.key_length");
    require(heads && kv && heads % kv == 0 && dim && (heads * dim) % 32 == 0, "unsupported attention shape");
    attention.push_back({heads,kv,dim,sliding});
  }
}

uint32_t ModelConfig::state_slots() const {
  return blocks + (passes - 1) * (loop_end - loop_start);
}

ModelWeights::ModelWeights(VkDeviceContext& ctx, const GgufFile& file) : ctx_(ctx), file_(file) {
  for (const auto& t : file.tensors()) tensors_.emplace(t.name,&t);
}

bool ModelWeights::has(const std::string& name) const { return tensors_.contains(name); }

const GgufTensor& ModelWeights::tensor(const std::string& name) const {
  const auto found = tensors_.find(name);
  if (found == tensors_.end()) throw std::runtime_error("Missing Inkling tensor " + name);
  return *found->second;
}

std::span<const uint8_t> ModelWeights::raw(const std::string& name, GgufType type,
                                          std::initializer_list<uint64_t> shape) const {
  const auto& t = tensor(name);
  require(t.type == type && std::ranges::equal(t.shape,shape), "invalid tensor " + name);
  return {file_.data() + t.byte_offset,t.byte_size};
}

std::span<const float> ModelWeights::f32(const std::string& name,
                                        std::initializer_list<uint64_t> shape) const {
  const auto bytes = raw(name,GgufType::F32,shape);
  return {reinterpret_cast<const float*>(bytes.data()),bytes.size() / sizeof(float)};
}

ModelMatrix ModelWeights::upload_q8(std::span<const std::span<const uint8_t>> matrices,
                                    uint32_t k, uint32_t n) {
  const size_t blocks = size_t(n) * (k / 32);
  buffers_.push_back(kernel_buffer(ctx_,blocks * 32));
  const auto& payload = buffers_.back();
  buffers_.push_back(kernel_buffer(ctx_,(blocks + 1) / 2 * sizeof(uint32_t)));
  const auto& scales = buffers_.back();
  scales.data<uint32_t>()[scales.size() / 4 - 1] = 0;
  size_t out = 0;
  for (auto matrix : matrices) {
    for (size_t i = 0; i < matrix.size(); i += 34, ++out) {
      std::memcpy(payload.data<uint8_t>() + 32 * out,matrix.data() + i + 2,32);
      std::memcpy(scales.data<uint8_t>() + 2 * out,matrix.data() + i,2);
    }
  }
  return {&payload,&scales,k,n,GgufType::Q8_0};
}

ModelMatrix ModelWeights::matrix(const std::string& name, uint32_t k, uint32_t n) {
  if (const auto it = loaded_.find(name); it != loaded_.end()) {
    require(it->second.k == k && it->second.n == n, "inconsistent tensor use " + name);
    return it->second;
  }
  const auto& t = tensor(name);
  require(k && n && ((t.shape.size() == 1 && t.shape[0] == k && n == 1) ||
          (t.shape.size() == 2 && t.shape[0] == k && t.shape[1] == n)), "invalid matrix " + name);
  const std::span<const uint8_t> bytes{file_.data() + t.byte_offset,t.byte_size};
  ModelMatrix w{};
  if (t.type == GgufType::Q8_0) {
    require(bytes.size() == q8_row_bytes(k) * n,"invalid Q8_0 matrix " + name);
    w = upload_q8(std::array{bytes},k,n);
  } else {
    require(t.type == GgufType::F32 || t.type == GgufType::BF16 || t.type == GgufType::F16,
            "unsupported matrix " + name);
    buffers_.push_back(kernel_buffer(ctx_,(bytes.size() + 3) & ~size_t(3)));
    auto& out = buffers_.back();
    std::memcpy(out.mapped(),bytes.data(),bytes.size());
    std::memset(out.data<uint8_t>() + bytes.size(),0,out.size() - bytes.size());
    w = {&out,&out,k,n,t.type};
  }
  return loaded_.emplace(name,w).first->second;
}

ModelMatrix ModelWeights::qkv(const std::string& prefix, uint32_t k, uint32_t q, uint32_t kv) {
  if (const auto cached = loaded_.find(prefix + "qkv"); cached != loaded_.end()) return cached->second;
  const std::array matrices{raw(prefix + "attn_q.weight",GgufType::Q8_0,{k,q}),
                            raw(prefix + "attn_k.weight",GgufType::Q8_0,{k,kv}),
                            raw(prefix + "attn_v.weight",GgufType::Q8_0,{k,kv})};
  return loaded_.emplace(prefix + "qkv",upload_q8(matrices,k,q+2*kv)).first->second;
}
}
