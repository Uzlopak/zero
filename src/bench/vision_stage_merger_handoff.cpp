// Development-only timing of three handoffs using captured merger rows.
#include "model/vision.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"
#include <chrono>
#include <cstring>
#include <fstream>
#include <iostream>
#include <iterator>

namespace {
using namespace zero;
using Clock = std::chrono::steady_clock;
[[nodiscard]] Result<std::vector<float>> read_rows(const char* path) {
  std::ifstream in(path, std::ios::binary | std::ios::ate);
  if (!in) return failure("cannot open captured rows", ErrorCode::io);
  const auto size = in.tellg();
  if (size <= 0 || size % (2048 * sizeof(float))) return failure("invalid row capture");
  std::vector<float> rows(size_t(size) / sizeof(float));
  in.seekg(0);
  if (!in.read(reinterpret_cast<char*>(rows.data()), size)) return failure("cannot read captured rows", ErrorCode::io);
  return rows;
}
[[nodiscard]] Result<ZeBuffer> buffer(ZeContext& ctx, size_t bytes) {
  return ZeBuffer::create(ctx, bytes, ZeMemory::device_unfilled);
}
[[nodiscard]] Status run(int argc, char** argv) {
  if (argc != 3 && argc != 4) return failure("usage: vision_stage KERNELS ROWS_F32 [reverse]");
  const bool reverse = argc == 4 && std::string_view(argv[3]) == "reverse";
  if (argc == 4 && !reverse) return failure("expected reverse");
  ZERO_ASSIGN(rows, read_rows(argv[2]));
  const auto count = uint32_t(rows.size() / 2048);
  if (count != 300 && count != 1024) return failure("expected 300 or 1024 rows");
  ZERO_ASSIGN(decoder, ZeContext::create());
  ZERO_ASSIGN(kernel, Qwen4ZeKernel::load(*decoder, argv[1], "vision_embed"));
  const size_t bytes = rows.size() * sizeof(float);
  ZERO_ASSIGN(shared_rows, buffer(*decoder, bytes));
  ZERO_ASSIGN(input, buffer(*decoder, bytes));
  ZERO_ASSIGN(output, buffer(*decoder, bytes));
  ZERO_ASSIGN(positions, buffer(*decoder, count * sizeof(VisionPosition)));
  ZERO_ASSIGN(step, buffer(*decoder, sizeof(uint32_t)));
  std::vector<VisionPosition> map(count);
  for (uint32_t i = 0; i < count; ++i) map[i] = {0, 0, 0, i + 1};
  const uint32_t zero = 0;
  ZERO_CHECK(decoder->copy(positions.mapped(), map.data(), map.size() * sizeof(map[0])));
  ZERO_CHECK(decoder->copy(step.mapped(), &zero, sizeof(zero)));
  ZERO_CHECK(decoder->copy(shared_rows.mapped(), rows.data(), bytes));
  ZERO_ASSIGN(batch, ZeBatch::create(*decoder, 1));
  auto u = ZeArg::u32;
  ZERO_CHECK(batch.add("vision_embed", kernel.kernel, {16, count, 1}, {128, 1, 1},
                       {output, input, positions, step, u(2048), u(1)}));
  ZERO_CHECK(batch.prepare());
  ZERO_ASSIGN(direct, ZeBatch::create(*decoder, 1));
  ZERO_CHECK(direct.add("vision_embed", kernel.kernel, {16, count, 1}, {128, 1, 1},
                        {output, shared_rows, positions, step, u(2048), u(1)}));
  ZERO_CHECK(direct.prepare());
  std::vector<float> transfer(rows.size()), check(rows.size());
  std::cout << "mode,sample,rows,microseconds,bytes_copied\n";
  // Rotating the order reduces drift; the readback verifies the actual overlay outside the timer.
  for (int sample = 0; sample < 31; ++sample) {
    for (int turn = 0; turn < 3; ++turn) {
      const int mode = (sample + (reverse ? 3 - turn : turn)) % 3;
      const auto begin = Clock::now();
      if (mode == 0) {
        ZERO_CHECK(decoder->copy(transfer.data(), shared_rows.mapped(), bytes));
        ZERO_CHECK(decoder->copy(input.mapped(), transfer.data(), bytes));
      } else if (mode == 1) {
        ZERO_CHECK(decoder->copy(input.mapped(), shared_rows.mapped(), bytes));
      }
      if (mode == 2) ZERO_CHECK(direct.run());
      else ZERO_CHECK(batch.run());
      const auto end = Clock::now();
      ZERO_CHECK(decoder->copy(check.data(), output.mapped(), bytes));
      if (std::memcmp(check.data(), rows.data(), bytes)) return failure("overlay differs from captured rows", ErrorCode::validation);
      const double us = std::chrono::duration<double, std::micro>(end - begin).count();
      std::cout << (mode == 0 ? "host_roundtrip" : mode == 1 ? "device_copy" : "direct") << ',' << sample << ','
                << count << ',' << us << ',' << bytes * (mode == 0 ? 2 : mode == 1 ? 1 : 0) << '\n';
    }
  }
  return {};
}
}
int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) std::cerr << status.error().message << '\n';
  return status ? 0 : 1;
}
