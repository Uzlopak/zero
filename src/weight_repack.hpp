#pragma once
#include "vk_buffer.hpp"
#include <memory>
#include <span>

namespace zero {
class GgufFile;
[[nodiscard]] bool valid_xmx_source(std::span<const uint8_t>, uint32_t rows, uint32_t blocks,
                                    uint32_t experts, bool gate, bool q8);
struct WeightRepackOptions {
  bool discard_source=true;
  // Xe userptr bindings need writable host pages even for a readonly SSBO.
  // A read-only file mapping uses bounded staging without risking device loss.
  bool writable_source=false;
  size_t staging_bytes=128ull<<20;
  uint32_t copy_workers=4;
  uint64_t reclaim_below=6ull<<30;
};
struct WeightRepackStats {
  uint64_t submissions=0,dispatches=0,file_bytes=0,waits=0,max_in_flight=0;
};
// Bounded one-shot preparation. The GGUF mapping and context outlive this owner;
// xmx/split and flush retire their outputs before returning. Queued outputs must
// outlive flush; destruction drains submitted work and discards unsubmitted jobs.
class WeightRepack {
 public:
  [[nodiscard]] static Result<std::unique_ptr<WeightRepack>> create(VkDeviceContext&,
      const uint8_t* mapping, size_t length, WeightRepackOptions = {});
  [[nodiscard]] static Result<std::unique_ptr<WeightRepack>> create(VkDeviceContext&,const GgufFile&,
      WeightRepackOptions = {});
  ~WeightRepack();
  WeightRepack(const WeightRepack&)=delete;
  WeightRepack& operator=(const WeightRepack&)=delete;
  [[nodiscard]] Status xmx(std::span<const uint8_t>, const Buffer&, uint32_t rows,
      uint32_t blocks, uint32_t experts, bool gate, bool q8, bool force_staging=false);
  // Source bytes are staged before return; destinations must survive flush().
  [[nodiscard]] Status queue_xmx(std::span<const uint8_t>,const Buffer&,uint32_t rows,
      uint32_t blocks,uint32_t experts,bool gate,bool q8);
  [[nodiscard]] Status split(std::span<const uint8_t>, const Buffer& payload, const Buffer& scales,
      size_t first_block, size_t total_blocks, bool force_staging=false);
  // Source bytes are staged before return; destinations must survive flush().
  [[nodiscard]] Status queue_split(std::span<const uint8_t>,const Buffer& payload,const Buffer& scales,
      size_t first_block,size_t total_blocks);
  [[nodiscard]] Status flush();
  WeightRepackStats stats() const;
 private:
  struct Impl;
  explicit WeightRepack(std::unique_ptr<Impl>);
  std::unique_ptr<Impl> impl_;
};
}
