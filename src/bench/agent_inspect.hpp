#pragma once
#include "bench/agent_replay.hpp"
#include <iosfwd>

namespace zero {
class Qwen4Ze;
// These observations require all workers to be idle, or a single serial diagnostic request.
struct CacheInspection {
  std::vector<Qwen4Ze*> runners;
  [[nodiscard]] static Result<CacheInspection> bind(serve::ServeEngine& engine);
  [[nodiscard]] Status resident() const;
  [[nodiscard]] Result<std::span<const float>> logits(size_t slot) const;
  [[nodiscard]] Status memory(std::ostream&) const;
};
namespace agent {
[[nodiscard]] Status oracle(Replay&,const CacheInspection&,const std::string& path);
[[nodiscard]] Status verify(Replay&,const CacheInspection&,const Trace&,const std::string& directory);
}
}
