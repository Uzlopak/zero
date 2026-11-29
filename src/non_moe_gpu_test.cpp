#include "non_moe_gpu.hpp"
#include <array>
#include <cmath>
#include <iostream>
#include <numeric>
#include <stdexcept>

namespace zero {
bool run_kernel_profile_tests() {
  VkDeviceContext ctx(false);
  constexpr uint32_t n = 32;
  auto a = kernel_buffer(ctx,n*4), b = kernel_buffer(ctx,n*4);
  auto temporary = kernel_buffer(ctx,n*4), dependent = kernel_buffer(ctx,n*4);
  auto independent = kernel_buffer(ctx,n*4);
  KernelBatch batch(ctx,3);
  const auto add = [&](const char* name, const Buffer& left, const Buffer& right, const Buffer& out) {
    batch.add(name,"block_ops",{1,n,1,1,6},{1,1,1},
        {{0,left},{1,right},{3,out,true}});
  };
  // Registration A,B,C deliberately differs from the legal replay A,C,B.
  add("producer",a,b,temporary);
  add("dependent",temporary,a,dependent);
  add("independent",b,b,independent);
  batch.prepare();
  std::vector<uint32_t> order;
  for (const auto& command : batch.recorded_graph().commands)
    if (!command.is_barrier) order.push_back(command.dispatch);
  if (order != std::vector<uint32_t>{0,2,1})
    throw std::runtime_error("Profile fixture did not reorder independent work");
  for (bool profiled : {false,true}) {
    for (uint32_t i = 0; i < n; ++i) {
      a.data<float>()[i] = float(i)*0.25f+(profiled ? 1.f : 0.f);
      b.data<float>()[i] = float(i)*0.5f+(profiled ? 2.f : 0.f);
    }
    batch.run(profiled);
    for (uint32_t i = 0; i < n; ++i) {
      if (dependent.data<float>()[i] != 2*a.data<float>()[i]+b.data<float>()[i] ||
          independent.data<float>()[i] != 2*b.data<float>()[i])
        throw std::runtime_error("Profile replay changed output or ignored updated input");
    }
  }
  const auto times = batch.timings();
  const auto profile = batch.profile();
  if (times.dispatch_ms.size() != order.size() ||
      times.dispatch_start_ms.size() != order.size() || profile.entries.size() != order.size())
    throw std::runtime_error("Incomplete per-dispatch timestamp metadata");
  double previous = -1;
  for (size_t i = 0; i < order.size(); ++i) {
    const auto registration = order[i];
    if (profile.entries[i].name != batch.measurements()[registration].name)
      throw std::runtime_error("Profiler dispatch order differs from normal recording at slot "+std::to_string(i));
    const double start = times.dispatch_start_ms[registration], duration = times.dispatch_ms[registration];
    if (!std::isfinite(start) || !std::isfinite(duration) || start < previous || duration < 0 ||
        profile.entries[i].gpu_ms != duration)
      throw std::runtime_error("Profiler timestamps are reordered or attached to the wrong dispatch");
    previous = start;
  }
  const double sum = std::accumulate(times.dispatch_ms.begin(),times.dispatch_ms.end(),0.0);
  if (!std::isfinite(times.total_ms) || sum > times.total_ms+1e-3)
    throw std::runtime_error("Profiler sub-stage intervals exceed the whole pass");
  std::cout << "PASS kernel profiler: actual replay order, timestamp labels, updated inputs and totals\n";
  return true;
}
}
