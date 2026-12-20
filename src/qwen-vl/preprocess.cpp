#include "qwen-vl/preprocess.hpp"
#include "qwen-vl/resize_gpu.hpp"
#include <cstring>

namespace zero::vl {
size_t ImagePreprocessor::retained_bytes() const {
  return input_.size() + upload_.size() + output_.size() +
         recording_.retained_bytes() + decode_.scratch.capacity() + cpu_.horizontal.capacity() +
         cpu_.bounds.capacity() + cpu_.weights.capacity();
}

Status ImagePreprocessor::ensure(ZeBuffer& buffer, size_t bytes, ZeMemory memory) {
  if (buffer.size() >= bytes) return {};
  // A prepared command list captures pointers, even if a failed decode never submits it.
  if (&buffer != &upload_) recording_.reset();
  buffer = {};
  ZERO_ASSIGN(allocation, ZeBuffer::create(ctx_, bytes, memory));
  buffer = std::move(allocation);
  return {};
}

Status ImagePreprocessor::grow(DecodeBuffer& pixels, size_t bytes) {
  pixels = {};
  ZERO_CHECK(ensure(input_, bytes, ZeMemory::host));
  return pixels.borrow({input_.data<uint8_t>(), input_.size()});
}

Result<PreparedImage> ImagePreprocessor::prepare(std::span<const uint8_t> bytes, uint32_t context,
                                                  ImageLabels labels) {
  if (!context) return failure("image grid needs a positive context size");
  ZERO_ASSIGN(image, decode_image(bytes, decode_, labels, this));
  return finish(image, context);
}

Result<PreparedImage> ImagePreprocessor::prepare_rgb(std::span<const uint8_t> rgb, uint32_t width,
                                                     uint32_t height, uint32_t context) {
  const auto pixels = uint64_t(width)*height;
  if (!width || !height || !context || pixels > 32'000'000 || pixels*3 != rgb.size())
    return failure("invalid source RGB dimensions");
  if (input_.size() < rgb.size()) ZERO_CHECK(grow(decode_.pixels, rgb.size()));
  std::memcpy(input_.mapped(), rgb.data(), rgb.size());
  return finish({{ImageFormat::png, width, height}, 3, size_t(width)*3,
                 {input_.data<uint8_t>(), rgb.size()}}, context);
}

Result<PreparedImage> ImagePreprocessor::finish(PixelView image, uint32_t context) {
  ZERO_ASSIGN(grid, image_grid(image.header.width, image.header.height, context));
  const uint32_t w = grid.width*32, h = grid.height*32;
  const ResizeShape shape{image.header.width, image.header.height, w, h, uint32_t(image.stride), image.channels};
  ZERO_ASSIGN(mode, select_resize(shape, recording_.shape(), previous_));
  const bool packed = resize_patch_ && (mode == ResizePlacement::record || mode == ResizePlacement::replay);
  const size_t size = size_t(w)*h*3*(packed ? 2 : 1);
  ZERO_CHECK(ensure(output_, size, ZeMemory::device_unfilled));
  switch (mode) {
    case ResizePlacement::direct:
      ZERO_CHECK(resize_gpu_identity(ctx_, input_, output_, w, h, shape.stride, shape.channels));
      break;
    case ResizePlacement::cpu: {
      if (upload_.size() < size) {
        cpu_.output = {};
        ZERO_CHECK(ensure(upload_, size, ZeMemory::host));
        ZERO_CHECK(cpu_.output.borrow({upload_.data<uint8_t>(), upload_.size()}));
      }
      ZERO_ASSIGN(rgb, resize_cpu(image, w, h, cpu_));
      ZERO_CHECK(ctx_.copy(output_.mapped(), rgb.pixels.data(), size));
      break;
    }
    case ResizePlacement::record:
      ZERO_CHECK(recording_.record(ctx_, kernel_, shape, input_, output_, resize_patch_));
      [[fallthrough]];
    case ResizePlacement::replay:
      ZERO_CHECK(recording_.run());
      break;
  }
  ZERO_ASSIGN(pixels, ZeBuffer::view(output_, 0, size));
  previous_ = shape;
  return PreparedImage{grid, std::move(pixels), mode, packed};
}
}
