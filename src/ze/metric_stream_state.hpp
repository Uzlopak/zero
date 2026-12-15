#pragma once
#include "ze/metric_stream.hpp"
#include "ze/context.hpp"
#include <atomic>
#include <pthread.h>
namespace zero {
struct ZeMetricStream::State {
  std::unique_ptr<ZeContext> ctx;
  zet_metric_group_handle_t group{};
  zet_metric_streamer_handle_t stream{};
  std::vector<std::string> names;
  std::vector<uint8_t> raw,scratch;
  std::vector<std::pair<size_t,size_t>> chunks;
  uint32_t period{},actual_period{};
  uint64_t device_hz{},start_host{},end_host{},start_gpu{},end_gpu{};
  double gti_scale=1;
  size_t used{};
  pthread_t thread{};
  bool live=false,active=false;
  std::atomic<bool> stop=false;
  ze_result_t worker_code=ZE_RESULT_SUCCESS;
  ~State();
  void drain();
  [[nodiscard]] Status write(std::ostream&) const;
  static void* run(void*);
};
}
