#include "test_support.hpp"
#include "non_moe_gpu.hpp"
#include <array>
#include <cmath>
#include <iostream>
#include <numeric>

namespace zero {
bool run_kernel_profile_tests() {
  auto ctx = test_value(VkDeviceContext::create(false));
  constexpr uint32_t n = 32;
  auto a = test_value(kernel_buffer(ctx,n*4)), b = test_value(kernel_buffer(ctx,n*4));
  auto temporary = test_value(kernel_buffer(ctx,n*4)), dependent = test_value(kernel_buffer(ctx,n*4));
  auto independent = test_value(kernel_buffer(ctx,n*4));
  auto batch = test_value(KernelBatch::create(ctx,3));
  const auto add = [&](const char* name, const Buffer& left, const Buffer& right, const Buffer& out) {
    test_ok(batch.add(name,"block_ops",{1,n,1,1,6},{1,1,1},
        {{0,left},{1,right},{3,out,true}}));
  };
  // Registration A,B,C deliberately differs from the legal replay A,C,B.
  add("producer",a,b,temporary);
  add("dependent",temporary,a,dependent);
  add("independent",b,b,independent);
  test_ok(batch.prepare(1));
  std::vector<uint32_t> order;
  for (const auto& command : (*test_value(batch.recorded_graph())).commands)
    if (!command.is_barrier) order.push_back(command.dispatch);
  if (order != std::vector<uint32_t>{0,2,1})
    test_require(false, "Profile fixture did not reorder independent work");
  for (bool profiled : {false,true}) {
    for (uint32_t i = 0; i < n; ++i) {
      a.data<float>()[i] = float(i)*0.25f+(profiled ? 1.f : 0.f);
      b.data<float>()[i] = float(i)*0.5f+(profiled ? 2.f : 0.f);
    }
    test_ok(batch.run(profiled));
    for (uint32_t i = 0; i < n; ++i) {
      if (dependent.data<float>()[i] != 2*a.data<float>()[i]+b.data<float>()[i] ||
          independent.data<float>()[i] != 2*b.data<float>()[i])
        test_require(false, "Profile replay changed output or ignored updated input");
    }
  }
  const auto times = test_value(batch.timings());
  const auto profile = test_value(batch.profile());
  if (times.dispatch_ms.size() != order.size() ||
      times.dispatch_start_ms.size() != order.size() || profile.entries.size() != order.size())
    test_require(false, "Incomplete per-dispatch timestamp metadata");
  double previous = -1;
  for (size_t i = 0; i < order.size(); ++i) {
    const auto registration = order[i];
    if (profile.entries[i].name != batch.measurements()[registration].name)
      test_require(false, "Profiler dispatch order differs from normal recording at slot "+std::to_string(i));
    const double start = times.dispatch_start_ms[registration], duration = times.dispatch_ms[registration];
    if (!std::isfinite(start) || !std::isfinite(duration) || start < previous || duration < 0 ||
        profile.entries[i].gpu_ms != duration)
      test_require(false, "Profiler timestamps are reordered or attached to the wrong dispatch");
    previous = start;
  }
  const double sum = std::accumulate(times.dispatch_ms.begin(),times.dispatch_ms.end(),0.0);
  if (!std::isfinite(times.total_ms) || sum > times.total_ms+1e-3)
    test_require(false, "Profiler sub-stage intervals exceed the whole pass");
  test_ok(batch.run_prefix({},true));
  const auto prefix = test_value(batch.profile());
  test_require(prefix.entries.size() == 2 && prefix.graph && prefix.graph->dispatches.size() == 3,
               "prefix profiling lost its graph or included the tail");
  test_require(prefix.entries[0].dispatch == 0 && prefix.entries[1].dispatch == 1,
               "prefix timestamps used the full graph replay order");
  test_ok(batch.run(true));
  test_require(test_value(batch.profile()).entries[1].dispatch == 2,"cached full profile lost its ID map");
  std::cout << "PASS kernel profiler: actual replay order, timestamp labels, updated inputs and totals\n";
  return true;
}
}
