#include "serve/session_trace.hpp"

namespace zero::serve {
Status Session::park_turn() {
  const bool spare=cache_.parking==TurnParking::spare;
  if (spare) {
    // A short replay costs less than losing another agent's recurrent
    // checkpoint. Release any registry readers before requesting storage.
    const auto near=[&](size_t n) {return n && n<=consumed_.size() && consumed_.size()-n<64;};
    if (near(model_.local_checkpoint(consumed_).value_or(0))) return {};
    SharedCheckpointProbe view(consumed_);
    if (near(model_.shared_checkpoint(view))) return {};
  }
  // Keep the earlier prompt boundary too. A client may re-render the
  // assistant reply with different tool syntax or tokenization.
  auto* trace=SessionTrace::active;
  const auto started=trace?CacheTrace::Clock::now():CacheTrace::Clock::time_point{};
  const double before=trace?trace->capture_ms:0;
  auto saved=spare?model_.checkpoint_at(false,{.optional=true}):model_.checkpoint(false);
  if (trace) {
    ++trace->park_attempts;
    trace->park_ms+=CacheTrace::elapsed(started);
    trace->capture_ms=before;
  }
  if (!saved) {
    dirty_=true;
    session_id_.clear();
  }
  return saved;
}

Status Session::complete_turn(std::string_view session_id,const Generation& result) {
  // The selected token can still be pending, or speculative verification
  // can run past a stop. Never attach a label to unseen draft rows.
  if (session_id.empty() || result.interrupted || visual_ || dirty_ || consumed_.size()<result.prompt_tokens ||
      consumed_.size()-result.prompt_tokens>result.completion_tokens) return {};
  session_id_=session_id;
  if (cache_.parking==TurnParking::eager) return park_turn();
  return {};
}

}
