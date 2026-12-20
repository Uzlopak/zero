#include "qwen-vl/weights.hpp"
#include "core/test_support.hpp"
#include "model/config.hpp"
#include "text/tokenizer.hpp"
#include <limits>
#include <algorithm>
#include <cerrno>
#include <unistd.h>
#include <cstring>

namespace { int fail_fd = -1; int reads_until_failure = -1; }
extern "C" ssize_t __real_pread(int, void*, size_t, off_t);
extern "C" ssize_t __wrap_pread(int fd, void* buffer, size_t count, off_t offset) {
  if (fd == fail_fd && reads_until_failure >= 0 && reads_until_failure-- == 0) { errno = EIO; return -1; }
  return __real_pread(fd, buffer, count, offset);
}

using namespace zero;
using namespace zero::vl;

int main(int argc, char** argv) {
  const std::vector<GgufTensor> tensors{
      {.name="one", .shape={4}, .type=GgufType::F32, .raw_type=0, .relative_offset=0,
       .byte_offset=64, .byte_size=16},
      {.name="two", .shape={4}, .type=GgufType::F16, .raw_type=1, .relative_offset=32,
       .byte_offset=96, .byte_size=8},
  };
  const auto plan = test_value(plan_weight_spans(tensors, 104, 7));
  test_require(plan.staging_bytes == 7 && plan.total_bytes == 24 && plan.tensors.size() == 2,
               "weight plan accounting");
  test_require(plan.tensors[0].name == "one" && plan.tensors[0].file_offset == 64 &&
               plan.tensors[0].bytes == 16 && plan.tensors[1].file_offset == 96,
               "weight spans must retain exact file positions");
  test_require(!plan_weight_spans(tensors, 104, 0), "zero staging capacity");
  test_require(!plan_weight_spans(tensors, 103, 7), "truncated tensor");
  auto bad = tensors;
  bad[1].name = bad[0].name;
  test_require(!plan_weight_spans(bad, 104, 7), "duplicate tensor");
  bad = tensors;
  bad[1].byte_offset = 79;
  test_require(!plan_weight_spans(bad, 104, 7), "overlapping tensors");
  bad = tensors;
  bad[1].byte_offset = std::numeric_limits<uint64_t>::max() - 3;
  test_require(!plan_weight_spans(bad, std::numeric_limits<uint64_t>::max(), 7), "overflowing span");
  bad = tensors;
  bad[1].byte_size = 0;
  test_require(!plan_weight_spans(bad, 104, 7), "empty tensor");
  if (argc > 1) {
    const auto file = test_value(GgufFile::open(argv[1]));
    const DecoderVisionConfig decoder{.hidden=2048, .vocab=100, .rope_dims=64, .ple_image_id=42,
                                      .tokens={41,42,43}, .rope_sections={11,11,10,0}};
    const auto real = test_value(plan_projector_weights(file, decoder, 1024 * 1024));
    test_require(real.plan.tensors.size() == 334 && real.plan.total_bytes == 899263424,
                 "projector fixture tensor count or payload differs");
    auto incompatible = decoder;
    incompatible.hidden = 1;
    test_require(!plan_projector_weights(file, incompatible, 1024), "incompatible decoder accepted");
    if (argc > 3) {
      const auto decoder_file = test_value(GgufFile::open(argv[3]));
      const auto model = test_value(Qwen4Config::create(decoder_file));
      const auto tokenizer = test_value(Tokenizer::create(decoder_file));
      const auto actual = test_value(plan_projector_weights(file, decoder_file, model, tokenizer, 1024 * 1024));
      test_require(actual.plan.total_bytes == real.plan.total_bytes && actual.plan.tensors.size() == real.plan.tensors.size(),
                   "real decoder plan differs");
    }
    if (argc > 2 && std::string_view(argv[2]) == "--gpu") {
      auto context = test_value(ZeContext::create());
      fail_fd = file.descriptor();
      reads_until_failure = 1;
      const auto failed = ProjectorWeights::load(*context, file, decoder, 1024 * 1024);
      test_require(!failed && failed.error().code == ErrorCode::io && failed.error().message.find("Qwen-VL tensor ") != std::string::npos, "partial upload failure not propagated with tensor name");
      fail_fd = -1;
      auto weights = test_value(ProjectorWeights::load(*context, file, decoder, 3 * 1024 * 1024));
      test_require(weights.count() == 334 && weights.payload_bytes() == 899263424, "uploaded tensor accounting");
      test_require(weights.reserved_bytes() >= weights.payload_bytes(), "reserved device bytes below payload");
      test_require(weights.staging_bytes() == 3 * 1024 * 1024, "bounded staging accounting");
      std::vector<uint8_t> expected(1024 * 1024), actual(expected.size());
      for (const auto& tensor : real.plan.tensors) {
        const auto* device = weights.find(tensor.name);
        test_require(device && device->size() == tensor.bytes, "missing uploaded tensor");
        for (size_t offset = 0; offset < tensor.bytes;) {
          const size_t bytes = std::min(actual.size(), size_t(tensor.bytes - offset));
          test_ok(file.read_into(tensor.file_offset + offset, {expected.data(), bytes}));
          test_ok(context->copy(actual.data(), static_cast<const uint8_t*>(device->mapped()) + offset, bytes));
          test_require(std::memcmp(actual.data(), expected.data(), bytes) == 0, "weight upload differs from GGUF");
          offset += bytes;
        }
      }
      test_require(!weights.find("missing"), "unknown tensor lookup accepted");
      test_require(!ProjectorWeights::load(*context, file, incompatible, 1024), "incompatible upload accepted");
    }
  }
  return 0;
}
