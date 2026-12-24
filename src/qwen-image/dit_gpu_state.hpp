#pragma once
// What DitGpu's weight upload and recording share.
#include "qwen-image/dit_gpu.hpp"
#include "qwen-image/dit_tiles.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <array>
#include <deque>
#include <optional>
#include <vector>

namespace zero::qwen_image {
struct DitGpu::State {
  enum Kernel { proj_q4k, proj_q5k, heads_q4k, heads_q5k, swiglu, attention, norm_pack, rope, dense, rows, kernels };
  // A projection: tiled Q4_K or Q5_K.
  struct Tiled { ZeBuffer* words{}; uint32_t rows{}, columns{}; bool five{}; };
  // A small one: FP32 for dit_dense.
  struct Dense { ZeBuffer* words{}; uint32_t rows{}, columns{}; };
  struct Block { Tiled qkv, out, up, down; ZeBuffer *norms{}, *prefix{}; };

  ZeContext* context{};
  std::vector<Qwen4ZeKernel> loaded;
  std::deque<ZeBuffer> buffers;  // ZeArg keeps their addresses, which a deque does not move
  std::vector<uint32_t> staging;  // tiled weights on their way to the device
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
  ZeBuffer *x{}, *h{}, *normed{}, *words{}, *mlp_words{}, *wide{}, *queries{}, *image_keys{}, *sinusoid{}, *time_hidden{}, *embedded{}, *mod{}, *scale{}, *velocity{}, *text_hidden{};
  // cos and sin of the positions, computed with the prefix.
  ZeBuffer *text_rope{}, *image_rope{};
  // [8][hidden]: 1 + p of the four modulation rows, then tanh(p) of rows 1 and 3 (the gates); row 4 stays zero.
  ZeBuffer* factors{};
  // Constants for them: all ones; [8][hidden] with ones in row 5 or 7; the scalar -1.
  ZeBuffer *ones{}, *first_gate{}, *second_gate{}, *minus_one{};

  [[nodiscard]] Result<ZeBuffer*> device(size_t bytes);
  [[nodiscard]] Result<Tiled> upload(Result<TiledWeight>);
  [[nodiscard]] Result<Dense> upload_dense(const Matrix&);
  [[nodiscard]] Result<ZeBuffer*> upload_vector(const Matrix&);
  [[nodiscard]] Status upload_weights(const DitWeights&);
  [[nodiscard]] Status allocate();

  [[nodiscard]] Status dispatch(const char* name, Kernel kernel, std::array<uint32_t,3> grid,
                                std::initializer_list<ZeArg> args, uint32_t group=8) {
    return recording->add(name,loaded[kernel].kernel,grid,{group,1,1},args);
  }
  enum class Rows : uint32_t { layer_norm, rms_norm, silu, gelu, gated_add, euler, to_rows, to_planar, time, rms_norm_plain, add };
  [[nodiscard]] Status row_op(Rows, const ZeBuffer& x, const ZeBuffer& p, ZeBuffer& y, uint32_t m, uint32_t w,
                              uint32_t offset=0);
  [[nodiscard]] Status small(const Dense&, const ZeBuffer& x, ZeBuffer& y, uint32_t m);
  // Groups of 64 threads that take 64 tokens and `rows` weight rows each: eight side by side share the rows.
  static std::array<uint32_t,3> grid(uint32_t m, uint32_t n, uint32_t rows) {
    return {std::min(8u,(m+63)/64),(n+rows-1)/rows,(m+511)/512};
  }
  // stream += x * factors[gate]; then its LayerNorm times factors[factor] as INT16 into `words`. Rows of `factors`.
  [[nodiscard]] Status add_and_norm(ZeBuffer& stream, const ZeBuffer& x, uint32_t m, uint32_t gate, uint32_t factor);
  [[nodiscard]] Status project(const Tiled&, const ZeBuffer& from, ZeBuffer& y, uint32_t m);
  // The time embedding of control[at] and the four modulation rows with their factors.
  [[nodiscard]] Status time_rows(uint32_t at);
  // All blocks over the m rows of `stream`; the prefix pass is causal and only keeps the keys and values.
  [[nodiscard]] Status run_blocks(ZeBuffer& stream, uint32_t m, bool prefix);
  [[nodiscard]] Status record_prefix();
  [[nodiscard]] Status record_step();
};
}
