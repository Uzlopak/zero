#include "ze/dma_page.hpp"
#include "ze/paged.hpp"

#include <algorithm>
#include <cerrno>
#include <linux/dma-buf.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <unistd.h>

namespace zero {
Result<std::shared_ptr<ZeDmaPage>> ZeDmaPage::create(ZeContext& ctx,ze_physical_mem_handle_t physical,size_t bytes) {
  ze_external_memory_export_fd_t out{ZE_STRUCTURE_TYPE_EXTERNAL_MEMORY_EXPORT_FD,nullptr,ZE_EXTERNAL_MEMORY_TYPE_FLAG_DMA_BUF,-1};
  ze_physical_mem_properties_t properties{ZE_STRUCTURE_TYPE_PHYSICAL_MEM_PROPERTIES,&out};
  const auto exported=zePhysicalMemGetProperties(ctx.context(),physical,&properties);
  if (exported==ZE_RESULT_ERROR_UNSUPPORTED_FEATURE || exported==ZE_RESULT_ERROR_UNSUPPORTED_ENUMERATION)
    return failure("device pages cannot be exported as DMA-BUFs",ErrorCode::unsupported);
  ZERO_CHECK(ze_check(exported,"export physical DMA-BUF"));
  if (out.fd<0) return failure("missing DMA-BUF handle",ErrorCode::unsupported);
  auto page=std::shared_ptr<ZeDmaPage>(new ZeDmaPage);
  page->fd_=out.fd;
  if (properties.size<bytes) return failure("undersized physical DMA-BUF",ErrorCode::validation);
  void* cpu=mmap(nullptr,bytes,PROT_READ|PROT_WRITE,MAP_SHARED,out.fd,0);
  if (cpu==MAP_FAILED) return failure("cannot map physical DMA-BUF",ErrorCode::unsupported,errno);
  page->cpu_=static_cast<uint8_t*>(cpu);
  page->size_=bytes;
  return page;
}

ZeDmaPage::~ZeDmaPage() {
  if (size_) munmap(cpu_,size_);
  if (fd_>=0) close(fd_);
}

Status ZeDmaPage::sync(bool begin) {
  dma_buf_sync op{};
  op.flags=DMA_BUF_SYNC_WRITE|(begin?DMA_BUF_SYNC_START:DMA_BUF_SYNC_END);
  while (ioctl(fd_,DMA_BUF_IOCTL_SYNC,&op)<0) {
    if (errno==EINTR || errno==EAGAIN) continue;
    return failure("cannot synchronize expert DMA-BUF",ErrorCode::io,errno);
  }
  writing_=begin;
  return {};
}

Status ZeDmaWrites::append(ZePagedMemory& memory,size_t offset,size_t size,std::vector<iovec>& dst) {
  const size_t end=std::min(memory.committed_,memory.buffer_.size());
  if (!size || offset>=end || size>end-offset || !memory.exportable_)
    return failure("invalid DMA-BUF write range");
  auto it=std::ranges::upper_bound(memory.pages_,offset,{},&ZePagedMemory::Page::offset);
  if (it==memory.pages_.begin()) return failure("missing DMA-BUF page");
  // A projection may straddle several physical allocations. Each allocation
  // is synchronized once even when many disjoint slots share it.
  for (--it;size; ++it) {
    if (it==memory.pages_.end() || !it->dma || offset<it->offset || offset-it->offset>=it->bytes)
      return failure("incomplete DMA-BUF backing");
    auto& page=*it->dma;
    if (page.writing_ && std::ranges::find(active_,&page)==active_.end())
      return failure("DMA-BUF still in use",ErrorCode::io);
    if (!page.writing_) {
      ZERO_CHECK(page.sync(true));
      active_.push_back(&page);
    }
    const size_t local=offset-it->offset;
    const size_t count=std::min(size,it->bytes-local);
    dst.push_back({page.cpu_+local,count});
    offset+=count;
    size-=count;
  }
  return {};
}

Status ZeDmaWrites::finish() {
  Status result;
  for (auto* page:active_) {
    auto status=page->sync(false);
    if (!status && result) result=std::move(status);
  }
  active_.clear();
  return result;
}
ZeDmaWrites::~ZeDmaWrites() {
  if (!active_.empty()) (void)finish();
}
}
