#pragma once
#include "ze/batch.hpp"
#include "ze/conditional.hpp"
#include <limits>

namespace zero {
struct ZeBatch::State {
  struct Queue {
    ze_command_queue_handle_t handle{};
    ~Queue() { if (handle) ze_release(zeCommandQueueDestroy,handle); }
  };
  ZeContext* ctx{};
  std::vector<std::shared_ptr<const void>> pins;
  uint32_t capacity{};
  ze_event_pool_handle_t hold_pool{}, flush_pool{};
  // The dispatches' timestamp events, kBlock to a pool: pools are made as dispatches are added, so a generous
  // capacity costs no memory.
  static constexpr uint32_t kBlock=64;
  std::vector<ze_event_pool_handle_t> pools;
  ze_event_handle_t hold{};   // host-signalled, see ZeBatch::hold
  ze_event_handle_t flush{};  // signalled at host scope before a GPU-written gate's dispatches, see ZeGate
  // The same dispatches twice: plain, and timed with an event per dispatch for profiling. Events cost Qwen4
  // decode about 6% (a host reset each before submission and a timestamp write after each kernel), so runs
  // without profiling execute the plain list.
  std::vector<ze_command_list_handle_t> plain,timed;
  uint32_t segment_size=0;
  // A jump and its label must share a list: while a block is recorded, the list is not split.
  bool pinned=false;
  // Splits a list that is too full to take a short block.
  [[nodiscard]] Status make_room();
  [[nodiscard]] Status open_lists();
  [[nodiscard]] Status close_lists(bool last);
  [[nodiscard]] Status next_step();
  // After a failed grouped wait each list retains the submitting queue until it has drained its work.
  std::shared_ptr<Queue> queue, group_queue;
  std::unique_ptr<ZeConditional> conditional;
  [[nodiscard]] Status flush_device();
  bool pending=false;
  ZeBatchResource* resource=nullptr;
  bool acquired=false;
  void relinquish() {
    if (acquired) resource->release();
    acquired=false;
  }
  struct ReleaseIfIdle {
    State& state;
    ~ReleaseIfIdle() { if (!state.pending) state.relinquish(); }
  };
  ze_command_queue_handle_t execution_queue() const { return (group_queue?group_queue:queue)->handle; }
  std::vector<ze_event_handle_t> events;
  ZeQueries queries;
  ZeMetricScratch metric_scratch;
  std::vector<zet_metric_query_handle_t> counted;  // per dispatch; null: not counted
  ~State() {
    // Recorded commands borrow kernels, buffers and events until their queue completes, including a held run.
    if (pending && !ze_lost()) {
      if (hold) zeEventHostSignal(hold);
      if (conditional) (void)conditional->cancel();
      zeCommandQueueSynchronize(execution_queue(),std::numeric_limits<uint64_t>::max());
    }
    relinquish();
    for (auto event : events) ze_release(zeEventDestroy,event);
    if (hold) ze_release(zeEventDestroy,hold);
    if (hold_pool) ze_release(zeEventPoolDestroy,hold_pool);
    if (flush) ze_release(zeEventDestroy,flush);
    if (flush_pool) ze_release(zeEventPoolDestroy,flush_pool);
    for (auto list:plain) ze_release(zeCommandListDestroy,list);
    for (auto list:timed) ze_release(zeCommandListDestroy,list);
    for (auto pool : pools) ze_release(zeEventPoolDestroy,pool);
  }
};
}
