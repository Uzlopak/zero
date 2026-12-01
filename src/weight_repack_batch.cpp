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
    if (!reading_source.empty()) {
      if (reading_source.data()!=source.data() || reading_source.size()!=source.size())
        return failure("staging reader source differs from queued chunk",ErrorCode::internal);
      const auto loaded=read->wait(); reading_source={}; ZERO_CHECK(loaded);
    } else ZERO_CHECK(file->read_into(address-base,destination));
    stats.file_bytes+=source.size(); reading.add({.read_bytes=source.size()});
  } else {
    if (!copy) { ZERO_ASSIGN(workers,StagingCopy::create(copy_workers)); copy=std::move(workers); }
    ZERO_CHECK(copy->start(destination,source)); copy->wait();
  }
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
  return p.stage(raw,34,2,payload,scales,{0,uint32_t(first),0,uint32_t(blocks),0,0,
      uint32_t(total),uint32_t(blocks*8)});
}
Status WeightRepack::Impl::stage(std::span<const uint8_t> raw,size_t grain,uint32_t shader,
    const Buffer& output,const Buffer& scales,std::array<uint32_t,8> params) {
  const auto append=[&]()->Status {
    if (grain>staging_bytes) return failure("one weight repack unit exceeds staging capacity");
    ZERO_CHECK(ensure_staging());
    const auto submit=[&](size_t offset)->Status {
      if (file && offset<raw.size()) {
        const auto next=batch_slot^1;
        ZERO_CHECK(wait_slot(next));
        if (!read) { ZERO_ASSIGN(worker,StagingRead::create()); read=std::move(worker); }
        const auto bytes=std::min(staging_bytes/grain*grain,raw.size()-offset);
        const auto source=raw.subspan(offset,bytes);
        const auto address=reinterpret_cast<uintptr_t>(source.data()),base=reinterpret_cast<uintptr_t>(mapping);
        if (address<base || address-base>length || bytes>length-(address-base))
          return failure("repack read outside source mapping");
        // Begin disk I/O before submission so it overlaps a slow host submit
        // as well as GPU execution. The reader owns the other retired slot.
        ZERO_CHECK(read->start(*file,address-base,{staging[next].data<uint8_t>(),bytes}));
        reading_source=source;
      }
      return submit_pending();
    };
    for (size_t offset=0;offset<raw.size();) {
      // The slot's timeline value also owns its descriptors, parameters and
      // command buffer. Retire it before CPU writes or resetting any resources.
      if (!cursor) ZERO_CHECK(wait_slot(batch_slot));
      const size_t start=(cursor+3)&~size_t(3);
      const size_t available=(staging_bytes-start)/grain*grain;
      if (!available || pending.size()==capacity) { ZERO_CHECK(submit(offset)); continue; }
      const size_t bytes=std::min(available,raw.size()-offset),padded=(bytes+3)&~size_t(3);
      ZERO_CHECK(read_source(raw.subspan(offset,bytes),{staging[batch_slot].data<uint8_t>()+start,bytes}));
      std::memset(staging[batch_slot].data<uint8_t>()+start+bytes,0,padded-bytes);
      auto part=params; part[0]=uint32_t(start);
      part[1]+=uint32_t(shader==2?offset/34:offset/4);
      part[7]=uint32_t(shader==2?bytes/34*8:bytes/4);
      if (shader==2) part[3]=uint32_t(bytes/34);
      else part[4]=uint32_t(bytes/grain);
      pending.push_back({shader,staging[batch_slot].handle(),staging_bytes,output.handle(),scales.handle(),
          output.size(),scales.size(),part});
      cursor=start+padded; offset+=bytes;
      if (cursor==staging_bytes) ZERO_CHECK(submit(offset));
    }
    return {};
  };
  auto result=append();
  if (!result) {
    if (!reading_source.empty()) {
      const auto loaded=read->wait(); reading_source={};
      if (!loaded) result.error().message+="; reader: "+loaded.error().message;
    }
    pending.clear(); cursor=0;
    const auto retired=drain();
    if (!retired) result.error().message+="; drain: "+retired.error().message;
  }
  return result;
}
Status WeightRepack::Impl::submit_pending() {
  if (pending.empty()) return {};
  ZERO_CHECK(staging[batch_slot].flush_written(0,cursor));
  ZERO_CHECK(execute(pending,batch_slot));
  uint64_t bytes=0;
  for (const auto& job:pending) bytes+=job.shader==2?uint64_t(job.params[3])*34:uint64_t(job.params[7])*4;
  LoadingProgress::advance(bytes);
  pending.clear(); cursor=0; batch_slot^=1;
  return {};
}
Status WeightRepack::flush() {
  StartupScope startup("Flush weight preparation ring");
  // Even a failed record/submit must drain previously submitted slots before
  // callers release borrowed destinations while unwinding an input error.
  auto submitted=impl_->submit_pending();
  const auto drained=impl_->drain();
  if (!submitted) { impl_->pending.clear(); impl_->cursor=0; return submitted; }
  return drained;
}
}
