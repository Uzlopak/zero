#include "qwen-asr/pcm.hpp"
#include "core/test_support.hpp"
#include "ze/module.hpp"

#include <array>
#include <algorithm>
#include <bit>
#include <cstring>
#include <sys/mman.h>
#include <vector>

int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc == 2, "usage: asr_pcm_test KERNEL_BIN");
  auto context = test_value(ZeContext::create(false));
  auto module = test_value(ZeModule::load(*context, argv[1]));
  auto kernel = test_value(module.kernel("asr_pcm16_to_f32"));
  test_require(kernel.info().spill_bytes == 0 && kernel.info().private_bytes == 0,
               "PCM conversion has no spills or private scratch");
  {
    constexpr size_t mapping_size = 131072, capacity = 128000;
    auto* mapped = static_cast<uint8_t*>(mmap(nullptr, mapping_size, PROT_READ | PROT_WRITE,
                                              MAP_PRIVATE | MAP_ANONYMOUS, -1, 0));
    test_require(mapped != MAP_FAILED, "create PCM mapping");
    for (size_t i = 0; i < mapping_size; ++i) mapped[i] = uint8_t((i * 73 + i / 251) & 255);
    test_require(mprotect(mapped, mapping_size, PROT_READ) == 0, "read-only PCM mapping");
    auto device = test_value(ZeBuffer::create(*context, capacity, ZeMemory::device_unfilled));
    for (size_t offset : {0u, 1u, 2u, 3u}) {
      for (size_t bytes : {1u, 2u, 3u, 4u, 5u, 63u, 64u, 65u, 64000u, 128000u}) {
        const std::span<const uint8_t> source(mapped + offset, bytes);
        test_ok(asr::upload_pcm16(*context, device, source));
        std::vector<uint8_t> result(bytes);
        test_ok(context->copy(result.data(), device.mapped(), bytes));
        test_require(std::equal(result.begin(), result.end(), source.begin()), "exact read-only PCM upload");
      }
    }
    test_require(!asr::upload_pcm16(*context, device, std::span<const uint8_t>(mapped, capacity + 1)),
                 "oversized PCM upload rejected");
    test_require(munmap(mapped, mapping_size) == 0, "release PCM mapping");
  }
  {
    auto storage = test_value(ZeBuffer::create(*context, 128, ZeMemory::host));
    auto unaligned = test_value(ZeBuffer::view(storage, 1, 16));
    auto output = test_value(ZeBuffer::create(*context, 32, ZeMemory::device_unfilled));
    auto batch = test_value(ZeBatch::create(*context, 1));
    const auto record = [&](const ZeBuffer& input) {
      return asr::record_pcm16(batch, kernel, input, output, 2, 2);
    };
    test_require(!record(unaligned), "reject unaligned PCM16 input");
  }
  for (uint32_t channels : {1u, 2u}) {
    for (uint32_t frames : {1u, 3u, 4u, 5u, 7u, 8u, 9u, 31u, 32u, 33u, 63u, 64u, 65u,
                            129u, 255u, 256u, 257u}) {
      const size_t bytes = size_t(frames) * channels * 2;
      auto host = test_value(ZeBuffer::create(*context, bytes, ZeMemory::host));
      auto device = test_value(ZeBuffer::create(*context, bytes, ZeMemory::device_unfilled));
      auto output = test_value(ZeBuffer::create(*context, size_t(frames + 1) * sizeof(float), ZeMemory::device_unfilled));
      std::vector<float> expected(frames);
      auto* pcm = host.data<uint8_t>();
      for (uint32_t frame = 0; frame < frames; ++frame) {
        int32_t sum = 0;
        for (uint32_t channel = 0; channel < channels; ++channel) {
          constexpr std::array<uint16_t, 8> edge{0x8000, 0x7fff, 0x7fff, 0x8000, 0x8000, 0x8000, 0x7fff, 0x7fff};
          const uint32_t sample_index = frame * channels + channel;
          const uint16_t bits = sample_index < edge.size() ? edge[sample_index] :
              static_cast<uint16_t>((frame * 7919u + channel * 32767u) & 0xffffu);
          const auto sample = std::bit_cast<int16_t>(bits);
          const size_t index = (size_t(frame) * channels + channel) * 2;
          pcm[index] = uint8_t(bits);
          pcm[index + 1] = uint8_t(bits >> 8);
          sum += sample;
        }
        expected[frame] = float(sum) / float(channels * 32768u);
      }
      test_ok(context->copy(device.mapped(), host.mapped(), bytes));
      for (const ZeBuffer* input : {&host, &device}) {
        constexpr uint32_t poison = 0x7fc00001u;
        test_ok(context->copy(static_cast<uint8_t*>(output.mapped()) + size_t(frames) * 4, &poison, 4));
        auto batch = test_value(ZeBatch::create(*context, 1));
        const auto record = [&](ZeBatch& target, uint32_t count, uint32_t count_channels) {
          return asr::record_pcm16(target, kernel, *input, output, count, count_channels);
        };
        test_ok(record(batch, frames, channels));
        test_ok(batch.prepare());
        test_ok(batch.run());
        std::vector<uint32_t> actual(frames + 1);
        test_ok(context->copy(actual.data(), output.mapped(), actual.size() * sizeof(uint32_t)));
        for (size_t i = 0; i < frames; ++i)
          test_require(actual[i] == std::bit_cast<uint32_t>(expected[i]), "PCM samples match exact reference");
        test_require(actual.back() == poison, "tail does not write beyond live output");
        if (input == &host) std::memset(host.mapped(), 0, bytes);
        else test_ok(context->fill_zero(device.mapped(), bytes));
        test_ok(batch.run());
        test_ok(context->copy(actual.data(), output.mapped(), actual.size() * sizeof(uint32_t)));
        for (size_t i = 0; i < frames; ++i) test_require(actual[i] == 0, "replay reads the changed input");
        test_require(actual.back() == poison, "replay preserves the output guard");
      }
      auto invalid = test_value(ZeBatch::create(*context, 1));
      const auto reject = [&](uint32_t count, uint32_t count_channels) {
        return asr::record_pcm16(invalid, kernel, host, output, count, count_channels);
      };
      test_require(!reject(0, channels) && !reject(frames, 3) && !reject(frames + 1, channels),
                   "invalid dimensions fail before recording");
    }
  }
}
