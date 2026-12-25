#pragma once
// What the decoder's and the encoder's recordings share.
#include "qwen-image/scratch.hpp"
#include "qwen-image/vae_gpu.hpp"
#include "runner/kernel.hpp"
#include <array>
#include <deque>
#include <functional>
#include <map>
#include <optional>
#include <vector>

namespace zero::qwen_image {
struct VaeRecorder {
  enum Kernel { conv, prep, dup, latent, rgba, pack, scores, softmax, values, border, conv_prep, down, prep_down, conv_down, kernels };
  ZeContext* context{};
  std::vector<Qwen4ZeKernel> loaded;
  std::map<std::string,ZeBuffer> buffers;  // ZeArg keeps their addresses, which a map does not move
  std::optional<Scratch> activations;
  std::optional<ZeBatch> recording;
  bool planning=false;  // record() runs once to size the activations' block, then for real
  [[nodiscard]] Status dispatch(const char* name, Kernel kernel, std::array<uint32_t,3> grid,
                           std::initializer_list<ZeArg> args, uint32_t group=8) {
    if (planning) return {};
    return recording->add(name,loaded[kernel].kernel,grid,{group,1,1},args);
  }
  Planes output;              // the last convolution's
  ZeBuffer* image{};          // its buffer, never released

  [[nodiscard]] Status load(ZeContext&, const std::string& kernel_directory);
  // Calls record(), which dispatches everything, twice: to size the activations' block, then for real. `planned` runs
  // between the two, when every weight has reached the device.
  template<class Record> [[nodiscard]] Status record_twice(Record record, uint32_t capacity=512,
                                                           const std::function<void()>& planned={}) {
    ZERO_ASSIGN(batch,ZeBatch::create(*context,capacity));
    recording.emplace(std::move(batch));
    planning=true;
    activations.emplace(*context,Scratch::Mode::plan);
    ZERO_CHECK(record());
    const size_t bytes=activations->used();
    planning=false;
    if (planned) planned();
    activations.emplace(*context);
    ZERO_CHECK(activations->reserve(bytes));
    ZERO_CHECK(record());
    return recording->prepare();
  }
  // The last convolution's values, [channel][row][column].
  [[nodiscard]] Result<std::vector<float>> output_values() const;
  size_t device_bytes() const;
  // The buffer of this name, created zero-filled in device memory on first use. A name holds one shape.
  [[nodiscard]] Result<ZeBuffer*> device(const std::string& name, size_t bytes);
  // A buffer for an activation tensor: FP32 (4 bytes a value) or the FP16 input of a convolution (2). The
  // recording gives it back after the last dispatch that reads it; dispatches run one after another.
  [[nodiscard]] Result<ZeBuffer*> acquire(const Planes& p, uint32_t bytes_per_value) {
    return activations->take(p.values()*bytes_per_value);
  }
  [[nodiscard]] Status release(const ZeBuffer* buffer) { return activations->give(buffer); }
  [[nodiscard]] Result<ZeBuffer*> upload(const std::string& name, const void* source, size_t bytes);
  // A convolution's packed weights and biases on the device, packed the first time. Later recordings and strips need
  // only its shape, so its values may be released by then.
  [[nodiscard]] Result<std::array<ZeBuffer*,2>> conv_weights(const std::string& name, const Conv&);
  [[nodiscard]] Status convolve(const std::string& name, const Conv&, const ZeBuffer& x, const Planes& in,
                                ZeBuffer& y, bool add);
  // convolve() and then prepare() with norm_silu: the next convolution's FP16 input.
  [[nodiscard]] Result<ZeBuffer*> convolve_prepared(const std::string& name, const Conv&, const ZeBuffer& x, const Planes& in,
                                                    const std::string& next, std::span<const float> gamma);
  enum class Prep : uint32_t { copy, norm, norm_silu, nearest };
  // FP32 `in` to the FP16 buffer of the output's shape.
  [[nodiscard]] Result<ZeBuffer*> prepare(const std::string& name, Prep, const ZeBuffer& x, const Planes& in,
                                          std::span<const float> gamma);
  // Returns the FP32 stream behind the block: the input buffer when the width stays, else a new one, and the
  // input is released unless `keep`.
  [[nodiscard]] Result<ZeBuffer*> residual(const std::string& name, const ResidualBlock&, ZeBuffer& x, Planes&,
                                           bool keep=false);
  // The attention between the two middle blocks, in place.
  [[nodiscard]] Status attend(std::span<const float> gamma, const Conv& to_qkv, const Conv& projection, ZeBuffer& x, const Planes&);
};
struct VaeGpu::State : VaeRecorder {
  uint32_t latent_height{}, latent_width{}, latent_channels{};
  ZeBuffer noise, pixels;     // shared: what the host writes and reads
  Planes full;                // the picture's
  uint32_t strip_rows{}, strip_count{1};
  std::deque<ZeBuffer> views;  // the strips' ranges of larger buffers, at addresses that stay
  [[nodiscard]] Status record(const VaeDecoder&);
  // An up block: the FP32 stream behind it. `keep` leaves the incoming stream in place for another strip.
  [[nodiscard]] Result<ZeBuffer*> up_block(const VaeDecoder&, size_t block, ZeBuffer* stream, Planes& shape, bool keep);
  // The up blocks from `from`, the head and the bytes of its rows [skip, skip + rows), which are the picture's from `row`.
  [[nodiscard]] Status finish(const VaeDecoder&, size_t from, ZeBuffer* stream, Planes shape, bool keep, uint32_t skip,
                              uint32_t rows, uint32_t row);
  // A range of a buffer, held as long as the recording.
  [[nodiscard]] Result<ZeBuffer*> view(const ZeBuffer&, size_t offset, size_t bytes);
};
}
