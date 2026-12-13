// Device memory carved from 2 MiB-multiple allocations. Needs the GPU, not any kernel.
#include "ze/arena.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <limits>
#include <vector>

int main() {
  using namespace zero;
  auto ctx=test_value(ZeContext::create());
  constexpr size_t mib=size_t(1)<<20;
  ZeArena arena(*ctx,4*mib);
  const auto address=[](const ZeBuffer& b) { return reinterpret_cast<uintptr_t>(b.mapped()); };

  auto a=test_value(arena.take(1000));
  auto b=test_value(arena.take(3000));
  test_require(a.size()==1000 && b.size()==3000,"a view reports the size asked for");
  test_require(address(a)%256==0 && address(b)%256==0,"views are 256-byte aligned");
  test_require(address(b)>=address(a)+1000,"views overlap");
  test_require(arena.reserved()==4*mib,"small views share one block");

  // Larger than a block: its own allocation, rounded up to whole 2 MiB.
  auto big=test_value(arena.take(5*mib));
  test_require(arena.reserved()==10*mib,"a large view is not rounded up to 2 MiB");
  std::vector<uint8_t> host(big.size(),0xff);
  test_ok(ctx->copy(host.data(),big.mapped(),host.size()));
  test_require(std::ranges::all_of(host,[](uint8_t v) { return v==0; }),"a view must be zero-filled");
  // Later small views fill the earlier block before a new one is made.
  auto c=test_value(arena.take(100));
  test_require(address(c)>=address(b)+3000 && address(c)<address(a)+4*mib,"first fit skipped a block with room");
  test_require(arena.reserved()==10*mib,"a small view made a new block");

  // Views own nothing: destroying one leaves the memory to the arena.
  const uint32_t word=0x12345678u;
  test_ok(ctx->copy(c.mapped(),&word,4));
  { auto moved=std::move(a); }
  uint32_t back=0;
  test_ok(ctx->copy(&back,c.mapped(),4));
  test_require(back==word,"destroying a view freed arena memory");

  // Unfilled blocks, for buffers the caller writes whole.
  ZeArena raw(*ctx,4*mib,ZeMemory::device_unfilled);
  auto unfilled=test_value(raw.take(64));
  test_ok(ctx->copy(unfilled.mapped(),&mib,8));
  uint64_t wrote=0;
  test_ok(ctx->copy(&wrote,unfilled.mapped(),8));
  test_require(wrote==mib && raw.reserved()==4*mib,"an unfilled block is unusable");
  test_require(!arena.take(0),"an empty view was accepted");
  // A size that rounding would wrap, a block that is not whole 2 MiB pages, and a moved-from arena.
  ZeArena odd(*ctx,3*mib);
  for (const size_t huge:{std::numeric_limits<size_t>::max(),std::numeric_limits<size_t>::max()-100})
    test_require(!odd.take(huge) && odd.reserved()==0,"a size past the address space reserved memory");
  const auto kept=test_value(odd.take(1));
  test_require(odd.reserved()==4*mib,"a block is not whole 2 MiB pages");
  const ZeArena taken=std::move(odd);
  test_require(taken.reserved()==4*mib && odd.reserved()==0,"a moved-from arena still reports memory");
  test_require(!ZeBuffer::view(b,2000,2000),"a view past its owner was accepted");
  auto inner=test_value(ZeBuffer::view(b,256,512));
  test_require(address(inner)==address(b)+256 && inner.size()==512,"view offset or size is wrong");
  return 0;
}
