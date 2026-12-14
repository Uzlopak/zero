#pragma once
#include "ze/batch.hpp"
#include "layers/attn.hpp"
#include "model/config.hpp"
#include "runner/weights.hpp"

#include <deque>
#include <functional>
#include <optional>

namespace zero {
// Exact token-tiled projections for the MTP caches, sharing device scratch across chunk widths.
class Qwen4ZeMtpCache {
 public:
  [[nodiscard]] static Result<std::unique_ptr<Qwen4ZeMtpCache>> create(ZeContext&,const std::string& directory,
      Qwen4ZeWeights&,const Qwen4Config&,const Qwen4ZeAttn&,uint32_t positions,uint32_t tile=8,bool batched_join=true);
  [[nodiscard]] Status record(ZeBatch&,const ZeBuffer& ids,const ZeBuffer& step,
                             const ZeBuffer& residuals,uint32_t tokens);
 private:
  Qwen4ZeMtpCache(Qwen4ZeWeights& weights,const Qwen4Config& config,const Qwen4ZeAttn& attention,
      uint32_t positions,uint32_t tile,bool batched_join):w_(weights),c_(config),attn_(attention),
      positions_(positions),tile_(tile),batched_join_(batched_join){}
  Qwen4ZeWeights& w_;
  const Qwen4Config& c_;
  const Qwen4ZeAttn& attn_;
  uint32_t positions_,tile_;
  bool batched_join_;
  std::map<std::string,Qwen4ZeKernel> kernels_;
  std::map<std::string,ZeBuffer> buffers_;
};

// One submission for the interior MTP cache updates of a trunk chunk. The boundary and final full
// block remain with the runner: token t + 1 pairs with trunk residual t at MTP position start + t.
class Qwen4ZeMtpPrefill {
 public:
  using Recorder=std::function<Status(ZeBatch&,const ZeBuffer&,const ZeBuffer&,const ZeBuffer&,uint32_t)>;
  [[nodiscard]] static Result<std::unique_ptr<Qwen4ZeMtpPrefill>> create(ZeContext&,const ZeBuffer& residuals,
      uint32_t width,uint32_t row_floats,uint32_t positions,const Recorder&,float epsilon=0,float rope_base=0,
      uint32_t tile=8);
  [[nodiscard]] Status run(std::span<const uint32_t> tokens,uint32_t position,ZeProfile* profile=nullptr);
 private:
  Qwen4ZeMtpPrefill(uint32_t width,uint32_t positions,uint32_t tile):width_(width),positions_(positions),tile_(tile){}
  uint32_t width_,positions_,tile_;
  ZeBuffer ids_,steps_;
  std::deque<ZeBuffer> views_;
  std::optional<ZeBatch> batch_;
};
}
