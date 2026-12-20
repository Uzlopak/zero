#include "qwen-asr/decoder_queue.hpp"

namespace zero::asr {
DecoderQueue::Session::Session(DecoderQueue& queue) : queue_(queue), lock_(queue.mutex_, std::defer_lock) {
  queue_.slots_.acquire();
  // Announce the other request even while the owner is submitting a solo step.
  ++queue_.active_;
  lock_.lock();
}
DecoderQueue::Session::~Session() {
  --queue_.active_;
  queue_.changed_.notify_one();
  queue_.slots_.release();
}

Result<bool> DecoderQueue::Session::advance(ZeContext& ctx, const Decoder& decoder, const DecoderState& state,
                                             uint32_t index) {
  auto& q = queue_;
  Step current{state, index};
  if (q.active_ == 2 && !q.waiting_) {
    // The waiting stack frame and its private KV live until run() returns.
    // EOS, cancellation or failed preparation also wake a waiting survivor.
    q.waiting_ = &current;
    q.changed_.wait(lock_, [&] { return current.completed || q.active_ == 1; });
    if (current.completed) {
      ZERO_CHECK(*current.completed);
      return true;
    }
    q.waiting_ = nullptr;
  }
  // Only the caller that takes a pending step submits it. A completed caller
  // can wake after its peer has already published the following step.
  auto* peer = std::exchange(q.waiting_, nullptr);
  const auto submit = [&]() -> Status {
    ZERO_ASSIGN(batch, ZeBatch::create(ctx, peer ? Decoder::pair_dispatches : Decoder::next_dispatches));
    if (peer)
      ZERO_CHECK(decoder.record_pair(batch, state, index, peer->state, peer->index));
    else
      ZERO_CHECK(decoder.record_next(batch, state, index));
    ZERO_CHECK(batch.prepare());
    return batch.run();
  };
  auto status = submit();
  if (peer) {
    peer->completed.emplace(status);
    q.changed_.notify_one();
  }
  ZERO_CHECK(status);
  return peer != nullptr;
}
} // namespace zero::asr
