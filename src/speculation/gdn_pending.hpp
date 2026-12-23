#pragma once
// The delta nets of one sequence between two verify passes. A pass may not write their state, because its tokens can
// still be rejected. It records what accepting them takes in a log, and the next pass applies the accepted ones before
// its own tokens (gdn_replay): the state is read once a round instead of twice. Until then the state in memory lacks
// them, so everything else that reads it calls settle() first, and what replaces the state calls discard().
#include "model/config.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"

#include <map>
#include <memory>
#include <optional>
#include <string>

namespace zero {
class Qwen4ZeWeights;
class GdnPending {
 public:
  static constexpr uint32_t max_tokens=8;
  // The log and the state live in `weights`, the sequence's own, which owns this object.
  [[nodiscard]] static Result<std::unique_ptr<GdnPending>> create(ZeContext&,const std::string& directory,
      Qwen4ZeWeights& weights,const Qwen4Config&);
  // One layer of a pass over at most max_tokens tokens. Every graph of the sequence shares the layer's log.
  struct Layer { const ZeBuffer *dt,*a,*memory; };
  struct Pass { ZeArg mixed,out,alpha,beta,step; };
  [[nodiscard]] Status record(ZeBatch&,const std::string& prefix,const Layer&,const Pass&,bool wait=true);
  // After a pass has run: what was owed is applied, and its tokens are in the other half of the log.
  void passed();
  // The first `tokens` of the last pass stand.
  void accept(uint32_t tokens);
  bool owed() const;
  // Applies what is owed now, for a reader other than the next pass.
  [[nodiscard]] Status settle(bool profile=false);
  const std::optional<ZeBatch>& batch() const { return settle_; }
  void discard();

 private:
  struct Entry { Layer layer;const ZeBuffer* log; };
  GdnPending(Qwen4ZeWeights& weights,const Qwen4Config& config) : weights_(weights),c_(config) {}
  [[nodiscard]] Status add(ZeBatch&,const Entry&,const Pass&,bool wait);
  Qwen4ZeWeights& weights_;
  const Qwen4Config& c_;
  ZeContext* context_=nullptr;
  std::optional<Qwen4ZeKernel> kernel_;
  ZeBuffer word_,idle_;  // {tokens owed, half of the log they are in}; the step of a pass without tokens
  std::map<std::string,Entry> layers_;
  std::optional<ZeBatch> settle_;
  size_t settled_layers_=0;
};
}
