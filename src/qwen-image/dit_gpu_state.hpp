#pragma once
// What DitGpu's weight upload and recording share.
#include "qwen-image/dit_gpu.hpp"
#include "runner/kernel.hpp"
#include <array>
#include <deque>
#include <optional>
#include <vector>

namespace zero::qwen_image {
struct DitGpu::State {
  enum Kernel { pack, gemm, dense, rows, qkv, attention, kernels };
  // A projection: tiled Q4_K or Q5_K for dit_gemm.
  struct Tiled { ZeBuffer* words{}; uint32_t rows{}, columns{}; bool five{}; };
  // A small one: FP32 for dit_dense.
  struct Dense { ZeBuffer* words{}; uint32_t rows{}, columns{}; };
  struct Block { Tiled q, k, v, out, up, down; ZeBuffer *norm_q{}, *norm_k{}, *prefix_k{}, *prefix_v{}; };

  ZeContext* context{};
  std::vector<Qwen4ZeKernel> loaded;
  std::deque<ZeBuffer> buffers;  // ZeArg keeps their addresses, which a deque does not move
  size_t device_total{};
  DitConfig config;
  uint32_t text{}, height{}, width{}, image{};  // image = height * width tokens
  Dense img_in, time_in, time_out, modulation, norm_out, proj_out, text_in, text_out;
  ZeBuffer* text_norm{};
  std::vector<Block> blocks;
  std::optional<ZeBatch> prefix_run, step_run, load_run, store_run;
  ZeBatch* recording{};
  // Shared: what the host writes and reads.
  ZeBuffer context_in, latent_in, latent_out, velocity_out, control;  // control: sigma, step, zero
  // Activations; the image and prefix passes use the same ones, and every block the same again.
  ZeBuffer *x{}, *h{}, *normed{}, *words{}, *wide{}, *keys{}, *values{}, *mixed{}, *operand_q{}, *image_k{},
      *image_v{}, *sinusoid{}, *time_hidden{}, *embedded{}, *mod{}, *scale{}, *velocity{}, *text_hidden{};

  [[nodiscard]] Result<ZeBuffer*> device(size_t bytes);
  [[nodiscard]] Result<Tiled> upload(const Matrix&);
  [[nodiscard]] Result<Dense> upload_dense(const Matrix&);
  [[nodiscard]] Result<ZeBuffer*> upload_vector(const Matrix&);
  [[nodiscard]] Status upload_weights(const DitWeights&);
  [[nodiscard]] Status allocate();

  [[nodiscard]] Status dispatch(const char* name, Kernel kernel, std::array<uint32_t,3> grid,
                                std::initializer_list<ZeArg> args) {
    return recording->add(name,loaded[kernel].kernel,grid,{8,1,1},args);
  }
  enum class Rows : uint32_t { layer_norm, rms_norm, silu, gelu, gated_add, euler, to_rows, to_planar, time };
  [[nodiscard]] Status row_op(Rows, const ZeBuffer& x, const ZeBuffer& p, ZeBuffer& y, uint32_t m, uint32_t w,
                              uint32_t offset=0);
  [[nodiscard]] Status small(const Dense&, const ZeBuffer& x, ZeBuffer& y, uint32_t m);
  // INT16 activations from m rows of `stride` values, then the projections that read them.
  [[nodiscard]] Status quantize(const ZeBuffer& x, uint32_t m, uint32_t k, uint32_t stride, bool swiglu);
  [[nodiscard]] Status project(const Tiled&, ZeBuffer& y, uint32_t m);
  // The time embedding of control[at] and the four modulation rows.
  [[nodiscard]] Status time_rows(uint32_t at);
  // One block over the m rows of `stream`; the prefix pass is causal and keeps the K/V.
  [[nodiscard]] Status block(const Block&, ZeBuffer& stream, uint32_t m, bool prefix);
  [[nodiscard]] Status record_prefix();
  [[nodiscard]] Status record_step();
};
}
