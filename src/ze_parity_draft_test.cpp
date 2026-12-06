// The Level Zero draft glue kernel against shaders/qwen35_draft.comp: every pass must give the same bits.
// argv[1] is the directory of assembled Level Zero modules.
#include "qwen35_step.hpp"
#include "ze_parity.hpp"

namespace {
using namespace zero;
using namespace zero::parity;

constexpr uint32_t kWidth = 256, kVocab = 40, kTokens = 3;

struct Words {  // the same words in a Vulkan and a Level Zero buffer
  Buffer vk;
  ZeBuffer ze;
  Words(const Both& both, const std::vector<uint32_t>& values)
      : vk(test_value(kernel_upload(both.vk, std::span<const uint32_t>(values)))),
        ze(test_value(ZeBuffer::create(both.ze, values.size() * 4))) {
    std::memcpy(ze.mapped(), values.data(), values.size() * 4);
  }
  void same(const char* what) const {
    test_require(std::memcmp(vk.mapped(), ze.mapped(), vk.size()) == 0, std::string("draft ") + what + ": Level Zero differs from Vulkan");
  }
};
std::vector<uint32_t> bits(const std::vector<float>& values) {
  std::vector<uint32_t> words(values.size());
  std::memcpy(words.data(), values.data(), values.size() * 4);
  return words;
}

void draft(const Both& both, uint32_t flags, bool matching) {
  auto module = both.module("draft");
  auto kernel = test_value(module.kernel("draft"));
  test_require(kernel.info().spill_bytes == 0, "draft spills");
  std::mt19937 rng(600 + flags);
  const uint32_t extra = 2;
  std::vector<uint32_t> payload(size_t(kVocab) * kWidth / 4), scales(size_t(kVocab) * kWidth / 64), ids(16);
  for (auto& w : payload) w = rng();
  auto half = [&] { return (8u + rng() % 8u) << 10 | (rng() & 0x3FFu); };
  for (auto& s : scales) s = half() | (half() << 16);
  for (auto& id : ids) id = rng() % kVocab;
  std::vector<uint32_t> result{ids[5], ids[6], 7u, 9u};
  if (!matching) result[1] = (ids[6] + 1) % kVocab;
  const Qwen35Step step{7, kTokens, 1e-6f, 1e7f};
  const Buffer vk_step = test_value(kernel_upload(both.vk, std::span<const Qwen35Step>(&step, 1)));
  auto ze_step = test_value(ZeBuffer::create(both.ze, sizeof step));
  std::memcpy(ze_step.mapped(), &step, sizeof step);
  Words pay(both, payload), sc(both, scales), token_weight(both, bits(noise(kWidth, 601, 2.f))),
      state_weight(both, bits(noise(kWidth, 602, 2.f))), rows(both, bits(noise(size_t(kTokens) * kWidth, 603, 3.f))),
      res(both, result), pre(both, std::vector<uint32_t>(16, 0));
  struct Run { Words joined, carry, ids, commit, catch_up; };
  Run run{{both, std::vector<uint32_t>(size_t(kTokens) * 2 * kWidth, 0)}, {both, bits(noise(kWidth, 604, 1.f))}, {both, ids},
          {both, std::vector<uint32_t>(4, 0)}, {both, std::vector<uint32_t>(4, 0)}};
  const auto dispatch = [&](uint32_t mode, uint32_t groups, std::initializer_list<KernelBinding> bindings) {
    auto vulkan = test_value(KernelBatch::create(both.vk, 1));
    test_ok(vulkan.add("draft", "qwen35_draft", {kTokens, kWidth, kVocab, extra, mode | flags}, {groups, 1, 1}, bindings));
    test_ok(vulkan.prepare()); test_ok(vulkan.run());
    auto level_zero = test_value(ZeBatch::create(both.ze, 1));
    test_ok(level_zero.add("draft", kernel, {groups, 1, 1}, {128, 1, 1},
        {run.ids.ze, pay.ze, sc.ze, run.joined.ze, token_weight.ze, state_weight.ze, run.carry.ze, rows.ze, res.ze,
         run.commit.ze, ze_step, run.catch_up.ze, ZeArg::u32(kWidth), ZeArg::u32(kVocab), ZeArg::u32(extra),
         ZeArg::u32(flags), ZeArg::u32(mode)}));
    test_ok(level_zero.prepare()); test_ok(level_zero.run());
  };
  dispatch(0, kTokens, {{0, run.ids.vk}, {1, pay.vk}, {2, sc.vk}, {3, run.joined.vk, true}, {4, token_weight.vk},
                        {5, state_weight.vk}, {6, run.carry.vk}, {7, rows.vk}, {10, vk_step}});
  run.joined.same("join");
  dispatch(1, 1, {{0, run.ids.vk, true}, {8, res.vk}, {10, vk_step}});
  run.ids.same("store");
  dispatch(2, (kWidth + 127) / 128, {{6, run.carry.vk, true}, {7, rows.vk}, {10, vk_step}});
  run.carry.same("keep");
  dispatch(3, 1, {{0, run.ids.vk}, {8, res.vk}, {9, run.commit.vk, true}, {10, vk_step}, {11, run.catch_up.vk, true}});
  run.commit.same("commit");
  run.catch_up.same("redo step");
}
}

int main(int argc, char** argv) {
  test_require(argc == 2, "usage: ze_parity_draft_test <module directory>");
  auto vk = test_value(VkDeviceContext::create(false));
  auto ze = test_value(ZeContext::create());
  const Both both{vk, *ze, argv[1]};
  for (uint32_t flags : {0u, 4u}) for (bool matching : {true, false}) draft(both, flags, matching);
}
