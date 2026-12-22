// The index: what each state and segment occupies, and what goes when the limit is passed.
#include "runner/disk_cache_files.hpp"
#include "runner/disk_cache_names.hpp"

#include <algorithm>
#include <ctime>
#include <iostream>
#include <sys/stat.h>
#include <sys/statvfs.h>

namespace zero {
std::string DiskFiles::segment_path(uint64_t id) const { return root+"zero-seg-"+hex_name(id)+".qzr"; }

void DiskFiles::report_damaged(const std::string& file) const {
  std::cerr<<"cache: removed a damaged or old-format file: "<<given<<'/'<<file<<std::endl;
}

// Readers hold their own descriptors, so a file can go while one of them reads it.
void DiskFiles::erase(size_t index, bool eviction) {
  const auto& entry=entries[index];
  unlink(entry.path.c_str());
  bytes-=entry.bytes;
  for (const auto& ref:entry.segments) {
    const auto found=segments.find(ref.id);
    if (found==segments.end() || --found->second.users) continue;
    unlink(segment_path(ref.id).c_str());
    bytes-=found->second.bytes;
    segments.erase(found);
  }
  if (eviction && metrics) ++metrics->disk_evictions;
  entries.erase(entries.begin()+std::ptrdiff_t(index));
}

void DiskFiles::trim(const std::string& keep) {
  while (bytes>max_bytes) {
    const auto oldest=std::ranges::find_if(entries,[&](const DiskEntry& entry) { return entry.path!=keep; });
    if (oldest==entries.end()) return;
    erase(size_t(oldest-entries.begin()),true);
  }
}

void DiskFiles::expire() {
  if (!policy.max_age) return;
  const auto oldest=policy.now()-policy.max_age;
  for (size_t i=entries.size();i--;)
    if (int64_t(entries[i].used.tv_sec)<oldest) erase(i,true);
}

// The modification time carries recency across restarts.
void DiskFiles::use(size_t index) {
  auto& entry=entries[index];
  entry.used={time_t(policy.now()),0};
  const timespec times[2]{entry.used,entry.used};
  if (utimensat(AT_FDCWD,entry.path.c_str(),times,AT_SYMLINK_NOFOLLOW) && errno!=ENOENT)
    std::cerr<<"cache: cannot touch "<<given<<'/'<<entry.path.substr(root.size())<<std::endl;
  std::rotate(entries.begin()+std::ptrdiff_t(index),entries.begin()+std::ptrdiff_t(index)+1,entries.end());
}

bool DiskFiles::room_for(uint64_t need) {
  const auto available=policy.free_bytes();
  const bool room=available>=policy.keep_free && available-policy.keep_free>=need;
  if (!room && !full)
    std::cerr<<"cache: not written: less than "<<(policy.keep_free>>20)<<" MiB would stay free in "<<given<<std::endl;
  full=!room;
  return room;
}

std::optional<SegmentRef> DiskFiles::stored(const SegmentKey& key, uint32_t from, uint32_t to) const {
  const auto found=known.find(key);
  if (found==known.end() || !segments.contains(found->second.id) || found->second.from!=from || found->second.to!=to)
    return {};
  return found->second;
}
}
