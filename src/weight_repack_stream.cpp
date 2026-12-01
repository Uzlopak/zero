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
    const Buffer& output,const Buffer& scales,std::array<uint32_t,8> params,bool force_staging,bool deferred) {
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
    ZERO_CHECK(stage(raw,grain,shader,output,scales,params));
    if (!deferred) {
      auto submitted=submit_pending();
      const auto retired=drain();
      if (!submitted) { pending.clear(); cursor=0; return submitted; }
      ZERO_CHECK(retired);
    }
  }
  if (discard && !file) {
    StartupScope release("Discard consumed GGUF source pages");
    if (!gguf_memory_pressure(reclaim_below)) return {};
    const auto page=static_cast<uintptr_t>(sysconf(_SC_PAGESIZE));
    if (!page || page>SIZE_MAX/2) return failure("cannot determine page size",ErrorCode::io);
    // Discard only full pages owned by this span, after import teardown or
    // staging copies retire. Border pages may contain a neighbouring tensor.
    const auto start=(address+page-1)/page*page;
    const auto end=(address+raw.size())/page*page;
    if (end>start && madvise(reinterpret_cast<void*>(start),end-start,MADV_DONTNEED)!=0)
      return failure("madvise consumed GGUF source failed",ErrorCode::io);
  }
  return {};
}
}
