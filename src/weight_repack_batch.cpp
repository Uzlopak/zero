#include "weight_repack_internal.hpp"
#include "gguf.hpp"
#include "loading_progress.hpp"
#include "startup_trace.hpp"
#include <algorithm>
#include <cstring>

namespace zero {
Status WeightRepack::Impl::ensure_staging() {
  for (auto& slot:staging) if (!slot.handle()) {
    ZERO_ASSIGN(buffer,StagingBuffer::create(ctx,staging_bytes)); slot=std::move(buffer);
  }
  return {};
}
Status WeightRepack::Impl::read_source(std::span<const uint8_t> source,std::span<uint8_t> destination) {
  const auto address=reinterpret_cast<uintptr_t>(source.data()),base=reinterpret_cast<uintptr_t>(mapping);
  if (address<base || address-base>length || source.size()>length-(address-base) || source.size()!=destination.size())
    return failure("repack read outside source mapping");
  if (file) {
    StartupScope reading("pread GGUF into staging");
    ZERO_CHECK(file->read_into(address-base,destination));
    stats.file_bytes+=source.size(); reading.add({.read_bytes=source.size()});
  } else std::memcpy(destination.data(),source.data(),source.size());
  return {};
}
Status WeightRepack::queue_split(std::span<const uint8_t> raw,const Buffer& payload,const Buffer& scales,
    size_t first,size_t total) {
  auto& p=*impl_;
  const auto blocks=raw.size()/34;
  if (raw.empty() || raw.size()%34 || (reinterpret_cast<uintptr_t>(raw.data())&1u) || total>UINT32_MAX/32 ||
      first>total || blocks>total-first || !payload.handle() || !scales.handle() || payload.size()<total*32 ||
      scales.size()<((total+1)/2)*4 || std::max(payload.size(),scales.size())>p.ctx.properties().limits.maxStorageBufferRange)
    return failure("invalid queued dense Q8 split");
  ZERO_CHECK(p.ensure_staging());
  for (size_t offset=0;offset<raw.size();) {
    const size_t start=(p.cursor+3)&~size_t(3);
    const auto available=(p.staging_bytes-start)/34*34;
    if (!available || p.pending.size()==Impl::capacity) { ZERO_CHECK(flush()); continue; }
    const size_t bytes=std::min(available,raw.size()-offset),padded=(bytes+3)&~size_t(3);
    ZERO_CHECK(p.read_source(raw.subspan(offset,bytes),{p.staging[p.batch_slot].data<uint8_t>()+start,bytes}));
    std::memset(p.staging[p.batch_slot].data<uint8_t>()+start+bytes,0,padded-bytes);
    p.cursor=start+padded;
    p.pending.push_back({2,p.staging[p.batch_slot].handle(),p.staging_bytes,payload.handle(),scales.handle(),
        payload.size(),scales.size(),{uint32_t(start),uint32_t(first+offset/34),0,uint32_t(bytes/34),0,0,
          uint32_t(total),uint32_t(bytes/34*8)}});
    offset+=bytes;
  }
  return {};
}
Status WeightRepack::flush() {
  auto& p=*impl_;
  if (p.pending.empty()) return {};
  StartupScope startup("Flush dense Q8 preparation batch");
  ZERO_CHECK(p.staging[p.batch_slot].flush_written(0,p.cursor));
  ZERO_CHECK(p.execute(p.pending));
  uint64_t bytes=0;
  for (const auto& job:p.pending) bytes+=uint64_t(job.params[3])*34;
  LoadingProgress::advance(bytes);
  p.pending.clear(); p.cursor=0; p.batch_slot^=1;
  return {};
}
}
