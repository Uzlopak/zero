#pragma once
#include "core/status.hpp"

#include <memory>
#include <span>

namespace zero {
class Qwen4Engram;
// One persistent I/O worker, borrowing a table that must outlive it and stay at
// the same address without move/replacement. Requests borrow their spans until
// finish() or destruction returns; keep their storage alive, rows unchanged,
// and output exclusively available to the worker until then.
class Qwen4EngramReader {
 public:
  [[nodiscard]] static Result<std::unique_ptr<Qwen4EngramReader>> create(const Qwen4Engram&);
  static Result<std::unique_ptr<Qwen4EngramReader>> create(const Qwen4Engram&&)=delete;  // it would dangle
  ~Qwen4EngramReader();
  [[nodiscard]] Status start(std::span<const uint32_t> rows,std::span<uint8_t> out);
  [[nodiscard]] Status finish();
 private:
  struct State;
  Qwen4EngramReader();
  std::unique_ptr<State> state_;
};
}
