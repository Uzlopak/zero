#pragma once
#include "core/status.hpp"

#include <memory>
#include <span>

namespace zero {
class Qwen4Engram;
// One persistent I/O worker. Requests borrow their spans until finish() or destruction returns.
class Qwen4EngramReader {
 public:
  [[nodiscard]] static Result<std::unique_ptr<Qwen4EngramReader>> create(const Qwen4Engram&);
  ~Qwen4EngramReader();
  [[nodiscard]] Status start(std::span<const uint32_t> rows,std::span<uint8_t> out);
  [[nodiscard]] Status finish();
 private:
  struct State;
  Qwen4EngramReader();
  std::unique_ptr<State> state_;
};
}
