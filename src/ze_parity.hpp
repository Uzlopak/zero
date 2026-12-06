// Helpers shared by the Level Zero parity tests: the same inputs run through the Vulkan kernel and its
// Level Zero replacement must give the same bits. Scaffolding for the port; it goes once the Vulkan path does.
#pragma once
#include "non_moe_gpu.hpp"
#include "vk_device.hpp"
#include "ze_batch.hpp"
#include "test_support.hpp"
#include <cstring>
#include <random>
#include <string>
#include <vector>

namespace zero::parity {
// Graphs are wider than the live token count; padding rows must stay untouched.
constexpr uint32_t kLive = 3, kWidth = 5;
struct Step { uint32_t position = 0, count = kLive; float epsilon = 1e-6f, rope_base = 1e7f; };

inline std::vector<float> noise(size_t count, uint32_t seed, float scale = 1.f) {
  std::mt19937 rng(seed);
  std::uniform_real_distribution<float> uniform(-scale, scale);
  std::vector<float> values(count);
  for (float& value : values) value = uniform(rng);
  return values;
}

struct Both {
  VkDeviceContext& vk;
  ZeContext& ze;
  std::string modules;
  ZeModule module(const char* name) const { return test_value(ZeModule::load(ze, modules + "/" + name + ".bin")); }
};

struct Pair {  // the same floats in a Vulkan and a Level Zero buffer
  Buffer vk;
  ZeBuffer ze;
  Pair(const Both& both, const std::vector<float>& values)
      : vk(test_value(kernel_upload(both.vk, std::span<const float>(values)))),
        ze(test_value(ZeBuffer::create(both.ze, values.size() * 4))) {
    std::memcpy(ze.mapped(), values.data(), values.size() * 4);
  }
};

struct Words {  // the same words in a Vulkan and a Level Zero buffer
  Buffer vk;
  ZeBuffer ze;
  Words(const Both& both, const std::vector<uint32_t>& values)
      : vk(test_value(kernel_upload(both.vk, std::span<const uint32_t>(values)))),
        ze(test_value(ZeBuffer::create(both.ze, values.size() * 4))) {
    std::memcpy(ze.mapped(), values.data(), values.size() * 4);
  }
  void same(const char* what) const {
    test_require(std::memcmp(vk.mapped(), ze.mapped(), vk.size()) == 0, std::string(what) + ": Level Zero differs from Vulkan");
  }
};

inline void same_bits(const Pair& pair, size_t count, const char* what) {
  test_require(std::memcmp(pair.vk.mapped(), pair.ze.mapped(), count * 4) == 0,
               std::string(what) + ": Level Zero differs from Vulkan");
}
}
