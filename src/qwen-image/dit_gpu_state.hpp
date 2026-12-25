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
  enum Kernel { proj_q4k, proj_q5k, proj_q8, heads_q4k, heads_q5k, heads_q8, swiglu, swiglu_q8, attention, norm_pack, rope, dense, rows, kernels };
  static constexpr std::array<const char*,kernels> names{"dit_proj_q4k","dit_proj_q5k","dit_proj_q8","dit_heads_q4k",
      "dit_heads_q5k","dit_heads_q8","dit_swiglu","dit_swiglu_q8","dit_attn_pack","dit_norm_pack","dit_rope","dit_dense","dit_rows"};
  // A projection: tiled Q4_K, Q5_K or Q8_0.
  struct Tiled { ZeBuffer* words{}; uint32_t rows{}, columns{}; GgufType type{GgufType::Q4_K}; };
  // A small one: FP32 for dit_dense.
  struct Dense { ZeBuffer* words{}; uint32_t rows{}, columns{}; };
  struct Block { Tiled qkv, out, up, down; ZeBuffer *norms{}, *prefix{}; };

  ZeContext* context{};
  std::vector<Qwen4ZeKernel> loaded;
  std::deque<ZeBuffer> buffers;  // ZeArg keeps their addresses, which a deque does not move
  size_t device_total{};
  bool beside{};  // another model computes while this one loads
  DitConfig config;
  uint32_t rows_in{}, text{}, height{}, width{}, image{};  // the encoder's rows; tokens of the prefix and the image
  std::vector<DitImage> references;
  DitLayout layout;
  Dense img_in, time_in, time_out, modulation, norm_out, proj_out, text_in, text_out;
  ZeBuffer* text_norm{};
  std::vector<Block> blocks;
  std::optional<ZeBatch> prefix_run, step_run, load_run, store_run;
  ZeBatch* recording{};
  // Shared: what the host writes and reads.
  ZeBuffer context_in, references_in, latent_in, latent_out, velocity_out, control;  // control: sigma, step, zero
  // Activations; the image and prefix passes use the same ones, and every block the same again.
  ZeBuffer *x{}, *h{}, *normed{}, *words{}, *mlp_words{}, *wide{}, *queries{}, *image_keys{}, *sinusoid{}, *time_hidden{}, *embedded{}, *mod{}, *scale{}, *velocity{}, *text_hidden{};
  // Shared, written once: [tokens][3] positions of the two passes, and how many keys each token of the prefix sees.
  ZeBuffer prefix_positions, image_positions, visible;
  // The reference pictures' latents as rows.
  ZeBuffer* patches{};
  // cos and sin of the positions, computed with the prefix.
  ZeBuffer *text_rope{}, *image_rope{};
  // [8][hidden]: 1 + p of the four modulation rows, then tanh(p) of rows 1 and 3 (the gates); row 4 stays zero.
  ZeBuffer* factors{};
  // Constants for them: all ones; [8][hidden] with ones in row 5 or 7; the scalar -1.
  ZeBuffer *ones{}, *first_gate{}, *second_gate{}, *minus_one{};

  [[nodiscard]] Result<ZeBuffer*> device(size_t bytes, ZeMemory memory=ZeMemory::device);
  [[nodiscard]] Status copy(void* destination, const void* source, size_t bytes);
  // Copies the weight tiled at the front of `staged` into device memory of its own.
  [[nodiscard]] Result<Tiled> upload(Result<TiledShape>, const ZeBuffer& staged);
  [[nodiscard]] Result<Dense> upload_dense(const Matrix&);
  [[nodiscard]] Result<ZeBuffer*> upload_vector(const Matrix&);
  [[nodiscard]] Status upload_weights(const DitWeights&);
  [[nodiscard]] Status allocate();

  // The kernel for a weight's type, given the Q4_K one of a family that lists Q4_K, Q5_K, Q8_0 in a row.
  static Kernel of_type(Kernel q4k, GgufType type) {
    return static_cast<Kernel>(q4k+(type==GgufType::Q8_0?2:type==GgufType::Q5_K?1:0));
  }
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
  // The prefix's first layer input: the text's rows and the pictures' patches, each projected to its place.
  [[nodiscard]] Status embed_prefix();
  [[nodiscard]] Status record_prefix();
  [[nodiscard]] Status record_step();
};
}
