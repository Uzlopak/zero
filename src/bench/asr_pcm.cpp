#include "qwen-asr/pcm.hpp"
#include "ze/module.hpp"

#include <algorithm>
#include <chrono>
#include <cstdio>
#include <cstring>
#include <vector>

namespace {
using namespace zero;
using Clock = std::chrono::steady_clock;
[[nodiscard]] Status run(const std::string& path, uint32_t frames, uint32_t channels, bool reverse) {
  ZERO_ASSIGN(context, ZeContext::create(false));
  ZERO_ASSIGN(module, ZeModule::load(*context, path));
  ZERO_ASSIGN(kernel, module.kernel("asr_pcm16_to_f32"));
  const size_t count = size_t(frames) * channels, bytes = count * sizeof(int16_t);
  std::vector<int16_t> source(count);
  for (size_t i = 0; i < count; ++i) source[i] = static_cast<int16_t>(int(i % 65536) - 32768);
  ZERO_ASSIGN(host_pcm, ZeBuffer::create(*context, bytes, ZeMemory::host));
  ZERO_ASSIGN(host_f32, ZeBuffer::create(*context, size_t(frames) * 4, ZeMemory::host));
  ZERO_ASSIGN(device_pcm, ZeBuffer::create(*context, bytes, ZeMemory::device_unfilled));
  ZERO_ASSIGN(output, ZeBuffer::create(*context, size_t(frames) * 4, ZeMemory::device_unfilled));
  const auto record = [&](ZeBatch& batch, const ZeBuffer& input) {
    return asr::record_pcm16(batch, kernel, input, output, frames, channels);
  };
  for (const int ordinal : {0, 1, 2}) {
    const int mode = reverse ? 2 - ordinal : ordinal;
    for (const bool replay : {false, true}) {
      if (mode == 2 && replay) continue;
      ZERO_ASSIGN(batch, ZeBatch::create(*context, 1));
      if (mode != 2 && replay) {
        ZERO_CHECK(record(batch, mode == 0 ? host_pcm : device_pcm));
        ZERO_CHECK(batch.prepare());
      }
      std::vector<double> samples;
      for (int sample = 0; sample < 16; ++sample) {
        const auto start = Clock::now();
        if (mode == 2) {
          auto* dst = host_f32.data<float>();
          for (uint32_t i = 0; i < frames; ++i) {
            int32_t sum = source[size_t(i) * channels];
            if (channels == 2) sum += source[size_t(i) * channels + 1];
            dst[i] = float(sum) / float(channels * 32768u);
          }
          ZERO_CHECK(context->copy(output.mapped(), host_f32.mapped(), size_t(frames) * 4));
        } else {
          std::memcpy(host_pcm.mapped(), source.data(), bytes);
          if (mode == 1) ZERO_CHECK(context->copy(device_pcm.mapped(), host_pcm.mapped(), bytes));
          if (replay) ZERO_CHECK(batch.run());
          else {
            ZERO_ASSIGN(one, ZeBatch::create(*context, 1));
            ZERO_CHECK(record(one, mode == 0 ? host_pcm : device_pcm));
            ZERO_CHECK(one.prepare());
            ZERO_CHECK(one.run());
          }
        }
        const auto end = Clock::now();
        if (sample) samples.push_back(std::chrono::duration<double, std::milli>(end - start).count());
      }
      std::ranges::sort(samples);
      const char* name = mode == 0 ? "host_read" : mode == 1 ? "device_copy" : "host_convert";
      std::printf("{\"variant\":\"baseline\",\"frames\":%u,\"channels\":%u,\"mode\":\"%s\",\"replay\":%s,"
                  "\"samples\":%zu,\"median_ms\":%.6f,\"min_ms\":%.6f,\"max_ms\":%.6f,"
                  "\"input_bytes\":%zu,\"host_staging_bytes\":%zu,\"device_bytes\":%zu,\"samples_ms\":[",
                  frames, channels, name, replay ? "true" : "false", samples.size(),
                  samples[samples.size()/2], samples.front(), samples.back(), bytes,
                  mode == 2 ? size_t(frames) * 4 : bytes, size_t(frames) * 4 + (mode == 1 ? bytes : 0));
      for (size_t i = 0; i < samples.size(); ++i) std::printf("%s%.6f", i ? "," : "", samples[i]);
      std::puts("]}");
    }
  }
  return {};
}
}
int main(int argc, char** argv) {
  const std::string_view option = argc == 3 ? argv[2] : "";
  if (argc < 2 || argc > 3 || (argc == 3 && option != "--reverse" && option != "--long")) {
    std::fprintf(stderr, "usage: asr_pcm KERNEL_BIN [--reverse | --long]\n"); return 2;
  }
  for (uint32_t frames : {16000u, 39381u, 960000u, 1195u * 16000u}) {
    if ((frames == 1195u * 16000u) != (option == "--long")) continue;
    for (uint32_t channels : {1u, 2u}) {
      auto status = run(argv[1], frames, channels, option == "--reverse");
      if (!status) { std::fprintf(stderr, "%s\n", status.error().message.c_str()); return 1; }
    }
  }
}
