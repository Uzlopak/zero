// One write: new segments first, each under its final name, then the state, so a state never names a missing file.
#include "runner/disk_cache_files.hpp"
#include "runner/disk_cache_names.hpp"

#include <algorithm>
#include <cstdio>
#include <sys/random.h>
#include <unistd.h>

namespace zero {
namespace {
struct Written {
  DiskFiles& files;
  std::vector<uint64_t> ids;
  bool kept=false;
  ~Written() { if (!kept) for (const auto id:ids) unlink(files.segment_path(id).c_str()); }
};
[[nodiscard]] Result<uint64_t> size_of(const std::string& path, timespec* used=nullptr) {
  struct stat st{};
  if (stat(path.c_str(),&st)) return failure("cannot stat disk cache entry",ErrorCode::io,errno);
  if (used) *used=st.st_mtim;
  return uint64_t(st.st_size);
}
}

Status DiskFiles::write(const WriteJob& job, std::span<uint8_t> buffer) {
  uint64_t need=0;
  for (const auto& kept:job.state.whole) need+=kept.size;
  for (const auto& segment:job.segments)
    if (!segment.file)
      for (const auto& rows:segment.rows.rows) need+=rows.size;
  if (!room_for(need)) return {};
  Written written{*this,{}};
  std::vector<SegmentRef> refs;
  std::vector<uint64_t> sizes;
  for (const auto& segment:job.segments) {
    if (segment.file) {
      refs.push_back(*segment.file);
      sizes.push_back(0);
      continue;
    }
    SegmentRef ref{0,0,segment.rows.from,segment.rows.to};
    if (getrandom(&ref.id,sizeof ref.id,0)!=sizeof ref.id) return failure("cannot name a cache segment",ErrorCode::io);
    written.ids.push_back(ref.id);
    ZERO_ASSIGN(checksum,write_segment_file(segment_path(ref.id),job.identity,segment.rows,buffer));
    ref.checksum=checksum;
    ZERO_ASSIGN(size,size_of(segment_path(ref.id)));
    refs.push_back(ref);
    sizes.push_back(size);
  }
  ZERO_CHECK(write_state_file(staging,job.identity,job.state,refs,buffer));
  timespec used{};
  ZERO_ASSIGN(size,size_of(staging,&used));
  // Too large together for the limit: nothing is kept and nothing else makes room for it.
  uint64_t whole=size;
  for (size_t i=0;i<refs.size();++i) {
    if (!job.segments[i].file) { whole+=sizes[i]; continue; }
    std::lock_guard lock(mutex);
    const auto found=segments.find(refs[i].id);
    if (found==segments.end()) return {};  // its file went while this one was being written
    whole+=found->second.bytes;
  }
  if (whole>max_bytes) { unlink(staging.c_str()); return {}; }

  std::string path=root+"zero-"+hex_name(job.identity)+"-"+staging.substr(staging.size()-6)+".qzc";
  // A token prefix is not a unique filename. Never replace an unrelated file on publication.
  std::string unique=root+".zero-stage-XXXXXX";
  const File next{mkostemp(unique.data(),O_CLOEXEC)};
  if (next.fd<0) return failure("cannot reserve disk cache stage",ErrorCode::io,errno);
  if (renameat2(AT_FDCWD,staging.c_str(),AT_FDCWD,path.c_str(),RENAME_NOREPLACE)) {
    const int error=errno;
    unlink(unique.c_str());
    return failure("cannot publish disk cache entry",ErrorCode::io,error);
  }
  staging=std::move(unique);

  std::lock_guard lock(mutex);
  for (size_t i=0;i<refs.size();++i)  // checked again: a damaged file may have gone meanwhile
    if (job.segments[i].file && !segments.contains(refs[i].id)) { unlink(path.c_str()); return {}; }
  written.kept=true;
  std::erase_if(known,[](const auto& item) { return item.first.expired(); });
  uint64_t added=size;
  for (size_t i=0;i<refs.size();++i) {
    auto& segment=segments[refs[i].id];
    ++segment.users;
    if (job.segments[i].file) continue;
    added+=segment.bytes=sizes[i];
    if (!job.segments[i].origin.expired()) known[job.segments[i].origin]=refs[i];
  }
  bytes+=added;
  if (metrics) metrics->disk_written_bytes+=added;
  used={time_t(policy.now()),0};
  entries.push_back({job.identity,size,job.state.tokens,path,used,std::move(refs)});
  const auto& tokens=job.state.tokens;
  if (!job.replaces.empty() && job.replaces.size()<tokens.size() &&
      std::ranges::equal(job.replaces,std::span(tokens).first(job.replaces.size()))) {
    const auto old=std::ranges::find_if(entries,[&](const DiskEntry& entry) {
      return entry.identity==job.identity && entry.tokens==job.replaces;
    });
    if (old!=entries.end()) erase(size_t(old-entries.begin()),false);
  }
  expire();
  trim(path);
  return {};
}
}
