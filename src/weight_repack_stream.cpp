#include "weight_repack_internal.hpp"
#include "startup_trace.hpp"
#include "gguf.hpp"
#include "loading_progress.hpp"
#include <algorithm>
#include <cstring>
#include <sys/mman.h>
#include <unistd.h>

namespace zero {
Status WeightRepack::Impl::stream(std::span<const uint8_t> raw,size_t grain,uint32_t shader,
    const Buffer& output,const Buffer& scales,std::array<uint32_t,8> params,bool force_staging) {
  const auto address=reinterpret_cast<uintptr_t>(raw.data());
  const auto base=reinterpret_cast<uintptr_t>(mapping);
  if (address<base || address-base>length || raw.size()>length-(address-base))
    return failure("weight repack source outside its borrowed mapping");
  bool imported=false;
  if (!force_staging && writable && alignment && raw.size()<=SIZE_MAX-(alignment-1)) {
    const auto start=address/alignment*alignment;
    const auto bytes=(address-start+raw.size()+alignment-1)/alignment*alignment;
    if (start>=base && bytes<=length-(start-base) && bytes<=ctx.properties().limits.maxStorageBufferRange && bytes<=UINT32_MAX) {
      StartupScope source_scope("Import GGUF tensor for GPU repack");
      // Import-only: a rejected host pointer must never trigger a tensor-sized
      // fallback copy. The bounded staging path below handles that case.
      auto source=HostImportedBuffer::create(ctx,reinterpret_cast<void*>(start),bytes,false);
      if (source) {
        source_scope.add({.buffer_bytes=bytes,.allocated_bytes=bytes,.allocations=1});
        params[0]=uint32_t(address-start);
        ZERO_CHECK(dispatch(shader,source->handle(),bytes,output,scales,params));
        LoadingProgress::advance(raw.size());
        imported=true;
      }
    }
  }
  if (!imported) {
    StartupScope upload("Stream GGUF through bounded GPU staging");
    const size_t chunk=staging_bytes/grain*grain;
    if (!chunk) return failure("one weight repack unit exceeds staging capacity");
    ZERO_CHECK(ensure_staging());
    if (file && !read) { ZERO_ASSIGN(worker,StagingRead::create()); read=std::move(worker); }
    if (!file && !copy) {
      ZERO_ASSIGN(workers,StagingCopy::create(copy_workers)); copy=std::move(workers);
    }
    const auto size_at=[&](size_t offset) { return std::min(chunk,raw.size()-offset); };
    const auto start_read=[&](size_t offset,size_t slot)->Status {
      const auto bytes=size_at(offset);
      std::span<uint8_t> destination{staging[slot].data<uint8_t>(),bytes};
      if (file) return read->start(*file,address-base+offset,destination);
      return copy->start(destination,raw.subspan(offset,bytes));
    };
    const auto finish_read=[&]()->Status {
      if (file) return read->wait();
      copy->wait(); return {};
    };
    ZERO_CHECK(start_read(0,0)); ZERO_CHECK(finish_read());
    if (file) stats.file_bytes+=size_at(0);
    for (size_t offset=0;offset<raw.size();offset+=chunk) {
      const size_t bytes=size_at(offset),slot=(offset/chunk)&1;
      const size_t padded=(bytes+3)&~size_t(3);
      std::memset(staging[slot].data<uint8_t>()+bytes,0,padded-bytes);
      // The reader has retired this slot. Publish its bytes and word padding
      // before submission; the other slot may still be filled independently.
      ZERO_CHECK(staging[slot].flush_written(0,padded));
      if (offset+bytes<raw.size()) {
        // A sequential pread writes the next mapped staging slot directly;
        // no GGUF payload page is faulted into the process's source mapping.
        ZERO_CHECK(start_read(offset+bytes,slot^1));
      }
      auto part=params; part[0]=0;
      part[1]+=uint32_t(shader==2 ? offset/34 : offset/4);
      part[7]=uint32_t(shader==2 ? bytes/34*8 : bytes/4);
      if (shader==2) part[3]=uint32_t(bytes/34);
      else part[4]=uint32_t(bytes/grain);
      // Retire the other slot's borrowed spans even if GPU submission fails.
      auto submitted=dispatch(shader,staging[slot].handle(),padded,output,scales,part);
      const auto loaded=offset+bytes<raw.size()?finish_read():Status{};
      ZERO_CHECK(submitted);
      ZERO_CHECK(loaded);
      if (file && offset+bytes<raw.size()) stats.file_bytes+=size_at(offset+bytes);
      LoadingProgress::advance(bytes);
    }
    if (file) upload.add({.read_bytes=raw.size()});
  }
  if (discard && !file) {
    StartupScope release("Discard consumed GGUF source pages");
    if (!gguf_memory_pressure(reclaim_below)) return {};
    const auto page=static_cast<uintptr_t>(sysconf(_SC_PAGESIZE));
    if (!page || page>SIZE_MAX/2) return failure("cannot determine page size",ErrorCode::io);
    // Discard only full pages owned by this span, after import teardown and the
    // GPU fence. Border pages may contain a neighbouring tensor or metadata.
    const auto start=(address+page-1)/page*page;
    const auto end=(address+raw.size())/page*page;
    if (end>start && madvise(reinterpret_cast<void*>(start),end-start,MADV_DONTNEED)!=0)
      return failure("madvise consumed GGUF source failed",ErrorCode::io);
  }
  return {};
}
}
