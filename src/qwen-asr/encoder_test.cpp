#include "qwen-asr/encoder.hpp"
#include "qwen-asr/config.hpp"
#include "qwen-asr/stem.hpp"
#include "core/test_support.hpp"
#include "format/safetensors.hpp"
#include "ze/kernels.hpp"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <fstream>

namespace {
using namespace zero;
std::vector<uint16_t> read(const std::string& path, size_t count) {
  std::ifstream file(path, std::ios::binary | std::ios::ate);
  test_require(file && file.tellg() == std::streamoff(count * 2), "encoder capture size");
  std::vector<uint16_t> data(count);
  test_require(bool(file.seekg(0).read(reinterpret_cast<char*>(data.data()), std::streamsize(count * 2))),
               "encoder capture");
  return data;
}

void check(ZeContext& ctx, const asr::Encoder& encoder, std::vector<uint16_t> input,
           const std::vector<uint16_t>& expected) {
  const size_t count = input.size();
  const auto rows = uint32_t(count / 896);
  const uint32_t width = encoder.output_width();
  const size_t output_count = size_t(rows) * width;
  test_require(expected.size() == output_count, "output shape");
  auto src = test_value(ZeBuffer::create(ctx, count * 2, ZeMemory::device_unfilled));
  auto dst = test_value(ZeBuffer::create(ctx, output_count * 2 + 64, ZeMemory::device_unfilled));
  auto batch = test_value(ZeBatch::create(ctx, encoder.dispatches(rows)));
  test_require(!encoder.record(batch, src, src, rows), "aliased recording");
  for (auto n : {0u, rows + 1, 65537u, UINT32_MAX})
    test_require(!encoder.record(batch, src, dst, n), "invalid recording");
  test_require(batch.size() == 0, "no partial recording");
  test_ok(encoder.record(batch, src, dst, rows));
  test_require(batch.size() == encoder.dispatches(rows), "dispatch count matches the planned windows");
  test_ok(batch.prepare());
  for (int pass = 0; pass < 2; ++pass) {
    const bool perturb = pass && rows > 104;
    if (perturb) std::fill(input.begin() + 104 * 896, input.end(), 0x4000);
    std::vector<uint16_t> actual(output_count + 32, 0xa5a5);
    test_ok(ctx.copy(src.mapped(), input.data(), src.size()));
    test_ok(ctx.copy(dst.mapped(), actual.data(), dst.size()));
    test_ok(batch.run());
    test_ok(ctx.copy(actual.data(), dst.mapped(), dst.size()));
    size_t errors = 0;
    for (size_t i = 0; i < (perturb ? 104 * width : output_count); ++i)
      if (actual[i] != expected[i]) {
        if (errors < 3)
          std::fprintf(stderr, "rows=%u row=%zu col=%zu got=%04x expected=%04x\n", rows, i / width, i % width,
                       actual[i], expected[i]);
        ++errors;
      }
    test_require(!errors, "encoder residual and window isolation");
    if (perturb)
      test_require(!std::equal(actual.begin() + 104 * width, actual.end() - 32, expected.begin() + 104 * width),
                   "changed suffix");
    test_require(std::all_of(actual.end() - 32, actual.end(), [](auto n) { return n == 0xa5a5; }), "row guard");
  }
}

void compare_grouped(ZeContext& ctx, const asr::Encoder& serial, const asr::Encoder& grouped, uint32_t rows) {
  const size_t count = size_t(rows) * 896;
  const size_t output_count = size_t(rows) * serial.output_width();
  std::vector<uint16_t> input(count), expected(output_count), actual(output_count);
  for (size_t i = 0; i < count; ++i) input[i] = uint16_t(0x3e80 + ((i / 896 + i % 13) % 32));
  auto src = test_value(ZeBuffer::create(ctx, count * 2, ZeMemory::device_unfilled));
  auto a = test_value(ZeBuffer::create(ctx, output_count * 2, ZeMemory::device_unfilled));
  auto b = test_value(ZeBuffer::create(ctx, output_count * 2, ZeMemory::device_unfilled));
  auto first = test_value(ZeBatch::create(ctx, serial.dispatches(rows)));
  auto second = test_value(ZeBatch::create(ctx, grouped.dispatches(rows)));
  test_ok(serial.record(first, src, a, rows));
  test_ok(grouped.record(second, src, b, rows));
  test_require(first.size() == serial.dispatches(rows) && second.size() == grouped.dispatches(rows),
               "grouped dispatch count");
  test_ok(first.prepare());
  test_ok(second.prepare());
  for (int pass = 0; pass < 2; ++pass) {
    if (pass) std::reverse(input.begin(), input.end());
    test_ok(ctx.copy(src.mapped(), input.data(), src.size()));
    test_ok(first.run());
    test_ok(second.run());
    test_ok(ctx.copy(expected.data(), a.mapped(), a.size()));
    test_ok(ctx.copy(actual.data(), b.mapped(), b.size()));
    test_require(actual == expected, "grouped windows match serial BF16 on replay");
  }
}

void check_chain(ZeContext& ctx, const asr::Stem& stem, const asr::Encoder& encoder, const std::string& path,
                 uint32_t frames, const std::vector<uint16_t>& expected) {
  const auto rows = test_value(asr::encoder_rows(frames));
  const auto mel = read(path + ".mel.f32", frames * 128 * 2);
  auto src = test_value(ZeBuffer::create(ctx, mel.size() * 2, ZeMemory::device_unfilled));
  auto hidden = test_value(ZeBuffer::create(ctx, rows * 1792, ZeMemory::device_unfilled));
  auto dst = test_value(ZeBuffer::create(ctx, rows * encoder.output_width() * 2, ZeMemory::device_unfilled));
  auto batch = test_value(ZeBatch::create(ctx, 4 * ((frames + 99) / 100) + encoder.dispatches(rows)));
  test_ok(stem.record(batch, src, hidden, frames));
  test_ok(encoder.record(batch, hidden, dst, rows));
  test_ok(batch.prepare());
  test_ok(ctx.copy(src.mapped(), mel.data(), src.size()));
  test_ok(batch.run());
  std::vector<uint16_t> result(expected.size());
  test_ok(ctx.copy(result.data(), dst.mapped(), dst.size()));
  test_require(result == expected, "single-batch stem to encoder handoff");
}
} // namespace

int main() {
  using namespace zero;
  const auto dir = ze_kernel_directory();
  auto ctx = test_value(ZeContext::create(false));
  test_require(!asr::Encoder::create(*ctx, dir, {}), "missing weights");
  std::array<std::vector<uint16_t>, 10> raw;
  asr::AttentionTensors tensors;
  for (size_t i = 0; i < raw.size(); ++i) {
    raw[i].resize(i >= 2 && i % 2 == 0 ? 896 * 896 : 896);
    tensors[i] = {reinterpret_cast<const uint8_t*>(raw[i].data()), raw[i].size() * 2};
  }
  // Constant V through one off-diagonal output weight and a residual.
  raw[7][61] = 0x4000;
  raw[8][893 * 896 + 61] = 0x3f80;
  auto synthetic = test_value(asr::Encoder::create(*ctx, dir, tensors));
  test_require(!asr::Encoder::create(*ctx, dir, tensors, nullptr, 0), "reject zero windows per group");
  test_require(!asr::Encoder::create(*ctx, dir, tensors, nullptr, 5), "reject excessive windows per group");
  auto grouped = test_value(asr::Encoder::create(*ctx, dir, tensors, nullptr, 4));
  test_require(grouped.scratch_bytes() == 4 * synthetic.scratch_bytes(), "grouped scratch size");
  for (auto rows : {1u, 104u, 105u, 106u, 208u, 209u, 312u, 416u, 417u, 437u})
    compare_grouped(*ctx, synthetic, grouped, rows);
  test_require(grouped.dispatches(208) == 6, "two grouped attention windows");
  test_require(grouped.dispatches(209) == 10, "single row tail stays separate");
  test_require(synthetic.scratch_bytes() == 104 * 896 * 8, "bounded window scratch");
  std::vector<uint16_t> input(105 * 896, 0x3f80), expected = input;
  for (size_t i = 893; i < input.size(); i += 896) expected[i] = 0x4040;
  check(*ctx, synthetic, input, expected);
  auto varying_raw = raw;
  asr::AttentionTensors varying_tensors;
  for (size_t i = 0; i < varying_raw.size(); ++i)
    varying_tensors[i] = {reinterpret_cast<const uint8_t*>(varying_raw[i].data()), varying_raw[i].size() * 2};
  std::fill(varying_raw[0].begin(), varying_raw[0].end(), 0x3f80);
  varying_raw[2][0] = varying_raw[4][0] = varying_raw[6][61 * 896] = 0x3f80;
  auto varying_serial = test_value(asr::Encoder::create(*ctx, dir, varying_tensors));
  auto varying_grouped = test_value(asr::Encoder::create(*ctx, dir, varying_tensors, nullptr, 3));
  compare_grouped(*ctx, varying_serial, varying_grouped, 223);

  test_require(synthetic.dispatches(105) == 8, "four attention dispatches per window");
  test_require(grouped.dispatches(0) == 0 && grouped.dispatches(65537) == 0 &&
                   grouped.dispatches(UINT32_MAX) == 0,
               "invalid row counts do not plan dispatches");
  std::array<std::vector<uint16_t>, 6> weights;
  asr::MlpTensors mlp;
  test_require(!asr::Encoder::create(*ctx, dir, tensors, &mlp), "reject missing MLP weights");
  constexpr size_t sizes[] = {896, 896, 3584 * 896, 3584, 896 * 3584, 896};
  for (size_t i = 0; i < weights.size(); ++i) {
    weights[i].resize(sizes[i]);
    mlp[i] = {reinterpret_cast<const uint8_t*>(weights[i].data()), sizes[i] * 2};
  }
  // The last hidden channel carries GELU(1) from a nonzero norm bias.
  // This checks the final weight pair and the BF16 tie in the residual add.
  weights[1][895] = 0x3f80;
  weights[2].back() = 0x3f80;
  weights[4].back() = 0x3f80;
  weights[5][893] = 0xbf80;
  auto full = test_value(asr::Encoder::create(*ctx, dir, tensors, &mlp));
  auto grouped_full = test_value(asr::Encoder::create(*ctx, dir, tensors, &mlp, 3));
  for (auto rows : {105u, 106u, 208u, 313u, 326u}) compare_grouped(*ctx, full, grouped_full, rows);
  test_require(grouped_full.dispatches(208) == 9, "two grouped block windows");
  test_require(full.scratch_bytes() == 104 * (896 + 3584) * 2, "QKV and MLP share one window");
  test_require(full.dispatches(105) == 14, "seven block dispatches per window");
  for (size_t base = 0; base < input.size(); base += 896) {
    expected[base + 893] = 0x4000;
    expected[base + 895] = 0x3fec;
  }
  check(*ctx, full, input, expected);
  check(*ctx, full, {input.begin(), input.begin() + 896}, {expected.begin(), expected.begin() + 896});
  // Place +2^25, -2^25, +1 across the 1024-channel reduction boundary.
  // The second partial rounds to -2^25, so only the residual survives.
  weights[3][0] = weights[3][1024] = weights[3][1025] = 0x4100; // GELU(8) = 8
  weights[4][0] = 0x4a80;
  weights[4][1024] = 0xca80;
  weights[4][1025] = 0x3e00;
  auto cancellation = test_value(asr::Encoder::create(*ctx, dir, tensors, &mlp));
  check(*ctx, cancellation, {input.begin(), input.begin() + 2 * 896},
        {expected.begin(), expected.begin() + 2 * 896});
  const char* model = std::getenv("ZERO_ASR_TEST_MODEL");
  const char* reference = std::getenv("ZERO_ASR_STEM_REFERENCE");
  if (model && reference) {
    auto [stem, encoder] = [&] {
      auto file = test_value(SafeTensorsFile::open(std::string(model) + "/model.safetensors"));
      return std::pair{test_value(asr::Stem::create(*ctx, dir, test_value(asr::stem_tensors(file)))),
                       test_value(asr::Encoder::load(*ctx, dir, file, asr::EncoderStage::attention))};
    }();
    auto block = [&] {
      auto file = test_value(SafeTensorsFile::open(std::string(model) + "/model.safetensors"));
      return test_value(asr::Encoder::load(*ctx, dir, file, asr::EncoderStage::block));
    }();
    auto tower = [&] {
      auto file = test_value(SafeTensorsFile::open(std::string(model) + "/model.safetensors"));
      return test_value(asr::Encoder::load(*ctx, dir, file, asr::EncoderStage::tower));
    }();
    auto grouped_tower = [&] {
      auto file = test_value(SafeTensorsFile::open(std::string(model) + "/model.safetensors"));
      return test_value(asr::Encoder::load(*ctx, dir, file, asr::EncoderStage::tower, 4));
    }();
    test_require(tower.scratch_bytes() == full.scratch_bytes(), "one shared workspace for all 18 layers");
    test_require(tower.dispatches(105) == 2 * (18 * 7 + 3), "two complete encoder windows");
    test_require(tower.output_width() == 1024, "decoder embedding width");
    for (uint32_t frames : {1u, 8u, 9u, 99u, 100u, 101u, 201u, 246u, 799u, 800u, 801u, 1100u}) {
      const auto path = std::string(reference) + "/" + std::to_string(frames);
      const size_t count = test_value(asr::encoder_rows(frames)) * 896;
      const auto target = read(path + ".attention.bf16", count);
      check(*ctx, encoder, read(path + ".rows.bf16", count), target);
      check_chain(*ctx, stem, encoder, path, frames, target);
      const auto final = read(path + ".block.bf16", count);
      check(*ctx, block, read(path + ".rows.bf16", count), final);
      check_chain(*ctx, stem, block, path, frames, final);
      const auto projected = read(path + ".tower.bf16", count / 896 * 1024);
      check(*ctx, tower, read(path + ".rows.bf16", count), projected);
      check_chain(*ctx, stem, tower, path, frames, projected);
      if (frames == 801 || frames == 1100) {
        check(*ctx, grouped_tower, read(path + ".rows.bf16", count), projected);
        check_chain(*ctx, stem, grouped_tower, path, frames, projected);
      }
      std::fprintf(stderr, "frames=%u exact attention, first block and complete tower\n", frames);
    }
  }
}
