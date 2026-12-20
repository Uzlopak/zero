#include "core/test_support.hpp"
#include "qwen-vl/attention_interleaved.hpp"
#include "qwen-vl/layer_norm_pack.hpp"
#include "qwen-vl/vision_rope.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <vector>

using namespace zero;
using namespace zero::vl;

int main(int argc, char** argv) {
  test_require(argc == 2, "usage: packed_attention_test KERNELS");
  auto ctx = test_value(ZeContext::create(false));
  const auto load = [&](const char* name) { return test_value(Qwen4ZeKernel::load(*ctx, argv[1], name)); };
  auto old_norm = load("vl_layer_norm_pack"), norm = load("vl_norm_pack256");
  auto rope = load("vl_vision_rope_joint"), interleave = load("vl_attention_interleave_nr");
  auto old = load("vl_attention_interleaved_qslm"), pack = load("vl_attn_projection_pack");
  auto joint = load("vl_rope_interleave"), attention = load("vl_attention_packed_out");
  for (const auto* kernel : {&norm.kernel, &joint.kernel, &attention.kernel})
    test_require(kernel->info().subgroup_size == 8 && !kernel->info().spill_bytes && !kernel->info().private_bytes,
                 "spill-free SIMD8");
  const auto alloc = [&](size_t bytes) {
    return test_value(ZeBuffer::create(*ctx, bytes, ZeMemory::device_unfilled));
  };
  auto scale = alloc(1152 * 4), bias = alloc(1152 * 4);
  for (auto grid : {VisionGrid{8, 1}, VisionGrid{2, 5}, VisionGrid{5, 2}, VisionGrid{8, 4}, VisionGrid{11, 3}}) {
    const uint32_t rows = grid.width * grid.height * 4, count = rows * 1152;
    auto qkv = alloc(count * 12), workspace = alloc(((rows + 127) / 128) * 622592);
    auto out = alloc(count * 4), expected = alloc(count * 2), storage = alloc(count * 2 + 128);
    auto actual = test_value(ZeBuffer::view(storage, 64, count * 2));
    std::vector<uint32_t> guard(storage.size() / 4, 0xdeadbeef);
    std::vector<uint16_t> reference(count), observed(count);
    std::vector<float> input(count * 3);
    for (size_t i = 0; i < input.size(); ++i) input[i] = float(int((i * 7937 + i / 37) % 4093) - 2046) / 1537.f;
    test_ok(ctx->copy(storage.mapped(), guard.data(), storage.size()));
    test_ok(ctx->copy(qkv.mapped(), input.data(), qkv.size()));
    test_ok(ctx->copy(scale.mapped(), input.data(), scale.size()));
    test_ok(ctx->copy(bias.mapped(), input.data() + 1152, bias.size()));
    auto norms = test_value(ZeBatch::create(*ctx, 2));
    test_ok(record_layer_norm_pack(*ctx, norms, old_norm.kernel, grid, qkv, scale, bias, expected));
    test_ok(record_layer_norm_pack(*ctx, norms, norm.kernel, grid, qkv, scale, bias, actual));
    test_ok(norms.prepare());
    test_ok(norms.run());
    const auto compare = [&](const char* message) {
      test_ok(ctx->copy(reference.data(), expected.mapped(), expected.size()));
      test_ok(ctx->copy(observed.data(), actual.mapped(), actual.size()));
      test_require(observed == reference, message);
    };
    compare("logical 16-lane reduction order");

    auto separate = test_value(ZeBatch::create(*ctx, 4));
    test_ok(record_vision_rope(*ctx, separate, rope.kernel, grid, qkv));
    test_ok(
        record_attention_interleaved(*ctx, separate, interleave.kernel, old.kernel, grid, qkv, workspace, out));
    test_ok(separate.add("pack", pack.kernel, {(count / 2 + 127) / 128, 1, 1}, {128, 1, 1},
                         {out, expected, ZeArg::u32(count / 2)}));
    test_ok(separate.prepare());
    auto fused = test_value(ZeBatch::create(*ctx, 2));
    auto short_out = test_value(ZeBuffer::view(actual, 0, actual.size() - 2));
    test_require(!record_attention_interleaved(*ctx, fused, joint.kernel, attention.kernel, grid, qkv, workspace,
                                               short_out),
                 "short packed output");
    test_ok(
        record_attention_interleaved(*ctx, fused, joint.kernel, attention.kernel, grid, qkv, workspace, actual));
    test_ok(fused.prepare());
    std::vector<uint32_t> poison(workspace.size() / 4, 0xdeadbeef);
    for (int pass = 0; pass < 2; ++pass) {
      if (pass) std::reverse(input.begin(), input.end());
      test_ok(ctx->copy(qkv.mapped(), input.data(), qkv.size()));
      test_ok(separate.run());
      test_ok(ctx->copy(qkv.mapped(), input.data(), qkv.size()));
      test_ok(ctx->copy(workspace.mapped(), poison.data(), workspace.size()));
      test_ok(fused.run());
      compare("fused rotation, interleave and packed attention");
    }
    test_ok(ctx->copy(guard.data(), storage.mapped(), storage.size()));
    for (size_t i = 0; i < 16; ++i)
      test_require(guard[i] == 0xdeadbeef && guard[guard.size() - 1 - i] == 0xdeadbeef, "packed output guard");
  }
}
