#pragma once
#include "core/experts.hpp"

#include <memory>
#include <span>
#include <sys/uio.h>
#include <vector>

namespace zero {
class GgufFile;
class ExpertFile;
using ExpertTarget=std::vector<iovec>;
struct Qwen4Config;

// Reads routed experts from the GGUF or a validated packed file.
class ExpertReader {
 public:
  [[nodiscard]] static Result<std::unique_ptr<ExpertReader>> create(const GgufFile&,const Qwen4Config&,
      uint32_t layers,uint32_t threads=default_expert_cache_read_threads,std::shared_ptr<ExpertFile> packed={});
  ~ExpertReader();
  // One tightly packed [gate, up, down] record per id, in request order, with
  // the same eight-row interleaving as resident weights. The spans must be disjoint.
  [[nodiscard]] Status read(uint32_t layer,std::span<const uint32_t> ids,std::span<uint8_t> out);

  // Writable spans in projection order. Each target may cross DMA-BUF boundaries.
  [[nodiscard]] Status place(uint32_t layer,std::span<const uint32_t> ids,std::span<ExpertTarget> targets);

 private:
  [[nodiscard]] Status submit(uint32_t,std::span<const uint32_t>,std::span<uint8_t>,std::span<ExpertTarget>);
  ExpertReader();
  struct State;
  std::unique_ptr<State> state_;
};
}
