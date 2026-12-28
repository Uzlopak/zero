// Takes the terminal overview's sample from the running server.
#include "serve/idle.hpp"

#include <algorithm>

namespace zero::serve {
void Metrics::collect(Overview& out) const {
  const std::lock_guard lock(mutex_);
  out.info = info_;
  out.running = running_;
  out.waiting = waiting_;
  out.stopped = stopped_;
  out.length = length_;
  out.aborted = aborted_;
  out.failed = failed_;
  out.prompt_tokens = prompt_tokens_;
  out.cached_tokens = cached_tokens_;
  out.query_tokens = query_tokens_;
  out.generated = generated_;
  out.drafted = drafted_;
  out.accepted = accepted_;
  out.tool_calls = tool_calls_;
  out.reasoning_tokens = reasoning_tokens_;
  std::ranges::copy(starts_, out.starts.begin());
  out.offered_at.assign(offered_at_.begin(), offered_at_.end());
  out.accepted_at.assign(accepted_at_.begin(), accepted_at_.end());
  out.prefill_rate = prefill_rate_;
  out.decode_rate = decode_rate_;
  if (first_token_.count) out.first_token_ms = first_token_.sum * 1000 / double(first_token_.count);
  out.mtp_threshold = mtp_threshold_;
  out.snapshots = snapshots_taken_;
  out.checkpoints = checkpoints_;
  out.checkpoint_bytes = checkpoint_bytes_;
  out.recent.assign(recent_.begin(), recent_.end());
}

Overview ServeApi::overview() {
  Overview out;
  out.model = engine_.model_id;
  out.context = engine_.context;
  out.sleeping = idle_slots_ != 0;
  metrics_.collect(out);
  if (engine_.expert_loads) {
    out.experts_loaded = engine_.expert_loads->loaded.load(std::memory_order_relaxed);
    out.expert_loads = engine_.expert_loads->cache_loads.load(std::memory_order_relaxed);
  }
  if (engine_.experts) out.experts = engine_.experts->snapshot();
  const auto joint = slots_.joint_stats();
  out.joint_batches = joint.batches;
  out.joint_sequences = joint.sequences;
  out.paired_batches = joint.prefill_batches;
  out.paired_rows = joint.prefill_rows;
  out.slots = slots_.states();
  out.queue = slots_.queue_states();
  out.device = read_device_stats();
  return out;
}

// Looking is not activity: it neither wakes the model nor postpones its release.
Overview IdleServer::overview() {
  std::unique_lock lock(mutex_);
  ++users_;
  Use use{*this};
  if (live_) {
    ++holders_;  // /sleep or a picture must not release it under the reader
    use.holds=true;
  }
  auto* model = live_ ? live_.get() : &metadata_;
  lock.unlock();
  return model->overview();
}
}
