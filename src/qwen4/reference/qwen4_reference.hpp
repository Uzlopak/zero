#pragma once
#include "qwen4/model/qwen4_engram.hpp"
#include <span>
#include <string>
#include <unordered_map>
#include <vector>

namespace zero {
// One-sequence FP32 CPU model of Qwen4's trunk, for checking the GPU kernels.
// The GGUF and the engram are borrowed and must outlive it. Attention layers select
// with the QSA indexer (qwen4_qsa.hpp) once a token sees more than indexer_top_k / pool blocks.
class Qwen4Reference {
 public:
  [[nodiscard]] static Result<Qwen4Reference> create(const GgufFile&, const Qwen4Engram&);
  // Advances one position. Logits borrow the model until the next call and are
  // empty when not requested. A failure leaves the sequence unusable.
  [[nodiscard]] Result<std::span<const float>> forward(uint32_t token, bool logits=true);
  // The [streams][width] residual after `layer` at the last position.
  std::span<const float> residual(uint32_t layer) const { return residuals_[layer]; }
  // The MTP block (blk.<layers>, nextn) at draft position p: from token p and the trunk's wide residual
  // after position p - 1 (residual(layers - 1) after that forward), the logits of token p + 1. `carry`,
  // when given, receives the block's wide residual, the input of a chained step. The block keeps its own
  // attention cache, one entry per call; reset() clears it. Logits borrow the model until the next call.
  [[nodiscard]] Result<std::span<const float>> draft(uint32_t token, std::span<const float> residual,
                                                     std::vector<float>* carry=nullptr);
  const Qwen4Config& config() const { return c_; }
  // Tests only: keep `top_k` positions' worth of blocks instead of the model's indexer_top_k (a positive multiple
  // of the pool), so selection starts after a short prompt. Call before the first token.
  [[nodiscard]] Status limit_qsa(uint32_t top_k);
  // Checks only: keep keys and values as the NVFP4 cache does (qwen4_kv_nvfp4.hpp), rounded to BF16 and stored
  // as E2M1 codes with E4M3 scales, instead of FP32; the indexer's pooled keys and queries as unscaled E4M3.
  // Call before the first token.
  [[nodiscard]] Status store_nvfp4();
  // Checks only: keep each layer's attention block input (the hyper-connection read's mixed rows, hidden floats) at
  // the last position; layer l+1's is the DFlash 2 tap of layer l. Call before the first token.
  void keep_attention_inputs() { keep_inputs_=true; attention_inputs_.assign(c_.layers,{}); }
  std::span<const float> attention_input(uint32_t layer) const { return attention_inputs_[layer]; }
  // The token embedding row, and the output matrix applied to a normed hidden state (DFlash 2 reads the head
  // directly, without the output hyper-connection).
  [[nodiscard]] Result<std::vector<float>> token_embedding(uint32_t token) { return embedding(token); }
  [[nodiscard]] Result<std::vector<float>> head(std::span<const float> hidden) const {
    return mul("output.weight",hidden,c_.vocab);
  }
  // Forgets the sequence.
  void reset();
 private:
  // Attention layers: the KV cache, then the indexer's raw keys [positions][width] and pooled keys [blocks][width].
  struct Layer { std::vector<float> history, state, keys, values, index_keys, index_pooled; };
  using Vector=std::vector<float>;
  Qwen4Reference(const GgufFile&, const Qwen4Engram&, Qwen4Config);
  [[nodiscard]] Result<const GgufTensor*> tensor(const std::string&) const;
  // The tensor decoded to FP32; for norms, kernels and biases.
  [[nodiscard]] Result<Vector> values(const std::string&, size_t count) const;
  // y = W x over rows [first, first+n) of a matrix with rows x.size() wide.
  [[nodiscard]] Result<Vector> mul(const std::string&, std::span<const float> x, size_t n, size_t first=0) const;
  [[nodiscard]] Result<Vector> embedding(uint32_t token);
  [[nodiscard]] Status engram(Vector& residual);
  // The mixed block input; `inject` receives the scatter weights (empty for the head).
  [[nodiscard]] Result<Vector> mix(const std::string& prefix, std::span<const float> residual, Vector* inject) const;
  [[nodiscard]] Result<Vector> delta_net(const std::string& prefix, std::span<const float> x, Layer&) const;
  [[nodiscard]] Result<Vector> attention(const std::string& prefix, std::span<const float> x, Layer&,
                                         uint32_t position) const;
  // The cells the token at `position` attends; the layer's indexer keys gain its own first.
  [[nodiscard]] Result<std::vector<uint32_t>> select(const std::string& prefix, std::span<const float> x, Layer&,
                                                     uint32_t position) const;
  [[nodiscard]] Result<Vector> experts(const std::string& prefix, std::span<const float> x) const;
  const GgufFile* file_;
  const Qwen4Engram* engram_;
  Qwen4Config c_;
  std::unordered_map<std::string,const GgufTensor*> tensors_;
  std::vector<Layer> layers_;
  std::vector<Vector> residuals_, attention_inputs_;
  bool keep_inputs_=false;
  std::vector<uint32_t> tokens_;
  Vector ple_embedding_, ple_history_, logits_, draft_logits_;
  bool nvfp4_=false;
  Layer draft_layer_;
  uint32_t position_=0, draft_position_=0;
  bool failed_=false;
};
}
