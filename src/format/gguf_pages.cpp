#include "format/gguf.hpp"
#include <fcntl.h>
#include <algorithm>
#include <chrono>
#include <fstream>
#include <mutex>
#include <optional>
#include <sys/mman.h>
#include <unistd.h>

namespace zero {
namespace {
std::optional<uint64_t> available_memory() {
  std::ifstream input("/proc/meminfo");
  std::string line;
  while (std::getline(input,line)) {
    if (!line.starts_with("MemAvailable:")) continue;
    const auto start=line.find_first_not_of(" \t",13);
    if (start==line.npos) return {};
    const auto end=line.find_first_of(" \t",start);
    auto value=parse_number<uint64_t>(std::string_view(line).substr(start,end-start),"MemAvailable");
    if (value && *value<=UINT64_MAX/1024) return *value*1024;
    return {};
  }
  return {};
}
}
namespace {
// A load asks once per tensor, so one reading serves for 100 ms, far shorter than memory takes to fill.
std::optional<uint64_t> recent_available_memory() {
  static std::mutex mutex;
  static std::chrono::steady_clock::time_point read_at;
  static std::optional<uint64_t> value;
  const std::lock_guard lock(mutex);
  const auto now=std::chrono::steady_clock::now();
  if (!value || now-read_at>std::chrono::milliseconds(100)) {
    value=available_memory();
    read_at=now;
  }
  return value;
}
}
bool gguf_memory_pressure(uint64_t reclaim_below) {
  if (!reclaim_below) return false;
  const auto available=recent_available_memory();
  return available && *available<reclaim_below;
}
Status prefetch_mapped_pages(std::span<const uint8_t> mapping,std::span<const uint8_t> source) {
  const auto base=reinterpret_cast<uintptr_t>(mapping.data());
  const auto address=reinterpret_cast<uintptr_t>(source.data());
  if (!mapping.data() || mapping.size()>UINTPTR_MAX-base || address<base ||
      address-base>mapping.size() || source.size()>mapping.size()-(address-base))
    return failure("GGUF prefetch source outside mapping");
  if (source.empty()) return {};
  const long page_size=sysconf(_SC_PAGESIZE);
  if (page_size<=0) return failure("cannot determine page size",ErrorCode::io);
  const auto page=static_cast<uintptr_t>(page_size);
  const auto mapped_end=(base+mapping.size())/uintptr_t(page)*uintptr_t(page);
  if (mapped_end<=base) return {};
  const auto first=std::max(address/uintptr_t(page)*uintptr_t(page),
      (base+page-1)/uintptr_t(page)*uintptr_t(page));
  const auto source_end=address+source.size();
  const auto end=source_end>=mapped_end?mapped_end:
      (source_end+page-1)/uintptr_t(page)*uintptr_t(page);
  if (end>first && madvise(reinterpret_cast<void*>(first),end-first,MADV_WILLNEED)!=0)
    return failure("madvise GGUF prefetch failed",ErrorCode::io);
  return {};
}
Status GgufFile::discard_source_pages(std::span<const uint8_t> source,uint64_t reclaim_below) const {
  const auto base=reinterpret_cast<uintptr_t>(data());
  const auto address=reinterpret_cast<uintptr_t>(source.data());
  if (!data() || address<base || address-base>size_ || source.size()>size_-(address-base))
    return failure("consumed GGUF source outside mapping");
  const long page_size=sysconf(_SC_PAGESIZE);
  if (page_size<=0) return failure("cannot determine page size",ErrorCode::io);
  const auto page=static_cast<size_t>(page_size);
  const size_t first=(address-base+page-1)/page*page;
  const size_t end=(address-base+source.size())/page*page;
  if (end<=first) return {};
  // Both PTE unmapping and file-cache eviction are pressure-dependent. Keep
  // warm source mappings intact when RAM is available for the next startup.
  if (!gguf_memory_pressure(reclaim_below)) return {};
  if (madvise(static_cast<uint8_t*>(mapping_)+first,end-first,MADV_DONTNEED)!=0)
    return failure("madvise consumed GGUF source failed",ErrorCode::io);
  const int result=posix_fadvise(fd_,off_t(first),off_t(end-first),POSIX_FADV_DONTNEED);
  if (result) return failure("posix_fadvise consumed GGUF source failed: "+std::to_string(result),ErrorCode::io);
  return {};
}
}
