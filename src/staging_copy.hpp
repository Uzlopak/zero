#pragma once
#include "status.hpp"
#include <memory>
#include <span>
#include <cstdint>

namespace zero {
// Reusable CPU workers, independent of Vulkan. start() borrows disjoint spans
// until wait() (or destruction); large jobs split into page-sized slices.
class StagingCopy {
 public:
  [[nodiscard]] static Result<std::unique_ptr<StagingCopy>> create(uint32_t workers=4);
  ~StagingCopy();
  StagingCopy(const StagingCopy&)=delete;
  StagingCopy& operator=(const StagingCopy&)=delete;
  [[nodiscard]] Status start(std::span<uint8_t> destination,std::span<const uint8_t> source);
  void wait();
 private:
  struct Impl;
  explicit StagingCopy(std::unique_ptr<Impl>);
  std::unique_ptr<Impl> impl_;
};
}
