#pragma once
#include "qwen-asr/decoder.hpp"
#include <atomic>
#include <condition_variable>
#include <mutex>
#include <semaphore>

namespace zero::asr {
// One queue owner at a time, including preparation, readback and failed-request
// cleanup. Only a decoder step can lend the queue to the other request.
class DecoderQueue {
  struct Step {
    const DecoderState& state;
    uint32_t index;
    std::optional<Status> completed{};
  };
  std::counting_semaphore<2> slots_{2};
  std::atomic<unsigned> active_{0};
  std::mutex mutex_;
  std::condition_variable changed_;
  Step* waiting_ = nullptr;

public:
  class Session {
  public:
    explicit Session(DecoderQueue& queue);
    ~Session();
    [[nodiscard]] Result<bool> advance(ZeContext& ctx, const Decoder& decoder, const DecoderState& state,
                                       uint32_t index);
  private:
    DecoderQueue& queue_;
    std::unique_lock<std::mutex> lock_;
  };
};
} // namespace zero::asr
