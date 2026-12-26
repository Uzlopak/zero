// Soaks the DiT with real weights: each round runs the prefix (the causal attention) and two denoising steps from the same
// inputs, and every round must give the bits of the first. Run it with the old and the new kernel folder and compare the hashes.
// usage: soak DIT.gguf KERNEL_DIR ROUNDS [SIZE_INDEX...]
#include "format/gguf.hpp"
#include "format/read_ahead.hpp"
#include "qwen-image/dit_gpu.hpp"
#include "ze/context.hpp"
#include <array>
#include <charconv>
#include <chrono>
#include <cstdio>
#include <random>
#include <string_view>
#include <vector>

using namespace zero;
using namespace zero::qwen_image;

namespace {
// Latent rows and columns (one image token each) and prompt rows. 396 and 1,020 tokens leave a tail of 4 queries.
struct Size { uint32_t height, width, text; };
constexpr std::array<Size,5> sizes{{{16,16,40},{18,22,77},{32,32,600},{30,34,39},{64,64,40}}};

std::vector<float> noise(uint32_t seed, size_t count) {
  std::mt19937 rng(seed);
  std::normal_distribution<float> normal(0.0f,1.0f);
  std::vector<float> out(count);
  for (float& x:out) x=normal(rng);
  return out;
}

uint64_t hash(uint64_t seed, std::span<const float> values) {
  for (const std::byte b:std::as_bytes(values)) seed=(seed^uint64_t(b))*0x100000001b3ull;
  return seed;
}

[[nodiscard]] Status run(ZeContext& context, const std::string& kernels, const DitWeights& weights, Size size, uint32_t rounds) {
  ZERO_ASSIGN(dit,DitGpu::create(context,kernels,weights,size.text,size.height,size.width));
  const std::vector<float> rows=noise(1,size_t(size.text)*weights.config.context);
  const std::vector<float> latent=noise(2,size_t(weights.config.latent_channels)*size.height*size.width);
  uint64_t first=0;
  uint32_t differing=0;
  const auto start=std::chrono::steady_clock::now();
  for (uint32_t round=0;round<rounds;++round) {
    ZERO_CHECK(dit->prefix(rows));
    ZERO_CHECK(dit->set_latent(latent));
    ZERO_CHECK(dit->step(1.0f,0.75f));
    uint64_t h=hash(0xcbf29ce484222325ull,dit->velocity());
    ZERO_CHECK(dit->step(0.75f,0.5f));
    h=hash(h,dit->velocity());
    ZERO_ASSIGN(out,dit->latent());
    h=hash(h,out);
    if (round==0) first=h;
    else if (h!=first) ++differing;
  }
  const double ms=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-start).count()/rounds;
  std::printf("%ux%u text %u: hash %016llx, %u of %u rounds differ\n",size.height,size.width,size.text,
              static_cast<unsigned long long>(first),differing,rounds);
  std::fprintf(stderr,"  %.0f ms a round\n",ms);
  std::fflush(stdout);
  return {};
}

[[nodiscard]] Status soak(std::span<char*> args) {
  if (args.size()<4) return failure("usage: soak DIT.gguf KERNEL_DIR ROUNDS [SIZE_INDEX...]");
  auto number=[](std::string_view text) -> Result<uint32_t> {
    uint32_t value=0;
    const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),value);
    if (error!=std::errc{} || end!=text.data()+text.size()) return failure("not a number: "+std::string(text));
    return value;
  };
  ZERO_ASSIGN(rounds,number(args[3]));
  if (rounds==0) return failure("ROUNDS must be at least 1");
  std::vector<uint32_t> picked;
  for (char* arg:args.subspan(4)) {
    ZERO_ASSIGN(index,number(arg));
    if (index>=sizes.size()) return failure("no such size");
    picked.push_back(index);
  }
  if (picked.empty()) picked={0,1,2,3,4};
  ZERO_ASSIGN(file,GgufFile::open(args[1]));
  ZERO_ASSIGN(weights,load_dit(file.tensors(),{file.data(),file.mapped_size()}));
  ZERO_ASSIGN(reader,TensorReader::create(file.descriptor(),{file.data(),file.mapped_size()}));
  weights.file=&reader;
  ZERO_ASSIGN(context,ZeContext::create(false));
  for (const uint32_t index:picked) ZERO_CHECK(run(*context,args[2],weights,sizes[index],rounds));
  return {};
}
}

int main(int argc, char** argv) {
  const Status status=soak({argv,size_t(argc)});
  if (!status) {
    std::fprintf(stderr,"%s\n",status.error().message.c_str());
    return 1;
  }
}
