#include "qwen-vl/vision_fixtures.hpp"
#include "qwen-vl/decode.hpp"
#include "qwen-vl/grid.hpp"
#include <algorithm>
#include <chrono>
#include <iomanip>
#include <iostream>

namespace {
using namespace zero;
using namespace zero::vl;
using Clock = std::chrono::steady_clock;
using Nanoseconds = std::chrono::duration<double, std::nano>;

constexpr std::string_view kUsage =
    "usage: vision_decode_bench [--repetitions N] [--context N] [--] IMAGE [IMAGE ...]";

struct WorkspaceStats {
  size_t peak_live = 0, peak_reserved = 0;
  size_t pixel_growths = 0, scratch_growths = 0;

  void observe(const DecodeWorkspace& workspace, size_t prior_pixels, size_t prior_scratch) {
    peak_live = std::max(peak_live, workspace.pixels.size() + workspace.scratch.size());
    peak_reserved = std::max(peak_reserved, workspace.pixels.capacity() + workspace.scratch.capacity());
    pixel_growths += workspace.pixels.capacity() > prior_pixels;
    scratch_growths += workspace.scratch.capacity() > prior_scratch;
  }
};

struct ImageLayout {
  ImageHeader header;
  uint32_t channels;
  size_t stride, pixel_bytes;

  bool operator==(const ImageLayout&) const = default;
};

ImageLayout layout_of(const PixelView& image) {
  return {image.header, image.channels, image.stride, image.pixels.size()};
}

void report_times(std::string_view stage, std::vector<double>& times, uint32_t calls_per_sample,
                  uint64_t pixels) {
  std::ranges::sort(times);
  const auto middle = times.size() / 2;
  const double median = (times[middle] + times[(times.size() - 1) / 2]) / 2.0;
  const auto p90 = times.size() - times.size() / 10 - 1;
  std::cout << stage << " samples=" << times.size() << " calls_per_sample=" << calls_per_sample
            << " min_ns=" << times.front() << " median_ns=" << median
            << " p90_ns=" << times[p90] << " max_ns=" << times.back();
  if (pixels) std::cout << " median_ns_per_pixel=" << median / static_cast<double>(pixels);
}

[[nodiscard]] Status bench_decode(std::span<const uint8_t> bytes, ImageLabels labels, uint32_t repetitions,
                                  const ImageLayout& expected, bool reuse) {
  std::vector<double> times;
  times.reserve(repetitions);
  DecodeWorkspace reusable;
  WorkspaceStats stats;
  if (reuse) {
    ZERO_CHECK(decode_image(bytes, reusable, labels));
    stats.observe(reusable, 0, 0);
  }
  const auto initial_stats = stats;
  for (uint32_t i = 0; i < repetitions; ++i) {
    DecodeWorkspace empty;
    auto& workspace = reuse ? reusable : empty;
    const auto prior_pixels = workspace.pixels.capacity(), prior_scratch = workspace.scratch.capacity();
    const auto start = Clock::now();
    auto image = decode_image(bytes, workspace, labels);
    const Nanoseconds elapsed = Clock::now() - start;
    if (!image) return std::unexpected(std::move(image.error()));
    if (layout_of(*image) != expected)
      return failure("image layout changed between benchmark runs", ErrorCode::validation);
    times.push_back(elapsed.count());
    stats.observe(workspace, prior_pixels, prior_scratch);
  }
  report_times(reuse ? "decode_reused_workspace" : "decode_empty_workspace", times, 1,
               uint64_t(expected.header.width) * expected.header.height);
  std::cout << " peak_workspace_live_bytes=" << stats.peak_live
            << " peak_workspace_reserved_bytes=" << stats.peak_reserved
            << " retained_workspace_bytes=" << reusable.pixels.capacity() + reusable.scratch.capacity()
            << " setup_pixel_growths=" << initial_stats.pixel_growths
            << " setup_scratch_growths=" << initial_stats.scratch_growths
            << " timed_pixel_growths=" << stats.pixel_growths - initial_stats.pixel_growths
            << " timed_scratch_growths=" << stats.scratch_growths - initial_stats.scratch_growths << '\n';
  return {};
}

[[nodiscard]] Status bench_grid(const ImageHeader& header, uint32_t context, uint32_t repetitions) {
  constexpr uint32_t kCallsPerSample = 256;
  ZERO_ASSIGN(expected, image_grid(header.width, header.height, context));
  const uint64_t expected_cells = uint64_t(expected.width) * expected.height;
  std::vector<double> times;
  times.reserve(repetitions);
  for (uint32_t sample = 0; sample < repetitions; ++sample) {
    uint64_t cells = 0;
    const auto start = Clock::now();
    for (uint32_t i = 0; i < kCallsPerSample; ++i) {
      ZERO_ASSIGN(grid, image_grid(header.width, header.height, context));
      cells += uint64_t(grid.width) * grid.height;
    }
    const Nanoseconds elapsed = Clock::now() - start;
    if (cells != kCallsPerSample * expected_cells)
      return failure("image pad count changed between grid benchmark runs", ErrorCode::validation);
    times.push_back(elapsed.count() / kCallsPerSample);
  }
  report_times("image_grid", times, kCallsPerSample, 0);
  std::cout << " context=" << context << " grid=" << expected.width << 'x' << expected.height
            << " image_pads=" << expected_cells << '\n';
  return {};
}

[[nodiscard]] Status bench_image(const char* path, uint32_t context, uint32_t repetitions) {
  ZERO_ASSIGN(bytes, vision_fixture(path));
  const ImageLabels labels{.filename = path, .mime_type = {}};
  ImageLayout layout{};
  {
    DecodeWorkspace preview;
    ZERO_ASSIGN(image, decode_image(bytes, preview, labels));
    const auto formats = image_formats();
    const auto format = std::ranges::find(formats, image.header.format, &ImageFormatInfo::format);
    if (format == formats.end()) return failure("decoded image format is missing from the format table", ErrorCode::internal);
    layout = layout_of(image);
    std::cout << "image=" << std::quoted(path) << " format=" << format->name << " width=" << layout.header.width
              << " height=" << layout.header.height << " channels=" << layout.channels << " stride_bytes=" << layout.stride
              << " compressed_bytes=" << bytes.size() << " pixel_bytes=" << layout.pixel_bytes << '\n';
  }
  ZERO_CHECK(bench_decode(bytes, labels, repetitions, layout, false));
  ZERO_CHECK(bench_decode(bytes, labels, repetitions, layout, true));
  return bench_grid(layout.header, context, repetitions);
}

[[nodiscard]] Status run(int argc, char** argv) {
  uint32_t repetitions = 30, context = 1024;
  std::vector<const char*> paths;
  bool parse_options = true;
  for (int i = 1; i < argc; ++i) {
    const std::string_view arg = argv[i];
    if (parse_options && arg == "--help") {
      std::cout << kUsage << '\n';
      return {};
    }
    if (parse_options && arg == "--") {
      parse_options = false;
    } else if (parse_options && (arg == "--repetitions" || arg == "--context")) {
      if (++i == argc) return failure(std::string(kUsage));
      ZERO_ASSIGN(value, parse_number<uint32_t>(argv[i], arg));
      if (!value) return failure(std::string(arg) + " must be positive");
      (arg == "--repetitions" ? repetitions : context) = value;
    } else {
      if (parse_options && arg.starts_with('-')) return failure(std::string(kUsage));
      paths.push_back(argv[i]);
    }
  }
  if (paths.empty()) return failure(std::string(kUsage));
  std::cout << std::fixed << std::setprecision(2);
  for (const auto* path : paths) {
    auto status = bench_image(path, context, repetitions);
    if (!status) return failure(std::string(path) + " (" + status.error().message + ")",
                                status.error().code, status.error().native_code);
  }
  return {};
}
}

int main(int argc, char** argv) {
  const auto status = run(argc, argv);
  if (!status) {
    std::cerr << status.error().message << '\n';
    return 1;
  }
  return 0;
}
