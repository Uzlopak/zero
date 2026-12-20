#include "core/test_support.hpp"
#include "format/gguf.hpp"
#include "runner/ze.hpp"
#include <cstring>
#include <fstream>

namespace zero {
struct VisionHandoffProbe {
  static ZeContext& context(Qwen4Ze& runner) { return *runner.context_; }
  static Status set(Qwen4Ze& runner, const VisionPrompt& prompt, const ZeBuffer& rows, const ZeContext& owner) {
    return runner.set_vision_rows(prompt, rows, owner);
  }
};
}
namespace {
using namespace zero;
template<class T> std::vector<T> load(const std::string& path) {
  std::ifstream in(path, std::ios::binary | std::ios::ate);
  test_require(bool(in), "open capture");
  const auto size = in.tellg();
  test_require(size > 0 && size_t(size) % sizeof(T) == 0, "capture size");
  std::vector<T> data(size_t(size) / sizeof(T));
  in.seekg(0);
  test_require(bool(in.read(reinterpret_cast<char*>(data.data()), size)), "read capture");
  return data;
}
}
int main(int argc, char** argv) {
  test_require(argc == 5, "usage: vision_handoff_test MODEL PLE KERNELS CAPTURE_PREFIX");
  const std::string prefix = argv[4];
  VisionPrompt prompt;
  prompt.tokens = load<int32_t>(prefix + ".tokens.i32");
  prompt.positions = load<VisionPosition>(prefix + ".positions.u32");
  prompt.embeddings = load<float>(prefix + ".rows.f32");
  constexpr uint32_t capacity = 2048;
  test_require(prompt.positions.size() >= capacity && prompt.tokens.size() < capacity, "capture context size");
  prompt.positions.resize(capacity);
  const std::vector<uint32_t> tokens(prompt.tokens.begin(), prompt.tokens.end());
  auto file = test_value(GgufFile::open(argv[1]));
  auto config = test_value(Qwen4Config::create(file));
  auto engram = test_value(Qwen4Engram::open(argv[2], config));
  Qwen4ZeOptions options;
  options.positions = capacity;
  options.max_expert_cache = 0;
  options.model_path = argv[1];
  auto runner = test_value(Qwen4Ze::create(file, engram, argv[3], options));
  test_require(runner->expert_cache_file().empty() &&
               runner->expert_load_metrics()->loaded == uint64_t(config.layers) * config.experts,
               "all experts must be resident");
  auto& context = VisionHandoffProbe::context(*runner);
  auto foreign = test_value(ZeContext::create());
  const auto bytes = prompt.embeddings.size() * sizeof(float);
  auto device = test_value(ZeBuffer::create(context, bytes, ZeMemory::device_unfilled));
  auto other = test_value(ZeBuffer::create(*foreign, bytes, ZeMemory::device_unfilled));
  auto host = test_value(ZeBuffer::create(context, bytes, ZeMemory::host));
  auto foreign_view = test_value(ZeBuffer::view(other, 0, bytes));
  auto short_view = test_value(ZeBuffer::view(device, 0, bytes - sizeof(float)));
  auto unaligned_view = test_value(ZeBuffer::view(device, 0, bytes - 1));
  const ZeBuffer empty;
  test_ok(context.copy(device.mapped(), prompt.embeddings.data(), bytes));
  VisionPrompt no_host = prompt;
  no_host.embeddings.clear();
  test_require(!VisionHandoffProbe::set(*runner, no_host, device, *foreign), "foreign context accepted");
  test_require(!VisionHandoffProbe::set(*runner, no_host, other, context), "foreign allocation accepted");
  test_require(!VisionHandoffProbe::set(*runner, no_host, foreign_view, context), "foreign allocation view accepted");
  test_require(!VisionHandoffProbe::set(*runner, no_host, host, context), "host allocation accepted");
  test_require(!VisionHandoffProbe::set(*runner, no_host, short_view, context), "short device rows accepted");
  test_require(!VisionHandoffProbe::set(*runner, no_host, unaligned_view, context), "unaligned row size accepted");
  test_require(!VisionHandoffProbe::set(*runner, no_host, empty, context), "empty device rows accepted");
  auto bad = no_host;
  for (auto& position : bad.positions) if (position.row) { position.row = 2; break; }
  test_require(!VisionHandoffProbe::set(*runner, bad, device, context), "invalid position accepted");
  bad = no_host;
  for (size_t i = 0; i < bad.positions.size(); ++i) if (bad.positions[i].row) { bad.tokens[i] = 0; break; }
  test_require(!VisionHandoffProbe::set(*runner, bad, device, context), "wrong PLE token accepted");
  test_ok(runner->set_vision(prompt));
  test_ok(runner->prefill(tokens));
  const auto expected_token = test_value(runner->selected());
  const auto host_logits = test_value(runner->logits());
  const std::vector<float> expected(host_logits.begin(), host_logits.end());
  runner->reset();
  {
    auto temporary = test_value(ZeBuffer::create(context, bytes + 256, ZeMemory::device_unfilled));
    auto view = test_value(ZeBuffer::view(temporary, 256, bytes));
    test_ok(context.copy(view.mapped(), prompt.embeddings.data(), bytes));
    test_ok(VisionHandoffProbe::set(*runner, no_host, view, context));
    test_require(!VisionHandoffProbe::set(*runner, no_host, view, context), "active sequence accepted another handoff");
  }
  test_ok(runner->prefill(tokens));
  const auto token = test_value(runner->selected());
  const auto logits = test_value(runner->logits());
  test_require(token == expected_token && logits.size() == expected.size() &&
               !std::memcmp(logits.data(), expected.data(), expected.size() * sizeof(float)),
               "device handoff changes decoder output");
  test_require(!runner->expert_reads().experts, "expert read during handoff test");
}
