#pragma once
#include "status.hpp"
#include <span>
#include <cstdint>

namespace zero {
class GgufFile;
// One sequential pread producer overlaps the GPU consumer. The file and mapped
// destination outlive wait(); destruction always joins an outstanding read.
class StagingRead {
 public:
  [[nodiscard]] static Result<std::unique_ptr<StagingRead>> create();
  ~StagingRead();
  StagingRead(const StagingRead&)=delete;
  StagingRead& operator=(const StagingRead&)=delete;
  [[nodiscard]] Status start(const GgufFile&,uint64_t offset,std::span<uint8_t>);
  [[nodiscard]] Status wait();
 private:
  struct Impl;
  explicit StagingRead(std::unique_ptr<Impl>);
  std::unique_ptr<Impl> impl_;
};
}
