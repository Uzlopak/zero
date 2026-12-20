// USM buffers and views of them. Needs the GPU, not any kernel.
#include <cstring>
#include "ze/buffer.hpp"
#include "ze/paged.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <limits>
#include <type_traits>
#include <vector>

namespace {
struct Freed { ze_context_handle_t context; void* pointer; ze_result_t result; };
std::vector<Freed> freed;
}
extern "C" ze_result_t ZE_APICALL __real_zeMemFree(ze_context_handle_t,void*);
extern "C" ze_result_t ZE_APICALL __wrap_zeMemFree(ze_context_handle_t context,void* pointer) {
  const auto result=__real_zeMemFree(context,pointer);
  freed.push_back({context,pointer,result});return result;
}

int main() {
  using namespace zero;
  static_assert(std::is_same_v<decltype(std::declval<const ZeBuffer&>().mapped()),void*>);
  static_assert(std::is_same_v<decltype(std::declval<const ZeBuffer&>().data<uint32_t>()),uint32_t*>);
  auto ctx=test_value(ZeContext::create());
  constexpr size_t bytes=4096;

  const ZeBuffer empty;
  test_require(!empty.mapped() && !empty.size() && !empty.weights() && !empty.allocation_context(),"a default buffer is not empty");
  test_require(!ZeBuffer::view(empty,0,1),"a view of an empty buffer was accepted");
  test_require(!ZeBuffer::create(*ctx,0),"a buffer of no bytes was accepted");
  test_require(!ZeBuffer::create(*ctx,bytes,static_cast<ZeMemory>(99)),"an unknown kind of memory was accepted");
  for(const size_t alignment:{size_t(0),size_t(3),SIZE_MAX})
    test_require(!ZeBuffer::create(*ctx,bytes,ZeMemory::device,alignment),"invalid allocation alignment was accepted");
  for(const ZeMemory memory:{ZeMemory::shared,ZeMemory::device,ZeMemory::host,ZeMemory::device_unfilled}) {
    const auto aligned=test_value(ZeBuffer::create(*ctx,bytes,memory,256));
    test_require(reinterpret_cast<uintptr_t>(aligned.mapped())%256==0,"explicit alignment was not honored");
    test_require(aligned.allocation_context()==ctx->context(),"allocation lost its context");
  }

  // Both kinds start as zeros and report their size; device memory is read through the context.
  // Host memory is only copied to and from: the GPU's copy of it comes back as written.
  {
    auto host=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::host));
    auto device=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::device));
    auto back=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::host));
    for (size_t i=0;i<bytes;++i) host.data<uint8_t>()[i]=uint8_t(i*7);
    test_ok(ctx->copy(device.mapped(),host.mapped(),bytes));
    test_ok(ctx->copy(back.mapped(),device.mapped(),bytes));
    test_require(std::memcmp(back.mapped(),host.mapped(),bytes)==0,"host memory round trip differs");
  }
  for (const ZeMemory memory:{ZeMemory::shared,ZeMemory::device}) {
    auto buffer=test_value(ZeBuffer::create(*ctx,bytes,memory));
    test_require(buffer.mapped() && buffer.size()==bytes && !buffer.weights(),"a new buffer is wrong");
    test_require(reinterpret_cast<uintptr_t>(buffer.mapped())%64==0,"a buffer is not 64-byte aligned");
    std::vector<uint8_t> host(bytes,0xff);
    test_ok(ctx->copy(host.data(),buffer.mapped(),bytes));
    test_require(std::ranges::all_of(host,[](uint8_t v) { return v==0; }),"a new buffer is not zero-filled");
  }
  {
    const auto unfilled=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::device_unfilled));
    test_require(unfilled.mapped()&&unfilled.size()==bytes&&!unfilled.weights()&&
        reinterpret_cast<uintptr_t>(unfilled.mapped())%64==0,"an unfilled buffer has invalid metadata");
    std::vector<uint8_t> input(bytes),back(bytes);
    for(size_t i=0;i<bytes;++i)input[i]=uint8_t(i*13+7);
    test_ok(ctx->copy(unfilled.mapped(),input.data(),bytes));test_ok(ctx->copy(back.data(),unfilled.mapped(),bytes));
    test_require(input==back,"device_unfilled copy round trip differs");
  }

  auto owner=test_value(ZeBuffer::create(*ctx,bytes));
  auto plain=test_value(ZeBuffer::view(owner,256,512));
  test_require(plain.data<char>()==owner.data<char>()+256 && plain.size()==512,"view offset or size is wrong");
  test_require(plain.allocation_context()==ctx->context(),"view lost its allocation context");
  test_require(!plain.weights(),"a view of plain memory counts as weights");
  test_require(!ZeBuffer::view(owner,0,0),"an empty view was accepted");
  test_require(!ZeBuffer::view(owner,bytes,1) && !ZeBuffer::view(owner,1,bytes),"a view past its owner was accepted");
  test_require(!ZeBuffer::view(owner,1,std::numeric_limits<size_t>::max()),"a view size that wraps was accepted");
  const auto entire=test_value(ZeBuffer::view(owner,0,bytes));
  const auto tail=test_value(ZeBuffer::view(owner,bytes-64,64));
  const auto last=test_value(ZeBuffer::view(tail,63,1));
  test_require(last.allocation_context()==ctx->context(),"nested view lost its allocation context");
  test_require(entire.mapped()==owner.mapped()&&entire.size()==bytes&&
      tail.data<uint8_t>()==owner.data<uint8_t>()+bytes-64&&last.data<uint8_t>()==owner.data<uint8_t>()+bytes-1,
      "exact-end or nested boundary view is wrong");
  entire.data<uint32_t>()[2]=0x12345678u;tail.data<uint32_t>()[0]=0xdeadbeefu;
  test_require(owner.data<uint32_t>()[2]==0x12345678u&&owner.data<uint32_t>()[bytes/4-16]==0xdeadbeefu,
      "const handles stopped exposing shared mutable storage");
  const auto unaligned=test_value(ZeBuffer::view(owner,1,7));
  test_require(reinterpret_cast<uintptr_t>(unaligned.mapped())%alignof(uint32_t)!=0,
      "byte view unexpectedly rounded its requested offset");
  unaligned.data<uint8_t>()[0]=0xab;
  test_require(owner.data<uint8_t>()[1]==0xab,"unaligned byte view is not usable through byte access");

  // A view of weights, and a view of that view, are weights: the bandwidth ledger counts them.
  owner.mark_weights();
  test_require(!plain.weights()&&!entire.weights(),"weight tagging changed existing views retroactively");
  plain.mark_weights();
  test_require(plain.weights()&&test_value(ZeBuffer::view(plain,0,64)).weights()&&!tail.weights(),
               "tagging an existing view changed a sibling or failed to reach a new child view");
  auto part=test_value(ZeBuffer::view(owner,0,1024));
  test_require(part.weights() && test_value(ZeBuffer::view(part,64,64)).weights(),"a view of weights lost the tag");

  // Moving takes everything, and destroying a view frees nothing.
  owner.data<uint32_t>()[0]=0x12345678u;
  auto moved=std::move(owner);
  test_require(moved.allocation_context()==ctx->context() && !owner.allocation_context(),"move lost allocation context");
  test_require(moved.size()==bytes && moved.weights() && !owner.mapped() && !owner.size() && !owner.weights(),
               "a move left something behind");
  test_require(!ZeBuffer::view(owner,0,1)&&!owner.data<uint8_t>(),"a moved-from buffer accepted a view or exposed storage");
  test_require(entire.data<uint32_t>()[0]==0x12345678u,"moving an owner invalidated an existing view");
  const size_t frees_before_view=freed.size();
  { auto gone=std::move(part); }
  test_require(freed.size()==frees_before_view,"destroying a view freed a driver allocation");
  test_require(moved.data<uint32_t>()[0]==0x12345678u,"destroying a view touched its owner");
  auto& same=moved;
  moved=std::move(same);
  test_require(moved.size()==bytes && moved.data<uint32_t>()[0]==0x12345678u,"self-move lost the buffer");
  {
    auto other=test_value(ZeContext::create());
    void* replacement=nullptr;
    {
      auto destination=test_value(ZeBuffer::create(*ctx,64));
      auto source=test_value(ZeBuffer::create(*other,128));
      void* previous=destination.mapped();replacement=source.mapped();source.mark_weights();
      source.data<uint32_t>()[0]=0xcafebabeu;
      const auto retained=test_value(ZeBuffer::view(source,0,128));
      freed.clear();destination=std::move(source);
      test_require(freed.size()==1&&freed[0].context==ctx->context()&&freed[0].pointer==previous&&freed[0].result==ZE_RESULT_SUCCESS,
                   "live-to-live move did not free the replaced allocation exactly once");
      test_require(destination.allocation_context()==other->context() && !source.allocation_context() &&
          retained.allocation_context()==other->context(),"live move changed allocation context");
      test_require(destination.mapped()==replacement&&destination.size()==128&&destination.weights()&&
          !source.mapped()&&!source.size()&&!source.weights()&&!ZeBuffer::view(source,0,1)&&
          retained.data<uint32_t>()[0]==0xcafebabeu,"live-to-live move lost ownership, metadata or existing views");
      auto& self=destination;destination=std::move(self);
      test_require(freed.size()==1&&destination.data<uint32_t>()[0]==0xcafebabeu,"self-move freed live storage");
    }
    test_require(freed.size()==2&&freed[1].context==other->context()&&freed[1].pointer==replacement&&freed[1].result==ZE_RESULT_SUCCESS,
                 "moved allocation leaked or was freed more than once");
  }
  {
    auto paged=test_value(ZePagedMemory::create(*ctx,bytes));
    const auto view=test_value(ZeBuffer::view(paged->buffer(),0,bytes));
    test_require(paged->buffer().allocation_context()==ctx->context() && view.allocation_context()==ctx->context(),
                 "paged buffer or view lost allocation context");
  }
  return 0;
}
