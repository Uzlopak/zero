#pragma once
#include "core/status.hpp"
#include "model/vision.hpp"
#include "qwen-vl/tower_cache.hpp"
#include "qwen-vl/weights.hpp"
#include "ze/batch.hpp"
#include <functional>
#include <optional>
#include <array>
#include <cstdint>
namespace zero::vl {
struct TowerPlan {
  VisionGrid grid;
  uint32_t rows;
  uint64_t input_bytes, residual_bytes, qkv_bytes, mlp_f32_bytes, mlp_f16_bytes, attention_bytes, shared_f32_bytes, shared_f16_bytes, attention_output_bytes, total_bytes;
};
// One stable input, attention output, two residuals and two shared scratch buffers.
[[nodiscard]] Result<TowerPlan> plan_tower(VisionGrid grid,bool fused_mlp=false,bool packed_attention=false);

struct TowerKernels {
  const ZeKernel& norm_pack;
  const ZeKernel& qkv;
  const ZeKernel& rope;
  const ZeKernel& attention;
  const ZeKernel& attention_pack;
  const ZeKernel& attention_projection;
  const ZeKernel& mlp_up;
  std::optional<std::reference_wrapper<const ZeKernel>> mlp_gelu_pack;
  const ZeKernel& mlp_down;
  const ZeKernel* attention_interleave=nullptr;
  const ZeKernel* attention_small=nullptr;
};

// Borrowed resources and the context outlive this object; runs are serialized.
// The returned output is borrowed and valid only until the next run or growth.
class Tower {
 public:
  [[nodiscard]] static Result<Tower> create(ZeContext& ctx,const ProjectorWeights& weights,
                                             TowerKernels kernels,size_t max_recordings=2);
  Tower(Tower&&) noexcept = default;
  Tower& operator=(Tower&&) = delete;
  Tower(const Tower&) = delete;
  Tower& operator=(const Tower&) = delete;
  [[nodiscard]] Result<const ZeBuffer*> run(VisionGrid grid,const ZeBuffer& input,bool reuse=true);
  // Fill each final input slice directly. The writer must complete before returning.
  using Writer=std::function<Status(size_t,const ZeBuffer&)>;
  [[nodiscard]] Result<const ZeBuffer*> run_group(std::span<const VisionGrid>,const Writer&,bool reuse=true);
  // One image, stopping after each of the ascending `blocks`, of which the last must be the tower's last: `tap` gets that
  // block's rows [4 * cells,1152] and two buffers of the same size to work in, and must finish before it returns.
  using Tap=std::function<Status(uint32_t block,const ZeBuffer& rows,const ZeBuffer& scratch0,const ZeBuffer& scratch1)>;
  [[nodiscard]] Status run_tapped(VisionGrid,const Writer&,std::span<const uint32_t> blocks,const Tap&);
  size_t retained_bytes() const;
  size_t recording_count() const { return recordings_.size(); }
  uint32_t capacity_rows() const { return capacity_rows_; }
 private:
  // Pipeline reuses idle tower buffers before and after the synchronous run.
  friend class Pipeline;
  struct Layer {
    const ZeBuffer *ln1_weight{},*ln1_bias{},*qkv_weight{},*qkv_bias{},*attn_weight{},*attn_bias{};
    const ZeBuffer *ln2_weight{},*ln2_bias{},*up_weight{},*up_bias{},*down_weight{},*down_bias{};
  };
  Tower(ZeContext& ctx,TowerKernels kernels,size_t capacity)
    : ctx_(ctx),kernels_(kernels),recordings_(capacity) {}
  [[nodiscard]] Status ensure(uint32_t rows);
  [[nodiscard]] Result<ZeBatch> record(std::span<const VisionGrid> grids,VisionGrid grid,uint32_t first=0,
                                       uint32_t last=ProjectorConfig::layers);
  ZeContext& ctx_;
  TowerKernels kernels_;
  std::array<Layer,ProjectorConfig::layers> layers_{};
  uint32_t capacity_rows_=0;
  ZeBuffer input_,attention_,post_attention_,output_,scratch_f32_,scratch_f16_,qkv_,packed_,output_view_;
  // Destroy recorded command lists before views and their backing allocations.
  TowerCache<ZeBatch> recordings_;
};
}
