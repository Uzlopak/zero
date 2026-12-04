#include "model_weights.hpp"
#include "model_weight_scales.hpp"
#include "startup_trace.hpp"
#include "q8_codec.hpp"

#include <cmath>
#include <cstring>
#include <limits>

namespace zero {
namespace {
Status require(bool valid, std::string_view detail) {
  if (!valid) return failure("Inkling GGUF: " + std::string(detail));
  return {};
}

Result<uint32_t> integer(const GgufMetadata& m) {
  const bool scalar = m.type == 0 || m.type == 1 || m.type == 2 ||
                      m.type == 3 || m.type == 4 || m.type == 5;
  ZERO_CHECK(require(scalar, "expected a 32-bit integer"));
  if (m.type == 1 || m.type == 3 || m.type == 5) {
    ZERO_CHECK(require(m.signed_integer >= 0, "negative integer metadata value"));
    ZERO_CHECK(require(m.signed_integer <= int64_t(UINT32_MAX), "expected a 32-bit integer"));
    return uint32_t(m.signed_integer);
  }
  ZERO_CHECK(require(m.integer <= UINT32_MAX, "expected a 32-bit integer"));
  return uint32_t(m.integer);
}

Result<uint32_t> layer_value(const GgufMetadata& m, size_t i) {
  if (m.type != 9) return integer(m);
  ZERO_CHECK(require(i < m.array_size && (m.array_type == 4 || m.array_type == 5) &&
                     i < m.array_bytes.size()/sizeof(uint32_t), "invalid layer array"));
  if (m.array_type == 5) {
    int32_t value;
    std::memcpy(&value, m.array_bytes.data() + i * sizeof(value), sizeof(value));
    ZERO_CHECK(require(value >= 0, "negative layer-array value"));
    return uint32_t(value);
  }
  uint32_t value;
  std::memcpy(&value, m.array_bytes.data() + i * sizeof(value), sizeof(value));
  return value;
}
}

Result<ModelConfig> ModelConfig::create(const GgufFile& file) {
  StartupScope startup("Validate model configuration");
  ModelConfig config{};
  ZERO_CHECK(config.initialize(file));
  ZERO_CHECK(validate_model_projection_scales(file));
  return config;
}

Status ModelConfig::initialize(const GgufFile& file) {
  const auto& meta = file.metadata();
  const auto architecture = meta.find("general.architecture");
  ZERO_CHECK(require(architecture != meta.end() && architecture->second.text == "inkling2_loop",
                     "expected inkling2_loop"));
  auto entry = [&](std::string_view key) -> Result<const GgufMetadata*> {
    const auto name = "inkling2_loop." + std::string(key);
    const auto found = meta.find(name);
    if (found == meta.end()) return failure("Inkling GGUF: missing metadata " + name);
    return &found->second;
  };
  auto u32 = [&](std::string_view key) -> Result<uint32_t> {
    ZERO_ASSIGN(m, entry(key));
    return integer(*m);
  };
  auto f32 = [&](std::string_view key) -> Result<float> {
    ZERO_ASSIGN(m, entry(key));
    ZERO_CHECK(require((m->type == 6 || m->type == 12) && std::isfinite(float(m->real)), key));
    return float(m->real);
  };
  ZERO_ASSIGN(value_hidden, u32("embedding_length")); hidden = value_hidden;
  ZERO_ASSIGN(value_blocks, u32("block_count")); blocks = value_blocks;
  ZERO_ASSIGN(value_loop_start, u32("loop.start")); loop_start = value_loop_start;
  ZERO_ASSIGN(value_loop_end, u32("loop.end")); loop_end = value_loop_end;
  ZERO_ASSIGN(value_passes, u32("loop.count")); passes = value_passes;
  ZERO_ASSIGN(value_rank, u32("loop.gate_rank")); rank = value_rank;
  ZERO_ASSIGN(value_block_span, u32("attn_res.block_size")); block_span = value_block_span;
  ZERO_ASSIGN(value_intermediate, u32("expert_feed_forward_length")); intermediate = value_intermediate;
  ZERO_ASSIGN(value_experts, u32("expert_count")); experts = value_experts;
  ZERO_ASSIGN(value_top, u32("expert_used_count")); top = value_top;
  ZERO_ASSIGN(value_taps, u32("shortconv.l_cache")); taps = value_taps;
  ZERO_ASSIGN(value_window, u32("attention.sliding_window")); window = value_window;
  ZERO_ASSIGN(value_relative, u32("attention.relative_length")); relative = value_relative;
  ZERO_ASSIGN(value_extent, u32("attention.relative_extent")); extent = value_extent;
  ZERO_ASSIGN(value_log_floor, u32("attention.log_scale_floor")); log_floor = value_log_floor;
  ZERO_ASSIGN(value_epsilon, f32("attention.layer_norm_rms_epsilon")); epsilon = value_epsilon;
  ZERO_ASSIGN(value_qk_clip, f32("attention.qk_clip")); qk_clip = value_qk_clip;
  ZERO_ASSIGN(value_rel_clip, f32("attention.relative_clip")); rel_clip = value_rel_clip;
  ZERO_ASSIGN(value_log_alpha, f32("attention.log_scale_alpha")); log_alpha = value_log_alpha;
  ZERO_CHECK(require(log_alpha>=0.f,"attention.log_scale_alpha must be nonnegative"));
  ZERO_ASSIGN(value_situ_beta, f32("activation.situ_beta")); situ_beta = value_situ_beta;
  ZERO_ASSIGN(value_situ_linear_beta, f32("activation.situ_linear_beta")); situ_linear_beta = value_situ_linear_beta;
  ZERO_ASSIGN(value_route_scale, f32("expert_weights_scale"));
  route_scale = value_route_scale==0.f?1.f:value_route_scale;
  ZERO_ASSIGN(value_softcap, f32("final_logit_softcapping")); softcap = value_softcap;
  const auto vocab_entry = meta.find("inkling2_loop.vocab_size_unpadded");
  ZERO_ASSIGN(vocab_value, vocab_entry == meta.end() ? u32("vocab_size") : integer(vocab_entry->second));
  vocab = vocab_value;
  ZERO_ASSIGN(context_value, u32("context_length")); context = context_value;
  ZERO_ASSIGN(rope, u32("rope.dimension_count"));
  ZERO_CHECK(require(rope == 0, "rotary positions are unsupported"));
  ZERO_CHECK(require(hidden && hidden % 64 == 0 && intermediate && intermediate % 64 == 0 &&
          experts && top && top <= experts && rank && vocab && context &&
          taps >= 2 && window && relative && extent && log_floor &&
          epsilon > 0 && qk_clip > 0 && rel_clip > 0 && situ_beta > 0, "unsupported model dimensions"));
  ZERO_ASSIGN(varying, entry("loop.varying"));
  ZERO_CHECK(require(varying->type == 7 && !varying->boolean && block_span && loop_start && loop_start < loop_end && loop_end <= blocks &&
          passes >= 2 && passes <= 8 && loop_start % block_span == 0 && loop_end % block_span == 0 &&
          blocks % block_span == 0 && blocks / block_span <= 4, "unsupported loop topology"));
  ZERO_CHECK(require(uint64_t(blocks) + uint64_t(passes-1)*(loop_end-loop_start) <= UINT32_MAX,
                     "state slot count exceeds 32-bit indices"));
  ZERO_ASSIGN(pattern, entry("attention.sliding_window_pattern"));
  ZERO_CHECK(require(pattern->type == 9 && pattern->array_type == 7 && pattern->array_size == blocks &&
                     pattern->array_bytes.size() >= blocks, "invalid sliding-window pattern"));
  ZERO_ASSIGN(head_count, entry("attention.head_count"));
  ZERO_ASSIGN(kv_count, entry("attention.head_count_kv"));
  for (uint32_t i = 0; i < blocks; ++i) {
    const bool sliding = pattern->array_bytes[i] != 0;
    ZERO_ASSIGN(heads, layer_value(*head_count,i));
    ZERO_ASSIGN(kv, layer_value(*kv_count,i));
    ZERO_ASSIGN(dim, u32(sliding ? "attention.key_length_swa" : "attention.key_length"));
    ZERO_ASSIGN(value_dim,u32(sliding ? "attention.value_length_swa" : "attention.value_length"));
    ZERO_CHECK(require(dim==value_dim,"attention key/value head widths must match"));
    ZERO_CHECK(require(heads && kv && heads % kv == 0 && dim && uint64_t(heads)*dim <= UINT32_MAX &&
                       (uint64_t(heads)*dim) % 32 == 0, "unsupported attention shape"));
    attention.push_back({heads,kv,dim,sliding});
  }
  return {};
}

uint32_t ModelConfig::state_slots() const {
  return blocks + (passes - 1) * (loop_end - loop_start);
}

Result<ModelWeights> ModelWeights::create(VkDeviceContext& ctx, const GgufFile& file) {
  StartupScope startup("Index borrowed model tensor views");
  ZERO_CHECK(validate_model_projection_scales(file));
  ModelWeights weights(ctx,file);
  ZERO_ASSIGN(repack,WeightRepack::create(ctx,file));
  weights.repack_=std::move(repack);
  for (const auto& t : file.tensors()) {
    if (!weights.tensors_.emplace(t.name,&t).second)
      return failure("Inkling GGUF: duplicate tensor " + t.name);
  }
  ZERO_CHECK(weights.prepare_dense());
  return weights;
}

bool ModelWeights::has(const std::string& name) const { return tensors_.contains(name); }

Result<const GgufTensor*> ModelWeights::tensor(const std::string& name) const {
  const auto found = tensors_.find(name);
  if (found == tensors_.end()) return failure("Missing Inkling tensor " + name);
  const auto* t = found->second;
  if (!file_.data() || t->byte_offset > file_.mapped_size() ||
      t->byte_size > file_.mapped_size()-t->byte_offset)
    return failure("Inkling GGUF: tensor outside mapping " + name);
  return t;
}

Result<std::span<const uint8_t>> ModelWeights::raw(const std::string& name, GgufType type,
                                          std::initializer_list<uint64_t> shape) const {
  ZERO_ASSIGN(t, tensor(name));
  ZERO_CHECK(require(t->type == type && std::ranges::equal(t->shape,shape), "invalid tensor " + name));
  return std::span<const uint8_t>{file_.data() + t->byte_offset,t->byte_size};
}

Result<std::span<const float>> ModelWeights::f32(const std::string& name,
                                        std::initializer_list<uint64_t> shape) const {
  ZERO_ASSIGN(bytes, raw(name,GgufType::F32,shape));
  ZERO_CHECK(require(bytes.size()%sizeof(float) == 0 &&
      reinterpret_cast<uintptr_t>(bytes.data())%alignof(float) == 0, "unaligned F32 tensor " + name));
  return std::span<const float>{reinterpret_cast<const float*>(bytes.data()),bytes.size() / sizeof(float)};
}

Result<ModelMatrix> ModelWeights::upload_q8(std::span<const std::span<const uint8_t>> matrices,
                                    uint32_t k, uint32_t n, bool cpu_readable) {
  StartupScope startup("Split Q8_0 payload and FP16 scales");
  ZERO_ASSIGN(row_bytes, q8_row_bytes(k));
  ZERO_CHECK(require(n && row_bytes <= SIZE_MAX/n, "invalid Q8_0 matrix size"));
  size_t total = 0;
  for (auto matrix : matrices) {
    ZERO_CHECK(require(matrix.size()%34 == 0 && matrix.size() <= row_bytes*n-total,
                       "invalid Q8_0 matrix payload"));
    total += matrix.size();
  }
  ZERO_CHECK(require(total == row_bytes*n, "incomplete Q8_0 matrix payload"));
  if (!repack_) {
    ZERO_ASSIGN(repack,WeightRepack::create(ctx_,file_));
    repack_=std::move(repack);
  }
  startup.add({.source_bytes=total,.prepared_bytes=uint64_t(k)*n+((uint64_t(k)*n/32+1)/2)*4});
  const size_t blocks = size_t(n) * (k / 32);
  // Keep both allocations local until success so an error releases them together.
  const auto allocate=[&](size_t bytes) {
    return cpu_readable ? kernel_buffer(ctx_,bytes) :
        Buffer::device_local(ctx_,bytes,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT);
  };
  ZERO_ASSIGN(payload_buffer, allocate(blocks * 32));
  ZERO_ASSIGN(scale_buffer, allocate((blocks + 1) / 2 * sizeof(uint32_t)));
  size_t out = 0;
  for (auto matrix : matrices) {
    if (matrix.empty()) continue;
    if (batching_dense_) ZERO_CHECK(repack_->queue_split(matrix,payload_buffer,scale_buffer,out,blocks));
    else ZERO_CHECK(repack_->split(matrix,payload_buffer,scale_buffer,out,blocks));
    out+=matrix.size()/34;
  }
  buffers_.push_back(std::move(payload_buffer));
  const auto& payload = buffers_.back();
  buffers_.push_back(std::move(scale_buffer));
  return ModelMatrix{&payload,&buffers_.back(),k,n,GgufType::Q8_0};
}

Result<ModelMatrix> ModelWeights::matrix(const std::string& name, uint32_t k, uint32_t n) {
  if (const auto it = loaded_.find(name); it != loaded_.end()) {
    StartupScope cached("Reuse cached dense matrices"); cached.add({.cache_hits=1});
    ZERO_CHECK(require(it->second.k == k && it->second.n == n, "inconsistent tensor use " + name));
    return it->second;
  }
  ZERO_ASSIGN(t, tensor(name));
  StartupScope startup(std::string("Prepare dense ")+gguf_type_name(t->type)+" matrices");
  ZERO_CHECK(require(k && n && ((t->shape.size() == 1 && t->shape[0] == k && n == 1) ||
          (t->shape.size() == 2 && t->shape[0] == k && t->shape[1] == n)), "invalid matrix " + name));
  const std::span<const uint8_t> bytes{file_.data() + t->byte_offset,t->byte_size};
  ModelMatrix w{};
  if (t->type == GgufType::Q8_0) {
    // Graph construction packs these auxiliary matrices on the host. Their
    // small outputs retain a coherent mapping; all other Q8 weights stay unmapped.
    const bool cpu_readable=dense_host_readable(name);
    ZERO_ASSIGN(uploaded, upload_q8(std::array{bytes},k,n,cpu_readable));
    w = uploaded;
    if (name=="output.weight") w.q8_scales_finite=q8_scales_are_finite(bytes);
  } else {
    ZERO_CHECK(require(t->type == GgufType::F32 || t->type == GgufType::BF16 || t->type == GgufType::F16,
            "unsupported matrix " + name));
    const size_t element_bytes = t->type == GgufType::F32 ? 4 : 2;
    ZERO_CHECK(require(uint64_t(k)*n <= SIZE_MAX/element_bytes &&
                       bytes.size() == size_t(k)*n*element_bytes && bytes.size() <= SIZE_MAX-3,
                       "invalid matrix payload " + name));
    ZERO_ASSIGN(buffer, kernel_buffer(ctx_,(bytes.size() + 3) & ~size_t(3)));
    std::memcpy(buffer.mapped(),bytes.data(),bytes.size());
    std::memset(buffer.data<uint8_t>() + bytes.size(),0,buffer.size() - bytes.size());
    startup.add({.source_bytes=bytes.size(),.prepared_bytes=buffer.size()});
    buffers_.push_back(std::move(buffer));
    const auto& out = buffers_.back();
    w = {&out,&out,k,n,t->type};
  }
  return loaded_.emplace(name,w).first->second;
}

Result<ModelMatrix> ModelWeights::qkv(const std::string& prefix, uint32_t k, uint32_t q, uint32_t kv) {
  ZERO_CHECK(require(k && q && kv && uint64_t(q)+2ull*kv <= UINT32_MAX, "invalid QKV dimensions"));
  if (const auto cached = loaded_.find(prefix + "qkv"); cached != loaded_.end()) {
    StartupScope reused("Reuse cached QKV matrices"); reused.add({.cache_hits=1});
    ZERO_CHECK(require(cached->second.k == k && cached->second.n == q+2*kv,
                       "inconsistent QKV tensor use " + prefix));
    return cached->second;
  }
  ZERO_ASSIGN(query, tensor(prefix + "attn_q.weight"));
  const auto type = query->type;
  ZERO_CHECK(require(type == GgufType::Q8_0 || type == GgufType::BF16,
                     "QKV requires matching Q8_0 or BF16 matrices " + prefix));
  ZERO_ASSIGN(q_raw, raw(prefix + "attn_q.weight",type,{k,q}));
  ZERO_ASSIGN(k_raw, raw(prefix + "attn_k.weight",type,{k,kv}));
  ZERO_ASSIGN(v_raw, raw(prefix + "attn_v.weight",type,{k,kv}));
  if (type == GgufType::BF16) {
    StartupScope startup("Pack BF16 QKV matrices");
    const uint64_t count = uint64_t(k)*(q+2*kv);
    ZERO_CHECK(require(count <= SIZE_MAX/2 && q_raw.size()+k_raw.size()+v_raw.size() == count*2,
                       "invalid BF16 QKV payload " + prefix));
    ZERO_ASSIGN(buffer, kernel_buffer(ctx_,size_t(count)*2));
    size_t offset = 0;
    for (const auto bytes : {q_raw,k_raw,v_raw}) {
      std::memcpy(buffer.data<uint8_t>()+offset,bytes.data(),bytes.size());
      offset += bytes.size();
    }
    startup.add({.source_bytes=offset,.prepared_bytes=offset});
    buffers_.push_back(std::move(buffer));
    const auto* payload = &buffers_.back();
    return loaded_.emplace(prefix+"qkv",ModelMatrix{payload,payload,k,q+2*kv,type}).first->second;
  }
  ZERO_ASSIGN(uploaded, upload_q8(std::array{q_raw,k_raw,v_raw},k,q+2*kv));
  return loaded_.emplace(prefix + "qkv",uploaded).first->second;
}
}
