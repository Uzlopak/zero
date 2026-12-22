// A restore: every file is opened under the lock, then read without it.
#include "runner/disk_cache_files.hpp"
#include "runner/disk_cache_names.hpp"

#include <algorithm>

namespace zero {
namespace {
File open_file(const std::string& path) { return File(::open(path.c_str(),O_RDONLY|O_NOFOLLOW|O_CLOEXEC|O_NONBLOCK)); }
}

Result<DiskCache::Entry> DiskFiles::load(const DiskEntry& entry, const HostAlloc& memory) {
  std::unique_lock lock(mutex);
  const File state=open_file(entry.path);
  std::vector<File> rows;
  for (const auto& ref:entry.segments) rows.push_back(open_file(segment_path(ref.id)));
  // Checked before the lock goes: an eviction during the reads unlinks files these descriptors still read.
  struct stat st{};
  bool present=state.regular(st);
  const bool sized=present && uint64_t(st.st_size)==entry.bytes;
  std::vector<bool> usable;
  for (const auto& file:rows) {
    struct stat other{};
    usable.push_back(file.regular(other));
  }
  lock.unlock();

  std::shared_ptr<Checkpoint> loaded;
  std::optional<size_t> damaged;  // a segment's index
  if (sized) {
    ZERO_ASSIGN(read,read_state_file(state.path(),entry.identity,memory));
    if (read && read->tokens==entry.tokens) loaded=std::move(read);
  }
  for (size_t i=0;loaded && i<rows.size();++i) {
    std::shared_ptr<Segment> segment;
    present=usable[i];
    if (present) {
      ZERO_ASSIGN(read,read_segment_file(rows[i].path(),entry.identity,entry.segments[i],memory));
      segment=std::move(read);
    }
    if (!segment) {
      loaded.reset();
      damaged=i;
    } else loaded->segments.push_back(std::move(segment));
  }

  lock.lock();
  if (loaded) {
    if (metrics) {
      uint64_t total=entry.bytes;
      for (const auto& ref:entry.segments)
        if (const auto found=segments.find(ref.id);found!=segments.end()) total+=found->second.bytes;
      metrics->disk_read_bytes+=total;
    }
    for (size_t i=0;i<loaded->segments.size();++i) known[loaded->segments[i]]=entry.segments[i];
    const auto it=std::ranges::find(entries,entry.path,&DiskEntry::path);
    if (it!=entries.end()) use(size_t(it-entries.begin()));
    return DiskCache::Entry(std::move(loaded));
  }
  // A file that was removed is an ordinary miss; a present but unusable one is named. A bad segment takes every
  // state that names it.
  const auto bad=damaged?std::optional(entry.segments[*damaged].id):std::nullopt;
  if (present) report_damaged((bad?segment_path(*bad):entry.path).substr(root.size()));
  for (size_t i=entries.size();i--;) {
    const bool named=bad && std::ranges::contains(entries[i].segments,*bad,&SegmentRef::id);
    if (named || entries[i].path==entry.path) erase(i,false);
  }
  return DiskCache::Entry{};
}
}
