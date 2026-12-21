// Device memory carved from 2 MiB-multiple allocations. Needs the GPU, not any kernel.
#include "ze/arena.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <limits>
#include <type_traits>
#include <vector>

using namespace zero;
namespace { bool fail_device_allocation=false; size_t allocated_bytes=0,allocated_alignment=0; }
extern "C" ze_result_t ZE_APICALL __real_zeMemAllocDevice(ze_context_handle_t,
    const ze_device_mem_alloc_desc_t*,size_t,size_t,ze_device_handle_t,void**);
extern "C" ze_result_t ZE_APICALL __wrap_zeMemAllocDevice(ze_context_handle_t context,
    const ze_device_mem_alloc_desc_t* desc,size_t bytes,size_t alignment,ze_device_handle_t device,void** pointer) {
  allocated_bytes=bytes;allocated_alignment=alignment;
  if(std::exchange(fail_device_allocation,false))return ZE_RESULT_ERROR_OUT_OF_DEVICE_MEMORY;
  return __real_zeMemAllocDevice(context,desc,bytes,alignment,device,pointer);
}
namespace {
constexpr size_t mib=size_t(1)<<20;
static_assert(std::is_move_constructible_v<ZeArena> && !std::is_move_assignable_v<ZeArena>);
static_assert(!std::is_copy_constructible_v<ZeArena> && !std::is_copy_assignable_v<ZeArena>);
uintptr_t address(const ZeBuffer& buffer) { return reinterpret_cast<uintptr_t>(buffer.mapped()); }
void zeroed(ZeContext& context,const ZeBuffer& buffer) {
  std::vector<uint8_t> host(buffer.size(),0xff);
  test_ok(context.copy(host.data(),buffer.mapped(),host.size()));
  test_require(std::ranges::all_of(host,[](uint8_t v) { return v==0; }),"a view must be zero-filled");
}
void configuration(ZeContext& context) {
  constexpr size_t largest=SIZE_MAX-(ZeArena::page-1);
  for(const size_t block:{SIZE_MAX,SIZE_MAX-1,largest+1}) {
    const auto rejected=ZeArena::create(context,block);
    test_require(!rejected && rejected.error().code==ErrorCode::invalid_argument,
                 "overflowing block configuration was accepted");
  }
  // Configuration must not allocate: the last representable page multiple is valid arithmetic.
  for(const size_t block:{largest,largest-1}) {
    const auto arena=test_value(ZeArena::create(context,block));
    test_require(!arena.reserved(),"factory allocated memory before take");
  }
  for(const auto memory:{ZeMemory::host,ZeMemory::shared,static_cast<ZeMemory>(99)})
    test_require(!ZeArena::create(context,0,memory),"arena accepted a non-device memory mode");
  auto minimal=test_value(ZeArena::create(context,0));
  const auto small=test_value(minimal.take(1));
  test_require(minimal.reserved()==ZeArena::page && address(small)%256==0,"zero block must select one page");
  auto defaults=test_value(ZeArena::create(context));
  const auto value=test_value(defaults.take(1));
  test_require(defaults.reserved()==64*mib && value.size()==1,"default block changed");
}
void failures(ZeContext& context) {
  constexpr size_t largest=SIZE_MAX-(ZeArena::page-1);
  auto arena=test_value(ZeArena::create(context,ZeArena::page));
  fail_device_allocation=true;
  const auto initial=arena.take(1);
  test_require(!initial && initial.error().code==ErrorCode::level_zero && !fail_device_allocation && !arena.reserved(),
               "allocation interception failed or mutated an empty arena");
  // Intercept the request before the driver sees it: these sizes test arithmetic, not hardware capacity.
  for(const size_t bytes:{largest,largest-1,largest-255}) {
    fail_device_allocation=true;
    const auto rejected=arena.take(bytes);
    test_require(!rejected && rejected.error().code==ErrorCode::level_zero && !fail_device_allocation &&
        allocated_bytes==largest && allocated_alignment==256 && !arena.reserved(),"representable page size rejected or misaligned");
  }
  const auto first=test_value(arena.take(1));
  fail_device_allocation=true;
  const auto rejected=arena.take(2*ZeArena::page);
  test_require(!rejected && rejected.error().code==ErrorCode::level_zero && !fail_device_allocation &&
      arena.reserved()==ZeArena::page,"failed allocation changed the reserved size");
  const auto next=test_value(arena.take(1));
  test_require(address(next)==address(first)+256,"failed allocation advanced the existing block cursor");
  allocated_bytes=0;fail_device_allocation=true;
  const auto overflow=arena.take(largest);
  test_require(!overflow && overflow.error().code==ErrorCode::invalid_argument && !allocated_bytes && fail_device_allocation &&
      arena.reserved()==ZeArena::page,"reserved-size overflow reached the driver or corrupted accounting");
  fail_device_allocation=false;
}
void basics(ZeContext& context) {
  auto arena=test_value(ZeArena::create(context,4*mib));
  auto a=test_value(arena.take(1000));
  auto b=test_value(arena.take(3000));
  test_require(a.size()==1000 && b.size()==3000,"a view reports the size asked for");
  test_require(address(a)%256==0 && address(b)%256==0,"views are 256-byte aligned");
  test_require(address(b)==address(a)+1024,"view alignment or offset is wrong");
  test_require(arena.reserved()==4*mib,"small views share one block");
  zeroed(context,a);zeroed(context,b);
  auto big=test_value(arena.take(5*mib));
  test_require(arena.reserved()==10*mib,"a large view is not rounded up to 2 MiB");
  zeroed(context,big);
  auto c=test_value(arena.take(100));
  test_require(address(c)==address(b)+3072 && arena.reserved()==10*mib,"first fit skipped a block with room");
  zeroed(context,c);
  const uint32_t word=0x12345678u;
  test_ok(context.copy(c.mapped(),&word,sizeof(word)));
  { auto moved=std::move(a); }
  uint32_t back=0;
  test_ok(context.copy(&back,c.mapped(),sizeof(back)));
  test_require(back==word,"destroying a view freed arena memory");
  auto raw=test_value(ZeArena::create(context,4*mib,ZeMemory::device_unfilled));
  auto unfilled=test_value(raw.take(sizeof(word)));
  test_ok(context.copy(unfilled.mapped(),&word,sizeof(word)));
  test_ok(context.copy(&back,unfilled.mapped(),sizeof(back)));
  test_require(back==word && raw.reserved()==4*mib,"an unfilled block is unusable");
  for(const size_t bytes:{size_t(0),SIZE_MAX,SIZE_MAX-100,SIZE_MAX-255,SIZE_MAX-ZeArena::page+2}) {
    const auto rejected=arena.take(bytes);
    test_require(!rejected && rejected.error().code==ErrorCode::invalid_argument && arena.reserved()==10*mib,
                 "invalid view changed arena accounting");
  }
  const auto after=test_value(arena.take(1));
  test_require(address(after)==address(c)+256,"failed take consumed space in an existing block");
  test_require(!ZeBuffer::view(b,2000,2000),"a view past its owner was accepted");
  auto inner=test_value(ZeBuffer::view(b,256,512));
  test_require(address(inner)==address(b)+256 && inner.size()==512,"view offset or size is wrong");
}
void boundaries(ZeContext& context) {
  auto arena=test_value(ZeArena::create(context,4*mib));
  const auto first=test_value(arena.take(2*mib));
  const auto second=test_value(arena.take(2*mib));
  test_require(address(second)==address(first)+2*mib && arena.reserved()==4*mib,"exact remaining space was skipped");
  const auto extra=test_value(arena.take(1));
  test_require(extra.size()==1 && arena.reserved()==8*mib,"full block was reused");
  auto whole=test_value(ZeArena::create(context,4*mib));
  const auto full=test_value(whole.take(4*mib));
  test_require(full.size()==4*mib && whole.reserved()==4*mib,"exact block size was overallocated");
  auto partial=test_value(ZeArena::create(context,4*mib));
  const auto start=test_value(partial.take(256));
  const auto separate=test_value(partial.take(4*mib));
  test_require(separate.size()==4*mib && partial.reserved()==8*mib,"whole block after a partial block was overallocated");
  const auto next=test_value(partial.take(1));
  test_require(address(next)==address(start)+256,"whole-block request discarded an earlier block's space");
  auto rounded=test_value(ZeArena::create(context,4*mib));
  const auto head=test_value(rounded.take(4*mib-256));
  const auto overflow=test_value(rounded.take(257));
  test_require(overflow.size()==257 && rounded.reserved()==8*mib,"rounded view crossed the block boundary");
  const auto tail=test_value(rounded.take(256));
  test_require(address(tail)==address(head)+4*mib-256 && rounded.reserved()==8*mib,"exact tail was lost");
}
void first_fit(ZeContext& context) {
  auto arena=test_value(ZeArena::create(context,4*mib));
  const auto a=test_value(arena.take(3*mib));
  const auto b=test_value(arena.take(2*mib+256));
  const auto c=test_value(arena.take(4*mib));
  test_require(c.size()==4*mib && arena.reserved()==12*mib,"three-block setup is wrong");
  const auto medium=test_value(arena.take(2*mib-256));
  test_require(address(medium)==address(b)+2*mib+256 && arena.reserved()==12*mib,
               "first fit failed to skip a smaller gap and use the second block");
  const auto small=test_value(arena.take(mib));
  test_require(address(small)==address(a)+3*mib && arena.reserved()==12*mib,"first-fit order changed");
}
void scratch_layouts(ZeContext& context) {
  auto arena=test_value(ZeArena::create(context,2*mib));
  const auto a=test_value(arena.take(mib));
  const auto b=test_value(arena.take(3*mib));
  const auto initial=arena.reserved();
  arena.rewind_scratch();
  const auto narrow=test_value(arena.take(1));
  const auto rest=test_value(arena.take(2*mib));
  test_require(address(a)==address(narrow) && address(b)==address(rest) && arena.reserved()==initial,
               "a second recording must reuse every block");
  const auto growth=test_value(arena.take(5*mib));
  arena.rewind_scratch();
  const auto replay=test_value(arena.take(mib));
  test_require(address(replay)==address(a) && address(growth)!=address(b),"growth moved a recorded binding");
  const uint32_t word=0x12345678;
  test_ok(context.copy(replay.mapped(),&word,sizeof(word)));
  uint32_t observed=0;
  test_ok(context.copy(&observed,a.mapped(),sizeof(observed)));
  test_require(observed==word,"old recordings must still reference the shared scratch");
}
void moving(ZeContext& context) {
  auto odd=test_value(ZeArena::create(context,3*mib));
  const auto kept=test_value(odd.take(sizeof(uint32_t)));
  const uint32_t word=0x12345678u;
  test_ok(context.copy(kept.mapped(),&word,sizeof(word)));
  test_require(odd.reserved()==4*mib,"a block is not whole 2 MiB pages");
  {
    auto taken=std::move(odd);
    test_require(taken.reserved()==4*mib && odd.reserved()==0,"a moved-from arena still reports memory");
    const auto continued=test_value(taken.take(1));
    test_require(address(continued)==address(kept)+256 && taken.reserved()==4*mib,"move lost the allocation cursor");
    const auto reused=test_value(odd.take(1));
    test_require(odd.reserved()==4*mib && address(reused)!=address(kept),"moved-from reuse aliases transferred storage");
    zeroed(context,reused);
    uint32_t back=0;test_ok(context.copy(&back,kept.mapped(),sizeof(back)));
    test_require(back==word,"reusing the moved-from arena touched transferred storage");
  }
  const auto continued=test_value(odd.take(1));
  test_require(odd.reserved()==4*mib && continued.size()==1,"moved-to destruction invalidated the reused source");
}
}
int main() {
  auto context=test_value(ZeContext::create());
  configuration(*context);failures(*context);basics(*context);boundaries(*context);first_fit(*context);moving(*context);
  scratch_layouts(*context);
}
