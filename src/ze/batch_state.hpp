#pragma once
#include "ze/batch.hpp"
#include <limits>

namespace zero {
struct ZeBatch::State {
  struct Queue {
    ze_command_queue_handle_t handle{};
    ~Queue() { if (handle) zeCommandQueueDestroy(handle); }
  };
  ZeContext* ctx{};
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
  ze_command_list_handle_t list{}, timed{};
  // After a failed grouped wait each list retains the submitting queue until it has drained its work.
  std::shared_ptr<Queue> queue, group_queue;
  bool pending=false;
  ze_command_queue_handle_t execution_queue() const { return (group_queue?group_queue:queue)->handle; }
  std::vector<ze_event_handle_t> events;
  ZeQueries queries;
  ZeMetricScratch metric_scratch;
  std::vector<zet_metric_query_handle_t> counted;  // per dispatch; null: not counted
  ~State() {
    // Recorded commands borrow kernels, buffers and events until their queue completes, including a held run.
    if (pending) {
      if (hold) zeEventHostSignal(hold);
      zeCommandQueueSynchronize(execution_queue(),std::numeric_limits<uint64_t>::max());
    }
    for (auto event : events) zeEventDestroy(event);
    if (hold) zeEventDestroy(hold);
    if (hold_pool) zeEventPoolDestroy(hold_pool);
    if (flush) zeEventDestroy(flush);
    if (flush_pool) zeEventPoolDestroy(flush_pool);
    if (list) zeCommandListDestroy(list);
    if (timed) zeCommandListDestroy(timed);
    for (auto pool : pools) zeEventPoolDestroy(pool);
  }
};
}
