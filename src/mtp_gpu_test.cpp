#include "mtp_gpu.hpp"
#include "mtp_reference.hpp"
#include "mtp_test_support.hpp"
#include "q8_codec.hpp"

#include <algorithm>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <thread>
#include <unistd.h>

namespace zero {
namespace {
using mtp_test::half_value;
using mtp_test::read;
constexpr uint32_t kPositions = 64, kWindow = 16;

// The released weights with a short window, so that the local layers drop
// context and their cache ring wraps.
struct ShortWindow {
  std::string directory, path;
  explicit ShortWindow(const std::string& weights) {
    char pattern[] = "/tmp/zero-mtp-gpu-XXXXXX";
    test_require(mkdtemp(pattern) != nullptr, "temporary directory");
    directory = pattern;
    path = directory + "/mtp.safetensors";
    test_require(symlink(std::filesystem::absolute(weights).c_str(), path.c_str()) == 0, "weight link");
    std::ofstream(directory + "/config.json")
        << "{\"mtp_config\":{\"sliding_window_size\":" << kWindow << "}}";
  }
  ~ShortWindow() {
    std::error_code ignored;
    std::filesystem::remove_all(directory, ignored);
  }
};

struct Harness {
  VkDeviceContext& ctx;
  const GgufFile& file;
  const ModelConfig& target;
  MtpDrafter& gpu;
  MtpReference& cpu;
  KernelBatch batch;
  std::array<Buffer, kMtpTaps> taps;
  Buffer step;
  std::mt19937 rng{29};

  // One target submission of random tapped features on both sides.
  void ingest(uint32_t start, uint32_t rows) {
    const uint32_t h = gpu.config().hidden;
    std::normal_distribution<float> normal;
    std::vector<float> features(size_t(rows) * kMtpTaps * h);
    for (uint32_t row = 0; row < rows; ++row)
      for (uint32_t tap = 0; tap < kMtpTaps; ++tap)
        for (uint32_t i = 0; i < h; ++i) {
          const float value = normal(rng) * float(1 + tap);
          features[(size_t(row) * kMtpTaps + tap) * h + i] = value;
          taps[tap].data<float>()[size_t(row) * h + i] = value;
        }
    step.data<uint32_t>()[0] = start;
    step.data<uint32_t>()[1] = rows;
    test_ok(batch.run());
    test_ok(cpu.ingest(features, start));
  }

  std::span<const uint8_t> tensor(std::string_view name) const {
    const auto found = std::ranges::find(file.tensors(), name, &GgufTensor::name);
    test_require(found != file.tensors().end(), "missing target tensor");
    return {file.data() + found->byte_offset, found->byte_size};
  }

  std::vector<float> embedding(uint32_t token) const {
    const uint32_t h = gpu.config().hidden;
    const size_t row = test_value(q8_row_bytes(h));
    std::vector<float> out(h);
    test_ok(q8_decode_row(tensor("token_embd.weight").subspan(token * row, row), out));
    const auto norm = tensor("token_embd_norm.weight");
    double squares = 0;
    for (const float v : out) squares += double(v) * v;
    const float inverse = float(1.0 / std::sqrt(squares / h + target.epsilon));
    for (uint32_t i = 0; i < h; ++i) {
      float weight;
      std::memcpy(&weight, norm.data() + 4 * i, sizeof(weight));
      out[i] *= inverse * weight;
    }
    return out;
  }

  MtpReference::Head head() const {
    const auto raw = tensor("output.weight");
    const size_t row = test_value(q8_row_bytes(gpu.config().hidden));
    // The head has 201024 rows; every core scores its own range of tokens.
    return [raw, row](std::span<const float> x) {
      std::vector<float> logits(raw.size() / row);
      const size_t workers = std::max(1u, std::thread::hardware_concurrency());
      const size_t share = (logits.size() + workers - 1) / workers;
      std::vector<std::jthread> threads;
      for (size_t first = 0; first < logits.size(); first += share)
        threads.emplace_back([&, first] {
          for (size_t token = first; token < std::min(logits.size(), first + share); ++token)
            logits[token] = test_value(q8_dot_row(raw.subspan(token * row, row), x));
        });
      threads.clear();
      return logits;
    };
  }
};

float worst_error(std::span<const float> actual, std::span<const float> expected) {
  return test_value(kernel_max_error(actual, expected));
}

void require_close(const std::string& name, float error, float limit = 1e-2f) {
  std::cout << "  " << name << " max_abs_err=" << error << '\n';
  test_ok(require_kernel_accuracy(name, error, limit));
}

void check_first_draft(Harness& h) {
  const auto& c = h.gpu.config();
  // Thirty positions in four submissions; the last holds six rows.
  for (uint32_t start = 0; start < 30; start += 8) h.ingest(start, std::min(8u, 30 - start));
  constexpr uint32_t anchor = 1000, past = 30;
  const auto drafted = test_value(h.gpu.draft(anchor, past, 5));
  const std::vector<int32_t> tokens(drafted.begin(), drafted.end());
  const auto hidden = test_value(h.cpu.forward(h.embedding(anchor), past));
  require_close("hidden", worst_error(read(h.gpu.hidden(), hidden.size()), hidden));
  const auto steps = test_value(h.cpu.rollout(hidden, anchor, past, h.head()));
  float state = 0, latent = 0, logits = 0;
  // Device memory reads are uncached on this GPU: copy each result buffer once.
  const auto base = read(h.gpu.base_logits(), size_t(c.block) * c.vocab);
  std::vector<uint16_t> packed(size_t(c.vocab) * c.rank);
  std::memcpy(packed.data(), h.gpu.folded().mapped(), packed.size() * sizeof(uint16_t));
  std::vector<float> folded(packed.size());
  std::ranges::transform(packed, folded.begin(), half_value);
  for (uint32_t i = 1; i < c.block; ++i) {
    const auto& step = steps[i - 1];
    const auto gpu_latent = read(h.gpu.latent(i), c.rank);
    state = std::max(state, worst_error(read(h.gpu.state(i), c.rank), step.state));
    latent = std::max(latent, worst_error(gpu_latent, step.latent));
    // The GPU scores base + F * latent; the reference applies the head once.
    std::vector<float> scores(base.begin() + ptrdiff_t(size_t(i) * c.vocab),
                              base.begin() + ptrdiff_t(size_t(i + 1) * c.vocab));
    for (size_t token = 0; token < scores.size(); ++token)
      for (uint32_t r = 0; r < c.rank; ++r) scores[token] += folded[token * c.rank + r] * gpu_latent[r];
    logits = std::max(logits, worst_error(scores, step.logits));
    test_require(uint32_t(tokens[i - 1]) == step.token, "draft token " + std::to_string(i) + " gpu=" +
                 std::to_string(tokens[i - 1]) + " cpu=" + std::to_string(step.token));
  }
  require_close("markov state", state);
  require_close("markov latent", latent);
  require_close("logits", logits);
}

// A partly accepted block: three new positions overwrite the drafted rows.
void check_second_draft(Harness& h) {
  h.ingest(30, 3);
  constexpr uint32_t anchor = 77, past = 33;
  test_value(h.gpu.draft(anchor, past, 2));
  const auto hidden = test_value(h.cpu.forward(h.embedding(anchor), past));
  require_close("hidden after rewind", worst_error(read(h.gpu.hidden(), hidden.size()), hidden));
}

void check_drafter(VkDeviceContext& ctx, const std::string& gguf, const std::string& weights) {
  const auto file = test_value(GgufFile::open(gguf));
  const auto target = test_value(ModelConfig::create(file));
  auto matrices = test_value(ModelWeights::create(ctx, file));
  const ShortWindow short_window(weights);
  const auto model = test_value(MtpModel::open(short_window.path));
  const auto& c = model.config();
  const auto embedding = test_value(matrices.matrix("token_embd.weight", c.hidden, c.vocab));
  const auto norm = test_value(matrices.matrix("token_embd_norm.weight", c.hidden, 1));
  const auto head = test_value(matrices.matrix("output.weight", c.hidden, c.vocab));
  auto gpu = test_value(MtpDrafter::create(ctx, model, target, embedding, norm, head, kPositions, c.vocab,
                                           c.block - 1));
  auto cpu = test_value(MtpReference::create(test_value(model.weights()), kPositions));
  Harness h{ctx, file, target, *gpu, cpu, test_value(KernelBatch::create(ctx)), {},
            test_value(kernel_buffer(ctx, 16))};
  std::vector<const Buffer*> taps;
  for (auto& tap : h.taps) {
    tap = test_value(kernel_buffer(ctx, size_t(8) * c.hidden * 4));
    taps.push_back(&tap);
  }
  test_require(gpu->state_clear(), "fresh draft cache");
  test_ok(gpu->record_context(h.batch, taps, h.step, 8));
  test_ok(h.batch.prepare(0, true));
  check_first_draft(h);
  check_second_draft(h);
  uint32_t registers = 0;
  const std::array<const KernelBatch*, 2> batches{&h.batch, &gpu->batch()};
  for (const auto* batch : batches)
    for (const auto& m : batch->measurements()) {
      test_require(m.diagnostics.registers <= 64 && !m.diagnostics.spills && !m.diagnostics.fills,
                   m.name + " exceeded 64 GRFs or spilled");
      registers = std::max(registers, m.diagnostics.registers);
    }
  std::cout << "  max GRFs=" << registers << " spills=0 fills=0\n";
  test_require(!gpu->state_clear(), "context never reached the draft cache");
  gpu->reset();
  test_require(gpu->state_clear(), "reset left draft state");
  test_require(!gpu->draft(1, 0, 0) && !gpu->draft(c.vocab, 3, 0) && !gpu->draft(1, kPositions + 1, 0),
               "invalid draft request accepted");
}
}

bool run_mtp_gpu_tests() {
  const auto setting = [](const char* name, const char* fallback) {
    const char* value = std::getenv(name);
    return std::string(value ? value : fallback);
  };
  const auto gguf = setting("ZERO_MODEL", "/home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf");
  const auto weights = setting("ZERO_MTP_WEIGHTS", "/home/aras/models/inkling-2-mini-dspark/mtp.safetensors");
  auto ctx = test_value(VkDeviceContext::create(false));
  if (access(gguf.c_str(), R_OK) != 0 || access(weights.c_str(), R_OK) != 0) {
    std::cout << "SKIP mtp_gpu parity: model files are absent\n";
    std::exit(77);
  }
  check_drafter(ctx, gguf, weights);
  std::cout << "PASS mtp_gpu\n";
  return true;
}
}
