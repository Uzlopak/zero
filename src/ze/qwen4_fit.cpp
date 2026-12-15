// Step 1 of docs/qwen4-plan.md: do Qwen4's weights and sequence state fit in
// Level Zero device memory? usage: ze_qwen4_fit SHARD1.gguf [context] [floor_gib]
// There is no swap to fall back on, so it stops before MemAvailable drops below the floor.
#include "format/gguf.hpp"
#include "ze/arena.hpp"
#include <algorithm>
#include <charconv>
#include <cstring>
#include <deque>
#include <fstream>
#include <iostream>
#include <limits>

namespace zero {
namespace {
constexpr double kGiB=1073741824.0;
[[nodiscard]] Result<uint64_t> available() {
  std::ifstream info("/proc/meminfo");
  std::string key;
  for (uint64_t kib=0;info>>key>>kib;info.ignore(std::numeric_limits<std::streamsize>::max(),'\n'))
    if (key=="MemAvailable:") return kib*1024;
  return failure("cannot read MemAvailable",ErrorCode::io);
}
[[nodiscard]] Result<uint64_t> number(std::string_view text) {
  uint64_t value=0;
  const auto [end,error]=std::from_chars(text.data(),text.data()+text.size(),value);
  if (error!=std::errc{} || end!=text.data()+text.size()) return failure("not a number: "+std::string(text));
  return value;
}
[[nodiscard]] Status probe(const std::string& path, uint64_t context, uint64_t floor) {
  ZERO_ASSIGN(file,GgufFile::open(path));
  ZERO_ASSIGN(ze,ZeContext::create());
  ZERO_ASSIGN(before,available());
  std::cout<<"available before: "<<double(before)/kGiB<<" GiB\n";
  ZERO_ASSIGN(staging,ZeBuffer::create(*ze,64u<<20));
  ZERO_ASSIGN(arena,ZeArena::create(*ze));  // as the engine does: blocks of whole 2 MiB pages
  std::deque<ZeBuffer> buffers;
  uint64_t total=0;
  const auto allocate=[&](uint64_t bytes)->Result<ZeBuffer*> {
    ZERO_ASSIGN(free,available());
    // A take can make the arena allocate a new block, at least 64 MiB.
    constexpr uint64_t block=64u<<20;
    if (free<floor || free-floor<std::max(bytes,block)) return failure("does not fit: stopped after "+
        std::to_string(double(total)/kGiB)+" GiB with "+std::to_string(double(free)/kGiB)+" GiB available");
    ZERO_ASSIGN(buffer,arena.take(bytes));
    total+=bytes;
    buffers.push_back(std::move(buffer));
    return &buffers.back();
  };
  for (const auto& tensor:file.tensors()) {
    if (!tensor.byte_size) return failure("unknown tensor format: "+tensor.name);
    ZERO_ASSIGN(buffer,allocate(tensor.byte_size));
    for (uint64_t at=0;at<tensor.byte_size;at+=staging.size()) {
      const uint64_t bytes=std::min<uint64_t>(staging.size(),tensor.byte_size-at);
      ZERO_CHECK(file.read_into(tensor.byte_offset+at,{staging.data<uint8_t>(),size_t(bytes)}));
      ZERO_CHECK(ze->copy(static_cast<char*>(buffer->mapped())+at,staging.mapped(),bytes));
    }
  }
  std::cout<<"weights (the MTP drafter's included): "<<double(total)/kGiB<<" GiB\n";
  const uint64_t weights=total;
  // Per layer. Attention (10): FP32 K and V of 2 heads x 256, and raw|pooled indexer keys.
  for (int layer=0;layer<10;++layer) {
    ZERO_CHECK(allocate(context*2*256*4));
    ZERO_CHECK(allocate(context*2*256*4));
    ZERO_CHECK(allocate(context*256*4));
  }
  // GDN (30): the 32 x 128 x 128 recurrence and 3 taps of 8192 conv inputs. PLE: 9 rows of 8192.
  for (int layer=0;layer<30;++layer) ZERO_CHECK(allocate((32*128*128+3*8192)*4));
  ZERO_CHECK(allocate(9*8192*4));
  ZERO_ASSIGN(after,available());
  std::cout<<"state at context "<<context<<": "<<double(total-weights)/kGiB<<" GiB\n"
      <<"arena blocks: "<<double(arena.reserved())/kGiB<<" GiB\n"
      <<"fits; available after: "<<double(after)/kGiB<<" GiB (scratch buffers not included)\n";
  return {};
}
}
}

int main(int argc, char** argv) {
  using namespace zero;
  if (argc<2) { std::cerr<<"usage: ze_qwen4_fit SHARD1.gguf [context] [floor_gib]\n"; return 2; }
  const auto context=number(argc>2?argv[2]:"32768"), floor=number(argc>3?argv[3]:"2");
  if (context && (!*context || *context>std::numeric_limits<uint32_t>::max())) {
    std::cerr<<"ze_qwen4_fit: context must be 1 to 4294967295\n";
    return 2;
  }
  if (floor && *floor>(std::numeric_limits<uint64_t>::max()>>30)) {
    std::cerr<<"ze_qwen4_fit: floor_gib must be at most 17179869183\n";
    return 2;
  }
  const Status status=!context?Status{std::unexpected(context.error())}
      :!floor?Status{std::unexpected(floor.error())}:probe(argv[1],*context,*floor<<30);
  if (status) return 0;
  std::cerr<<"ze_qwen4_fit: "<<status.error().message<<'\n';
  return 1;
}
