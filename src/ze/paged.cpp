#include "ze/paged.hpp"
#include "core/memory.hpp"
#include <algorithm>
#include <limits>

namespace zero {
Result<std::unique_ptr<ZePagedMemory>> ZePagedMemory::create(ZeContext& ctx,size_t bytes) {
  if (!bytes) return failure("paged buffer size is zero");
  size_t page=0;
  ZERO_CHECK(ze_check(zeVirtualMemQueryPageSize(ctx.context(),ctx.device(),size_t(2)<<20,&page),"zeVirtualMemQueryPageSize"));
  if (!page || bytes>std::numeric_limits<size_t>::max()-(page-1))
    return failure("paged buffer size overflows");
  auto out=std::unique_ptr<ZePagedMemory>(new ZePagedMemory(ctx));
  out->reserved_=(bytes+page-1)/page*page;
  out->granule_=std::max(page,((size_t(2)<<20)+page-1)/page*page);
  ZERO_CHECK(ze_check(zeVirtualMemReserve(ctx.context(),nullptr,out->reserved_,&out->buffer_.pointer_),"zeVirtualMemReserve"));
  out->buffer_.size_=bytes;
  return out;
}
Status ZePagedMemory::commit(size_t bytes) {
  if (bytes>buffer_.size()) return failure("paged backing exceeds capacity");
  if (bytes<=committed_) return {};
  const size_t padding=(granule_-bytes%granule_)%granule_;
  const size_t wanted=bytes+std::min(padding,reserved_-bytes);
  ZERO_ASSIGN(free,available_memory());
  constexpr uint64_t spare=uint64_t(1)<<30;
  if (free<wanted-committed_ || free-(wanted-committed_)<spare)
    return failure("not enough memory to grow a sequence cache",ErrorCode::unsupported);
  while (committed_<wanted) {
    const size_t count=std::min(granule_,wanted-committed_);
    ze_physical_mem_desc_t desc{ZE_STRUCTURE_TYPE_PHYSICAL_MEM_DESC};
    desc.flags=ZE_PHYSICAL_MEM_FLAG_ALLOCATE_ON_DEVICE;desc.size=count;
    ze_physical_mem_handle_t physical{};
    ZERO_CHECK(ze_check(zePhysicalMemCreate(context_.context(),context_.device(),&desc,&physical),"zePhysicalMemCreate"));
    void* address=buffer_.data<char>()+committed_;
    const auto mapped=ze_check(zeVirtualMemMap(context_.context(),address,count,physical,0,ZE_MEMORY_ACCESS_ATTRIBUTE_READWRITE),"zeVirtualMemMap");
    if (!mapped) { zePhysicalMemDestroy(context_.context(),physical);return mapped; }
    const auto zero=context_.fill_zero(address,count);
    if (!zero) {
      zeVirtualMemUnmap(context_.context(),address,count);zePhysicalMemDestroy(context_.context(),physical);return zero;
    }
    pages_.push_back({committed_,count,physical});committed_+=count;
  }
  return {};
}
ZePagedMemory::~ZePagedMemory() {
  for (const auto& page:pages_) {
    zeVirtualMemUnmap(context_.context(),buffer_.data<char>()+page.offset,page.bytes);
    zePhysicalMemDestroy(context_.context(),page.handle);
  }
  if (buffer_.mapped()) zeVirtualMemFree(context_.context(),buffer_.mapped(),reserved_);
}
}
