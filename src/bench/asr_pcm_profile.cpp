#include "qwen-asr/pcm.hpp"
#include "ze/module.hpp"

#include <algorithm>
#include <cstdio>
#include <cstring>

namespace {
using namespace zero;
[[nodiscard]] Status run(const std::string& path, uint32_t frames, uint32_t channels, bool host) {
  ZERO_ASSIGN(context, ZeContext::create());
  ZERO_ASSIGN(module, ZeModule::load(*context, path));
  ZERO_ASSIGN(kernel, module.kernel("asr_pcm16_to_f32"));
  const size_t bytes = size_t(frames) * channels * 2;
  ZERO_ASSIGN(input, ZeBuffer::create(*context, bytes, host ? ZeMemory::host : ZeMemory::device_unfilled));
  ZERO_ASSIGN(output, ZeBuffer::create(*context, size_t(frames) * 4, ZeMemory::device_unfilled));
  if (host) std::memset(input.mapped(), 0, bytes);
  else ZERO_CHECK(context->fill_zero(input.mapped(), bytes));
  ZERO_ASSIGN(batch, ZeBatch::create(*context, 1));
  ZERO_CHECK(asr::record_pcm16(batch, kernel, input, output, frames, channels));
  ZERO_CHECK(batch.prepare());
  std::vector<double> samples;
  for (int i = 0; i < 16; ++i) {
    ZERO_CHECK(batch.run(true));
    ZERO_ASSIGN(times, batch.timings());
    if (times.dispatch_ms.size() != 1) return failure("PCM profiling did not return a dispatch time");
    if (i) samples.push_back(times.dispatch_ms[0]);
  }
  std::ranges::sort(samples);
  std::printf("{\"variant\":\"baseline\",\"frames\":%u,\"channels\":%u,\"input\":\"%s\","
              "\"samples\":%zu,\"median_ms\":%.6f,\"min_ms\":%.6f,\"max_ms\":%.6f}\n",
              frames, channels, host ? "host" : "device", samples.size(),
              samples[samples.size()/2], samples.front(), samples.back());
  return {};
}
}
int main(int argc, char** argv) {
  if (argc != 2) {
    std::fprintf(stderr, "usage: asr_pcm_profile KERNEL_BIN\n"); return 2;
  }
  for (uint32_t frames : {16000u, 39381u, 960000u})
    for (uint32_t channels : {1u, 2u})
      for (bool host : {false, true}) {
        auto status = run(argv[1], frames, channels, host);
        if (!status) { std::fprintf(stderr, "%s\n", status.error().message.c_str()); return 1; }
      }
}
