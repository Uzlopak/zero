#include "qwen-asr/decoder.hpp"
#include "core/test_support.hpp"
#include "format/safetensors.hpp"
#include "ze/kernels.hpp"
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
namespace {
using namespace zero;
using namespace zero::asr;
template <class T> std::vector<T> load(const std::string& path, size_t count) {
  std::ifstream in(path, std::ios::binary | std::ios::ate);
  test_require(in && in.tellg() == std::streamoff(count * sizeof(T)), "bad generation capture");
  std::vector<T> data(count);
  test_require(bool(in.seekg(0).read(reinterpret_cast<char*>(data.data()), std::streamsize(count * sizeof(T)))),
               "read capture");
  return data;
}
void check(ZeContext& ctx, const std::string& path, const ZeBuffer& buffer, size_t first, size_t count) {
  auto wanted = load<uint16_t>(path, count);
  std::vector<uint16_t> got(count);
  test_ok(ctx.copy(got.data(), buffer.data<uint16_t>() + first, count * 2));
  size_t errors = 0;
  for (size_t i = 0; i < count; ++i)
    if (got[i] != wanted[i] && errors++ < 3)
      std::fprintf(stderr, "%s at %zu: got %04x expected %04x\n", path.c_str(), i, got[i], wanted[i]);
  if (errors) std::fprintf(stderr, "%zu mismatches in %zu\n", errors, count);
  test_require(!errors, "bit-exact generation");
}
void compare(ZeContext& ctx, const Decoder& decoder, const std::string& dir, uint32_t frames, DecoderMode mode) {
  const std::string base = dir + "/" + std::to_string(frames);
  auto rows = test_value(encoder_rows(frames));
  auto prompt = test_value(decoder_prompt(rows));
  auto state = test_value(DecoderState::create(ctx, prompt, rows, 5, 65536, mode));
  auto view = test_value(state.audio_view());
  auto audio = load<uint16_t>(base + ".tower.bf16", rows * 1024);
  auto tokens = load<uint32_t>(base + ".tokens", 5);
  test_ok(ctx.copy(view.mapped(), audio.data(), view.size()));
  test_require(state.kv_bytes() == (state.prompt_rows() + 5) * 4096ull * 28, "full KV budget");
  for (uint32_t i = 0; i < 5; ++i) {
    const auto n = state.prompt_rows();
    if (!i && mode == DecoderMode::tiled) {
      auto invalid = test_value(ZeBatch::create(ctx, 1));
      test_require(!decoder.record_range(invalid, state, n, 1) && !decoder.record_range(invalid, state, 1, 0),
                   "invalid prefill range");
      for (uint32_t start = 0; start < n; start += 100) {
        auto part = test_value(ZeBatch::create(ctx, Decoder::next_dispatches));
        test_ok(decoder.record_range(part, state, start, std::min(100u, n - start)));
        test_ok(part.prepare());
        test_ok(part.run());
      }
      check(ctx, base + ".0.hidden.bf16", state.hidden(), 0, n * 1024);
      test_require(test_value(state.token(ctx, 0)) == tokens[0], "split prefill selects the same ID");
      test_ok(ctx.copy(view.mapped(), audio.data(), view.size()));
    }
    auto count = i ? Decoder::next_dispatches : decoder.prefill_dispatches(state);
    auto batch = test_value(ZeBatch::create(ctx, count));
    test_require(!decoder.record_next(batch, state, 0) && !decoder.record_next(batch, state, 5),
                 "invalid feedback position");
    if (i)
      test_ok(decoder.record_next(batch, state, i));
    else
      test_ok(decoder.record_prefill(batch, state));
    test_require(batch.size() == count, "dispatch count");
    test_ok(batch.prepare());
    test_ok(batch.run());
    auto prefix = base + "." + std::to_string(i);
    check(ctx, prefix + ".hidden.bf16", state.hidden(), i ? (n + i - 1) * 1024 : 0, i ? 1024 : n * 1024);
    if (mode == DecoderMode::logits)
      check(ctx, prefix + ".logits.bf16", state.output(), 0, 151936);
    else
      test_require(state.output().size() < 151936 * 2, "no dense logits");
    auto token = test_value(state.token(ctx, i));
    std::fprintf(stderr, "%u/%u got %u expected %u\n", frames, i, token, tokens[i]);
    test_require(token == tokens[i], "GPU greedy selection");
  }
}
void silu_midpoint(ZeContext& ctx) {
  auto kernel = test_value(Qwen4ZeKernel::load(ctx, ze_kernel_directory(), "asr_decoder_silu"));
  const auto& info=kernel.kernel.info();
  test_require(info.subgroup_size==8 && info.registers==128 && !info.spill_bytes && !info.private_bytes,
               "BF16 SiLU resources");
  auto src = test_value(ZeBuffer::create(ctx, 6144 * 2));
  auto dst = test_value(ZeBuffer::create(ctx, 3072 * 2));
  std::fill_n(src.data<uint16_t>(), 3072, uint16_t(0x40be));
  std::fill_n(src.data<uint16_t>() + 3072, 3072, uint16_t(0x3f80));
  auto b = test_value(ZeBatch::create(ctx, 1));
  test_ok(b.add("asr_decoder_silu", kernel.kernel, {6, 1, 1}, {128, 1, 1}, {src, dst}));
  test_ok(b.prepare());
  test_ok(b.run());
  for (uint32_t i = 0; i < 3072; ++i) test_require(dst.data<uint16_t>()[i] == 0x40bd, "BF16 SiLU midpoint");
  for (uint32_t rows : {1u,2u,3u}) {
    auto original=test_value(ZeBuffer::create(ctx,size_t(rows)*6144*2));
    auto permuted=test_value(ZeBuffer::create(ctx,size_t(rows)*6144*2));
    auto expected=test_value(ZeBuffer::create(ctx,(size_t(rows)*3072+16)*2));
    auto actual=test_value(ZeBuffer::create(ctx,(size_t(rows)*3072+16)*2));
    for (uint32_t row=0;row<rows;++row) for (uint32_t i=0;i<3072;++i) {
      const uint16_t gate=uint16_t(0x3e00u+((i*37u+row*101u)%0x300u));
      const uint16_t up=uint16_t(0x3f00u+((i*53u+row*79u)%0x100u));
      const uint32_t j=(i&~3u)+(3u-(i&3u));
      original.data<uint16_t>()[size_t(row)*6144+i]=gate;
      original.data<uint16_t>()[size_t(row)*6144+3072+i]=up;
      permuted.data<uint16_t>()[size_t(row)*6144+j]=gate;
      permuted.data<uint16_t>()[size_t(row)*6144+3072+j]=up;
    }
    std::fill_n(expected.data<uint16_t>(),size_t(rows)*3072+16,uint16_t(0xa55a));
    std::fill_n(actual.data<uint16_t>(),size_t(rows)*3072+16,uint16_t(0xa55a));
    auto compare=test_value(ZeBatch::create(ctx,2));
    test_ok(compare.add("silu",kernel.kernel,{rows*6,1,1},{128,1,1},{original,expected}));
    test_ok(compare.add("silu",kernel.kernel,{rows*6,1,1},{128,1,1},{permuted,actual}));
    test_ok(compare.prepare());
    test_ok(compare.run());
    for (uint32_t row=0;row<rows;++row) for (uint32_t i=0;i<3072;++i) {
      const uint32_t j=(i&~3u)+(3u-(i&3u));
      test_require(expected.data<uint16_t>()[size_t(row)*3072+i]==actual.data<uint16_t>()[size_t(row)*3072+j],
                   "BF16 SiLU lane permutation");
    }
    for (size_t i=size_t(rows)*3072;i<size_t(rows)*3072+16;++i)
      test_require(expected.data<uint16_t>()[i]==0xa55a && actual.data<uint16_t>()[i]==0xa55a,"BF16 SiLU guard");
  }
  if (const char* baseline=std::getenv("ZERO_ASR_SILU_BASELINE")) {
    auto control=test_value(Qwen4ZeKernel::load(ctx,baseline,"asr_decoder_silu"));
    constexpr uint32_t rows=22, count=rows*3072;
    auto input=test_value(ZeBuffer::create(ctx,size_t(rows)*6144*2));
    auto a=test_value(ZeBuffer::create(ctx,(size_t(count)+16)*2));
    auto z=test_value(ZeBuffer::create(ctx,(size_t(count)+16)*2));
    for (uint32_t row=0;row<rows;++row) for (uint32_t i=0;i<3072;++i) {
      input.data<uint16_t>()[size_t(row)*6144+i]=uint16_t(row*3072+i);
      input.data<uint16_t>()[size_t(row)*6144+3072+i]=uint16_t(0x3e00u+((i*37u+row*101u)%0x300u));
    }
    std::fill_n(a.data<uint16_t>(),count+16,uint16_t(0xa55a));
    std::fill_n(z.data<uint16_t>(),count+16,uint16_t(0xa55a));
    auto check=test_value(ZeBatch::create(ctx,2));
    test_ok(check.add("silu control",control.kernel,{rows*6,1,1},{128,1,1},{input,a}));
    test_ok(check.add("silu candidate",kernel.kernel,{rows*6,1,1},{128,1,1},{input,z}));
    test_ok(check.prepare());
    test_ok(check.run());
    test_require(!std::memcmp(a.mapped(),z.mapped(),(size_t(count)+16)*2),"BF16 SiLU differs from control");
    for (uint32_t i=count;i<count+16;++i) test_require(a.data<uint16_t>()[i]==0xa55a,"BF16 SiLU control guard");
  }
}
void ties(ZeContext& ctx) {
  auto kernel = test_value(Qwen4ZeKernel::load(ctx, ze_kernel_directory(), "asr_decoder_argmax"));
  auto src = test_value(ZeBuffer::create(ctx, 151936 * 2, ZeMemory::device_unfilled));
  auto dst = test_value(ZeBuffer::create(ctx, 8, ZeMemory::device));
  std::vector<uint16_t> logits(151936, 0xc000);
  logits[151704] = logits[257] = logits[511] = 0xbf80;
  test_ok(ctx.copy(src.mapped(), logits.data(), src.size()));
  auto b = test_value(ZeBatch::create(ctx, 1));
  test_ok(b.add("asr_decoder_argmax", kernel.kernel, {1, 1, 1}, {256, 1, 1},
                {src, dst, ZeArg::u32(0), ZeArg::u32(1)}));
  test_ok(b.prepare());
  test_ok(b.run());
  uint32_t ids[2];
  test_ok(ctx.copy(ids, dst.mapped(), 8));
  test_require(ids[0] == 0 && ids[1] == 257, "negative logits and ties select lowest index");
}
} // namespace
int main() {
  using namespace zero;
  using namespace zero::asr;
  auto ctx = test_value(ZeContext::create(false));
  silu_midpoint(*ctx);
  ties(*ctx);
  const char* model = std::getenv("ZERO_ASR_TEST_MODEL");
  const char* dir = std::getenv("ZERO_ASR_GENERATION_REFERENCE");
  if (model && dir) {
    auto file = test_value(SafeTensorsFile::open(std::string(model) + "/model.safetensors"));
    auto decoder = test_value(Decoder::load(*ctx, ze_kernel_directory(), file, true));
    for (auto mode : {DecoderMode::logits, DecoderMode::tiled})
      for (auto frames : {1u, 100u, 800u, 1100u}) compare(*ctx, decoder, dir, frames, mode);
  }
}
