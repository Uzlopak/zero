#include "ze/paged.hpp"
#include "ze/dma_page.hpp"
#include "core/memory.hpp"
#include <algorithm>
#include <limits>
#include <sys/resource.h>

namespace zero {
Result<std::unique_ptr<ZePagedMemory>> ZePagedMemory::create(ZeContext& ctx,size_t bytes,bool exportable) {
  size_t page=0;
  ZERO_CHECK(ze_check(zeVirtualMemQueryPageSize(ctx.context(),ctx.device(),size_t(2)<<20,&page),"zeVirtualMemQueryPageSize"));
  // Every exported page keeps its DMA-BUF descriptor open for CPU sync, so a
  // filling expert cache outgrows the usual soft limit of 1024. A failure here
  // surfaces later as an open error.
  if (rlimit files{}; exportable && !getrlimit(RLIMIT_NOFILE,&files) && files.rlim_cur<files.rlim_max) {
    files.rlim_cur=files.rlim_max;
    (void)setrlimit(RLIMIT_NOFILE,&files);
  }
  return reserve(ctx,bytes,exportable,page);
}
Result<std::unique_ptr<ZePagedMemory>> ZePagedMemory::sequence(ZeContext& ctx,size_t bytes) {
  // The driver can report 2 MiB for a large allocation and 64 KiB for
  // a small one. Keep full growth chunks, but cap the final mapping at
  // the last addressable row rounded to the smaller supported unit.
  constexpr size_t chunk=2u<<20;
  size_t page=0;
  if (zeVirtualMemQueryPageSize(ctx.context(),ctx.device(),64u<<10,&page)==ZE_RESULT_SUCCESS &&
      page && page<chunk && !(chunk%page)) {
    auto memory=reserve(ctx,bytes,false,page);
    if (memory) return memory;
  }
  return create(ctx,bytes);
}
Result<std::unique_ptr<ZePagedMemory>> ZePagedMemory::reserve(ZeContext& ctx,size_t bytes,bool exportable,size_t page) {
  if (!bytes) return failure("paged buffer size is zero");
  if (!page || bytes>std::numeric_limits<size_t>::max()-(page-1))
    return failure("paged buffer size overflows");
  auto out=std::unique_ptr<ZePagedMemory>(new ZePagedMemory(ctx));
  out->page_size_=page;
  out->exportable_=exportable;
  out->reserved_=(bytes+page-1)/page*page;
  out->granule_=std::max(page,((size_t(2)<<20)+page-1)/page*page);
  ZERO_CHECK(ze_check(zeVirtualMemReserve(ctx.context(),nullptr,out->reserved_,&out->buffer_.pointer_),"zeVirtualMemReserve"));
  out->buffer_.context_=ctx.context();
  out->buffer_.size_=bytes;
  return out;
}
Status ZePagedMemory::grow(size_t bytes,bool clear) {
  if (bytes>buffer_.size()) return failure("paged backing exceeds capacity");
  if (bytes<=committed_) return {};
  const size_t unit=clear?granule_:page_size_;
  const size_t padding=(unit-bytes%unit)%unit;
  const size_t wanted=bytes+std::min(padding,reserved_-bytes);
  ZERO_ASSIGN(free,available_memory());
  constexpr auto spare=minimum_free_bytes;
  const auto growth=wanted-committed_;
  if (free<growth || free-growth<spare)
    return failure("not enough memory to grow a paged buffer: short by "+
        std::to_string(growth+spare-free)+" bytes",ErrorCode::unsupported);
  while (committed_<wanted) {
    // Bound the unused tail of a retained mapping after a large prompt fill.
    const size_t count=std::min(clear?granule_:4*granule_,wanted-committed_);
    ze_physical_mem_desc_t desc{ZE_STRUCTURE_TYPE_PHYSICAL_MEM_DESC};
    ze_external_memory_export_desc_t dma{ZE_STRUCTURE_TYPE_EXTERNAL_MEMORY_EXPORT_DESC,nullptr,ZE_EXTERNAL_MEMORY_TYPE_FLAG_DMA_BUF};
    if (exportable_) desc.pNext=&dma;
    desc.flags=ZE_PHYSICAL_MEM_FLAG_ALLOCATE_ON_DEVICE;desc.size=count;
    ze_physical_mem_handle_t physical{};
    const auto created=zePhysicalMemCreate(context_.context(),context_.device(),&desc,&physical);
    if (exportable_ && (created==ZE_RESULT_ERROR_UNSUPPORTED_FEATURE || created==ZE_RESULT_ERROR_UNSUPPORTED_ENUMERATION))
      return failure("exportable device pages unavailable",ErrorCode::unsupported);
    ZERO_CHECK(ze_check(created,"zePhysicalMemCreate"));
    void* address=buffer_.data<char>()+committed_;
    const auto mapped=ze_check(zeVirtualMemMap(context_.context(),address,count,physical,0,ZE_MEMORY_ACCESS_ATTRIBUTE_READWRITE),"zeVirtualMemMap");
    if (!mapped) { zePhysicalMemDestroy(context_.context(),physical);return mapped; }
    const auto zero=clear?context_.fill_zero(address,count):Status{};
    if (!zero) {
      zeVirtualMemUnmap(context_.context(),address,count);zePhysicalMemDestroy(context_.context(),physical);return zero;
    }
    std::shared_ptr<ZeDmaPage> alias;
    if (exportable_) {
      auto result=ZeDmaPage::create(context_,physical,count);
      if (!result) {
        zeVirtualMemUnmap(context_.context(),address,count);
        zePhysicalMemDestroy(context_.context(),physical);
        return std::unexpected(result.error());
      }
      alias=std::move(*result);
    }
    pages_.push_back({committed_,count,physical,std::move(alias)});
    committed_+=count;
  }
  return {};
}
Status ZePagedMemory::trim(size_t keep) {
  if (keep>buffer_.size()) return failure("paged trim exceeds capacity");
  while (!pages_.empty() && pages_.back().offset>=keep) {
    auto& page=pages_.back();
    if (page.bytes) {
      ZERO_CHECK(ze_check(zeVirtualMemUnmap(context_.context(),buffer_.data<char>()+page.offset,page.bytes),
                          "zeVirtualMemUnmap"));
      committed_=page.offset;
      page.bytes=0;
    }
    page.dma.reset();
    ZERO_CHECK(ze_check(zePhysicalMemDestroy(context_.context(),page.handle),"zePhysicalMemDestroy"));
    pages_.pop_back();
  }
  return {};
}
ZePagedMemory::~ZePagedMemory() {
  for (auto& page:pages_) {
    page.dma.reset();
    if (page.bytes) ze_release(zeVirtualMemUnmap,context_.context(),buffer_.data<char>()+page.offset,page.bytes);
    ze_release(zePhysicalMemDestroy,context_.context(),page.handle);
  }
  if (buffer_.mapped()) ze_release(zeVirtualMemFree,context_.context(),buffer_.mapped(),reserved_);
}
}
