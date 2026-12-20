#include "qwen-asr/encoder.hpp"
#include "format/safetensors.hpp"
#include <algorithm>
#include <bit>
#include <chrono>
#include <cstdint>
#include <format>
#include <iostream>
#include <string_view>
#include <vector>

namespace {
using namespace zero;
constexpr size_t guard_words = 32;
constexpr uint16_t guard = 0xa5a5;

struct Arm {
  const asr::Encoder& encoder;
  ZeBuffer output;
  ZeBatch batch;
};

[[nodiscard]] Result<Arm> make_arm(ZeContext& ctx, const asr::Encoder& encoder,
                                   const ZeBuffer& input, uint32_t rows) {
  ZERO_ASSIGN(output, ZeBuffer::create(ctx, (size_t(rows) * encoder.output_width() + guard_words) * 2,
                                       ZeMemory::device_unfilled));
  ZERO_ASSIGN(batch, ZeBatch::create(ctx, encoder.dispatches(rows)));
  ZERO_CHECK(encoder.record(batch, input, output, rows));
  if (batch.size() != encoder.dispatches(rows)) return failure("encoder dispatch count mismatch");
  ZERO_CHECK(batch.prepare());
  return Arm{encoder, std::move(output), std::move(batch)};
}

[[nodiscard]] Result<double> sample(ZeContext& ctx, Arm& arm, std::vector<uint16_t>& result) {
  std::fill(result.begin(), result.end(), guard);
  ZERO_CHECK(ctx.copy(arm.output.mapped(), result.data(), arm.output.size()));
  const auto begin = std::chrono::steady_clock::now();
  ZERO_CHECK(arm.batch.run());
  const double ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - begin).count();
  ZERO_CHECK(ctx.copy(result.data(), arm.output.mapped(), arm.output.size()));
  if (!std::all_of(result.end() - guard_words, result.end(), [](uint16_t value) { return value == guard; }))
    return failure("encoder wrote beyond the output rows", ErrorCode::validation);
  return ms;
}

[[nodiscard]] Status compare(ZeContext& ctx, const asr::Encoder& serial_encoder, const asr::Encoder& grouped_encoder,
                             uint32_t rows, uint32_t group, uint32_t runs) {
  std::vector<uint16_t> input(size_t(rows) * 896);
  for (size_t i = 0; i < input.size(); ++i) {
    // Vary both row and channel, with finite BF16 values near the stem's scale.
    const int value = int((i * 73 + (i / 896) * 191 + (i / 896 / 104) * 313) % 2049) - 1024;
    input[i] = uint16_t(std::bit_cast<uint32_t>(float(value) / 1024.0f) >> 16);
  }
  ZERO_ASSIGN(device_input, ZeBuffer::create(ctx, input.size() * 2, ZeMemory::device_unfilled));
  ZERO_CHECK(ctx.copy(device_input.mapped(), input.data(), device_input.size()));
  ZERO_ASSIGN(serial, make_arm(ctx, serial_encoder, device_input, rows));
  ZERO_ASSIGN(grouped, make_arm(ctx, grouped_encoder, device_input, rows));
  if (serial.encoder.output_width() != grouped.encoder.output_width()) return failure("output width mismatch");
  const size_t count = size_t(rows) * serial.encoder.output_width();
  std::vector<uint16_t> a(count + guard_words), b(count + guard_words), reference;
  for (uint32_t iteration = 0; iteration <= runs; ++iteration) {
    double serial_ms, grouped_ms;
    if (iteration % 2 == 0) {
      ZERO_ASSIGN(first, sample(ctx, serial, a));
      ZERO_ASSIGN(second, sample(ctx, grouped, b));
      serial_ms = first;
      grouped_ms = second;
    } else {
      ZERO_ASSIGN(first, sample(ctx, grouped, b));
      ZERO_ASSIGN(second, sample(ctx, serial, a));
      grouped_ms = first;
      serial_ms = second;
    }
    if (a != b) {
      const auto mismatch = std::mismatch(a.begin(), a.end(), b.begin());
      const size_t index = size_t(mismatch.first - a.begin());
      return failure(std::format("rows={} output mismatch at row {} channel {}: serial={:04x} grouped={:04x}",
                                 rows, index / serial.encoder.output_width(), index % serial.encoder.output_width(),
                                 *mismatch.first, *mismatch.second), ErrorCode::validation);
    }
    if (!iteration) reference = a;
    else if (a != reference) return failure("encoder output changed between runs", ErrorCode::validation);
    const auto emit = [&](std::string_view arm, const Arm& measured, double ms) {
      std::cout << std::format("{},{},{},{},{},{},{},{:.6f}\n", rows, group, iteration ? "run" : "warmup",
                               iteration ? iteration - 1 : 0, arm, measured.encoder.dispatches(rows), measured.encoder.scratch_bytes(), ms);
    };
    emit("serial", serial, serial_ms);
    emit("grouped", grouped, grouped_ms);
  }
  std::cerr << std::format("rows={} serial_scratch_bytes={} grouped_scratch_bytes={}\n", rows,
                           serial.encoder.scratch_bytes(), grouped.encoder.scratch_bytes());
  return {};
}

[[nodiscard]] Status run(int argc, char** argv) {
  if (argc < 6) return failure("usage: asr_encoder_windows_bench KERNELS MODEL RUNS GROUP ROWS [ROWS ...]");
  ZERO_ASSIGN(runs, parse_number<uint32_t>(argv[3], "runs"));
  ZERO_ASSIGN(group, parse_number<uint32_t>(argv[4], "group"));
  if (!runs || runs > 1000) return failure("runs must be between 1 and 1000");
  if (group < 2 || group > asr::Encoder::max_windows_per_group)
    return failure(std::format("group must be between 2 and {}", asr::Encoder::max_windows_per_group));
  std::vector<uint32_t> row_counts;
  for (int i = 5; i < argc; ++i) {
    ZERO_ASSIGN(rows, parse_number<uint32_t>(argv[i], "rows"));
    if (!rows || rows > 65536) return failure("rows must be between 1 and 65536");
    row_counts.push_back(rows);
  }
  ZERO_ASSIGN(file, SafeTensorsFile::open(argv[2]));
  ZERO_ASSIGN(ctx, ZeContext::create(false));
  ZERO_ASSIGN(serial, asr::Encoder::load(*ctx, argv[1], file, asr::EncoderStage::tower, 1));
  ZERO_ASSIGN(grouped, asr::Encoder::load(*ctx, argv[1], file, asr::EncoderStage::tower, group));
  std::cout << "rows,group,phase,sample,arm,dispatches,scratch_bytes,ms\n";
  for (const auto rows : row_counts) ZERO_CHECK(compare(*ctx, serial, grouped, rows, group, runs));
  return {};
}
} // namespace

int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) std::cerr << "asr_encoder_windows_bench: " << status.error().message << '\n';
  return status ? 0 : 1;
}
