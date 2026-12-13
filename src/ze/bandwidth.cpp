// Peak streaming read bandwidth of the Level Zero device: sums a buffer with the read_bw kernel.
// Shared USM is CPU-coherent; device USM is GPU-only and fully GPU-cached.
// usage: ze_bandwidth MODULE_DIR [megabytes] [groups] [shared|device]. Median of 20 runs, GPU timestamps.
#include "core/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <iostream>
#include <vector>

using namespace zero;
int main(int argc, char** argv) {
  if (argc < 2) { std::cerr << "usage: ze_bandwidth MODULE_DIR [megabytes] [groups] [shared|device]\n"; return 2; }
  const uint32_t megabytes = argc > 2 ? test_value(parse_number<uint32_t>(argv[2], "megabytes")) : 512;
  const uint32_t groups = argc > 3 ? test_value(parse_number<uint32_t>(argv[3], "groups")) : 2048;
  auto ze = test_value(ZeContext::create());
  auto module = test_value(ZeModule::load(*ze, std::string(argv[1]) + "/read_bw.bin"));
  auto kernel = test_value(module.kernel("read_bw"));
  const size_t bytes = size_t(megabytes) << 20;
  const ZeMemory memory = argc > 4 && std::string(argv[4]) == "device" ? ZeMemory::device : ZeMemory::shared;
  auto data = test_value(ZeBuffer::create(*ze, bytes, memory)), out = test_value(ZeBuffer::create(*ze, 1 << 20));
  if (memory == ZeMemory::shared)
    for (size_t i = 0; i < bytes / 4; i += 1024) data.data<float>()[i] = 1.0f;  // touch every page
  auto batch = test_value(ZeBatch::create(*ze, 1));
  test_ok(batch.add("read", kernel, {groups, 1, 1}, {128, 1, 1}, {data, out, ZeArg::u32(uint32_t(bytes / 16))}));
  test_ok(batch.prepare());
  std::vector<double> ms;
  for (int i = 0; i < 25; ++i) {
    test_ok(batch.run(true));
    if (i >= 5) ms.push_back(test_value(batch.timings()).dispatch_ms[0]);
  }
  std::ranges::sort(ms);
  std::cout << (memory == ZeMemory::device ? "device " : "shared ") << megabytes << " MB, " << groups << " groups: " << ms[ms.size() / 2] << " ms, " << double(bytes) / ms[ms.size() / 2] / 1e6 << " GB/s\n";
}
