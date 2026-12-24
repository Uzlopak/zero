#include "ze/boundary.hpp"
#include <cstdint>

namespace zero {
Result<std::unique_ptr<ZeBoundaryMemory>> ZeBoundaryMemory::create(ZeContext& ze,size_t bytes,size_t below) {
  constexpr uint64_t span=uint64_t(1)<<32;
  if (!below || below%256 || below>=bytes || bytes>=span/2) return failure("invalid split of a boundary buffer");
  size_t page=0;
  ZERO_CHECK(ze_check(zeVirtualMemQueryPageSize(ze.context(),ze.device(),size_t(2)<<20,&page),"zeVirtualMemQueryPageSize"));
  if (!page || span%page) return failure("unsupported device page size",ErrorCode::unsupported);
  const uint64_t before=(below+page-1)/page*page, after=(bytes-below+page-1)/page*page;
  auto out=std::unique_ptr<ZeBoundaryMemory>(new ZeBoundaryMemory(ze));
  // Room for one boundary with 4 GiB and a copy of the buffer on both sides, wherever the range starts.
  const size_t reserve=3*span+before+after;
  ZERO_CHECK(ze_check(zeVirtualMemReserve(ze.context(),nullptr,reserve,&out->reserved_),"zeVirtualMemReserve"));
  out->reserved_bytes_=reserve;
  const uint64_t start=reinterpret_cast<uintptr_t>(out->reserved_);
  const uint64_t boundary=(start+before+span+span-1)/span*span;
  for (const uint64_t at:{boundary-span,boundary,boundary+span}) {
    Page p{reinterpret_cast<char*>(at-before),size_t(before+after),{}};
    ze_physical_mem_desc_t desc{ZE_STRUCTURE_TYPE_PHYSICAL_MEM_DESC};
    desc.flags=ZE_PHYSICAL_MEM_FLAG_ALLOCATE_ON_DEVICE; desc.size=p.bytes;
    ZERO_CHECK(ze_check(zePhysicalMemCreate(ze.context(),ze.device(),&desc,&p.handle),"zePhysicalMemCreate"));
    const auto mapped=ze_check(zeVirtualMemMap(ze.context(),p.address,p.bytes,p.handle,0,
        ZE_MEMORY_ACCESS_ATTRIBUTE_READWRITE),"zeVirtualMemMap");
    if (!mapped) { zePhysicalMemDestroy(ze.context(),p.handle); return std::unexpected(mapped.error()); }
    out->pages_.push_back(p);
    ZERO_CHECK(ze.fill_zero(p.address,p.bytes));
  }
  out->buffer_.context_=ze.context();
  out->buffer_.pointer_=reinterpret_cast<void*>(boundary-below);
  out->buffer_.size_=bytes;
  return out;
}

ZeBoundaryMemory::~ZeBoundaryMemory() {
  for (const auto& p:pages_) {
    ze_release(zeVirtualMemUnmap,context_.context(),p.address,p.bytes);
    ze_release(zePhysicalMemDestroy,context_.context(),p.handle);
  }
  if (reserved_) ze_release(zeVirtualMemFree,context_.context(),reserved_,reserved_bytes_);
}
}
