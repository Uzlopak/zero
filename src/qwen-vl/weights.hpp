#pragma once
#include "format/gguf.hpp"
#include "format/read_ahead.hpp"
#include "qwen-vl/config.hpp"
#include <span>
#include <string>
#include <vector>

namespace zero::vl {
struct WeightSpan {
  std::string name;
  GgufType type;
  std::vector<uint64_t> shape;
  uint64_t file_offset, bytes;
};
struct WeightPlan {
  size_t staging_bytes;
  uint64_t total_bytes;
  std::vector<WeightSpan> tensors;
};
struct ValidatedWeights {
  ProjectorConfig config;
  WeightPlan plan;
};

// Owns tensor metadata; payload is read from the open GGUF in bounded chunks.
[[nodiscard]] Result<WeightPlan> plan_weight_spans(std::span<const GgufTensor>, uint64_t file_bytes,
                                                  size_t staging_bytes);
[[nodiscard]] Result<ValidatedWeights> plan_deepstack_weights(const GgufFile&, size_t staging_bytes);
[[nodiscard]] Result<ValidatedWeights> plan_projector_weights(const GgufFile&, const DecoderVisionConfig&,
                                                               size_t staging_bytes);
[[nodiscard]] Result<ValidatedWeights> plan_projector_weights(const GgufFile&, const GgufFile&,
                                                               const Qwen4Config&, const Tokenizer&,
                                                               size_t staging_bytes);
}

#include "ze/arena.hpp"
#include <unordered_map>

namespace zero::vl {
// Borrows the context. The caller serializes access to its immediate copy list,
// and keeps the context alive until all consumers and submissions have finished.
class ProjectorWeights {
 public:
  [[nodiscard]] static Result<ProjectorWeights> load(ZeContext&, const GgufFile&,
                                                      const DecoderVisionConfig&, size_t staging_bytes);
  [[nodiscard]] static Result<ProjectorWeights> load(ZeContext&, const GgufFile&, const GgufFile&,
                                                      const Qwen4Config&, const Tokenizer&, size_t staging_bytes);
  // A projector with DeepStack, for the image model (validate_deepstack_projector). Its tensors are read
  // through `from` when one is given, and by GgufFile::read_into otherwise.
  [[nodiscard]] static Result<ProjectorWeights> load_deepstack(ZeContext&, const GgufFile&, size_t staging_bytes,
                                                               TensorReader* from=nullptr);
  ProjectorWeights(ProjectorWeights&&) noexcept = default;
  ProjectorWeights& operator=(ProjectorWeights&&) = delete;
  ProjectorWeights(const ProjectorWeights&) = delete;
  ProjectorWeights& operator=(const ProjectorWeights&) = delete;
  const ZeBuffer* find(std::string_view name) const;
  const ProjectorConfig& config() const { return config_; }
  size_t count() const { return tensors_.size(); }
  uint64_t payload_bytes() const { return payload_bytes_; }
  size_t staging_bytes() const { return staging_bytes_; }
  size_t reserved_bytes() const { return arena_.reserved(); }
 private:
  [[nodiscard]] static Result<ProjectorWeights> upload(ZeContext&, const GgufFile&, ValidatedWeights,
                                                       TensorReader* from=nullptr);
  ProjectorWeights(ProjectorConfig config, ZeArena arena, uint64_t payload, size_t staging)
      : config_(std::move(config)), arena_(std::move(arena)), payload_bytes_(payload), staging_bytes_(staging) {}
  ProjectorConfig config_;
  ZeArena arena_;  // Outlives the non-owning tensor views.
  std::unordered_map<std::string, ZeBuffer> tensors_;
  uint64_t payload_bytes_;
  size_t staging_bytes_;
};
}
