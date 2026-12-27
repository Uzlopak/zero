#pragma once
// The delta-net tokens of one sequence that are not in its state yet. Two writers leave them in a log, a record a
// token and layer. A verify pass may not write the state, because its tokens can still be rejected: the accepted ones
// stay owed. One-token decoding (gdn_decode) writes each layer's state only every `period` tokens, the layers in turn,
// which takes away most of its writes, about half its memory traffic. The next of either applies what is owed before
// its own tokens (gdn_replay, or gdn_decode in registers), with the same bits. Until then the state in memory lacks
// those tokens, so everything else that reads it calls settle() first, and what replaces the state calls discard().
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
  // Decoding owes at most period - 1 tokens a layer. At most max_tokens + 1, or a record would not fit the log.
  static constexpr uint32_t period=9;
  static_assert(period>=1 && period<=max_tokens+1);
  // The log and the state live in `weights`, the sequence's own, which owns this object.
  [[nodiscard]] static Result<std::unique_ptr<GdnPending>> create(ZeContext&,const std::string& directory,
      Qwen4ZeWeights& weights,const Qwen4Config&);
  // One layer of a pass over at most max_tokens tokens. Every graph of the sequence shares the layer's log.
  struct Layer { const ZeBuffer *dt,*a,*memory; };
  struct Pass { ZeArg mixed,out,alpha,beta,step; };
  [[nodiscard]] Status record(ZeBatch&,const std::string& prefix,const Layer&,const Pass&,bool wait=true);
  // gdn_decode's last two arguments for one layer: its log and its {owed, half, store}.
  struct Lazy { ZeArg log,pending; };
  [[nodiscard]] Result<Lazy> lazy(const std::string& prefix,const Layer&);
  // Around every submission of a recording with gdn_decode: says which layers store on this token, then counts.
  void before_decode(uint32_t position);
  void decoded();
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
  struct Entry { Layer layer;const ZeBuffer* log;uint32_t slot; };
  GdnPending(Qwen4ZeWeights& weights,const Qwen4Config& config) : weights_(weights),c_(config) {}
  [[nodiscard]] Status add(ZeBatch&,const Entry&,const Pass&,bool wait);
  [[nodiscard]] Result<const Entry*> entry(const std::string& prefix,const Layer&);
  uint32_t* word(uint32_t slot) const { return word_.data<uint32_t>()+slot*4; }
  ZeArg word_arg(uint32_t slot) const { return ZeArg(word_,slot*16); }
  Qwen4ZeWeights& weights_;
  const Qwen4Config& c_;
  ZeContext* context_=nullptr;
  std::optional<Qwen4ZeKernel> kernel_;
  // A layer's {tokens owed, half of the log they are in, store on this token}; the step of a pass without tokens.
  ZeBuffer word_,idle_;
  std::map<std::string,Entry> layers_;
  std::optional<ZeBatch> settle_;
  size_t settled_layers_=0;
};
}
