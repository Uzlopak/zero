// What the directory holds, one row per conversation, and removing a row.
#include "runner/disk_cache_files.hpp"

#include <algorithm>

namespace zero {
namespace {
// Entries by row, the longest first in each: a state belongs to the first longer one whose tokens it begins.
std::vector<std::vector<size_t>> chains(const std::vector<DiskEntry>& entries) {
  std::vector<size_t> order(entries.size());
  for (size_t i=0;i<order.size();++i) order[i]=i;
  std::ranges::stable_sort(order,std::ranges::greater{},[&](size_t i) { return entries[i].tokens.size(); });
  std::vector<std::vector<size_t>> rows;
  for (const auto i:order) {
    const auto& entry=entries[i];
    const auto row=std::ranges::find_if(rows,[&](const std::vector<size_t>& chain) {
      const auto& longest=entries[chain.front()];
      return longest.identity==entry.identity && longest.tokens.size()>=entry.tokens.size() &&
             std::ranges::equal(entry.tokens,std::span(longest.tokens).first(entry.tokens.size()));
    });
    if (row==rows.end()) rows.push_back({i});
    else row->push_back(i);
  }
  return rows;
}
}

std::vector<DiskRow> DiskCache::rows() {
  std::lock_guard lock(state_->files.mutex);
  state_->files.expire();
  const auto& files=state_->files;
  std::vector<DiskRow> out;
  for (const auto& chain:chains(files.entries)) {
    const auto& longest=files.entries[chain.front()];
    DiskRow row{longest.identity,0,longest.tokens,0};
    std::map<uint64_t,uint32_t> uses;
    for (const auto i:chain) {
      const auto& entry=files.entries[i];
      row.bytes+=entry.bytes;
      row.used=std::max(row.used,int64_t(entry.used.tv_sec));
      for (const auto& ref:entry.segments) ++uses[ref.id];
    }
    for (const auto& [id,count]:uses)
      if (const auto found=files.segments.find(id);found!=files.segments.end() && found->second.users==count)
        row.bytes+=found->second.bytes;
    out.push_back(std::move(row));
  }
  std::ranges::stable_sort(out,std::ranges::greater{},&DiskRow::used);
  return out;
}

Status DiskCache::remove(const DiskRow& row) {
  auto& state=*state_;
  std::unique_lock lock(state.files.mutex);
  // A write in progress may name files of this row.
  state.changed.wait(lock,[&] { return !state.pending && !state.storing; });
  auto& files=state.files;
  for (const auto& chain:chains(files.entries)) {
    const auto& longest=files.entries[chain.front()];
    if (longest.identity!=row.identity || longest.tokens!=row.tokens) continue;
    std::set<uint64_t> ids;
    std::vector<std::string> paths;
    for (const auto i:chain) {
      paths.push_back(files.entries[i].path);
      for (const auto& ref:files.entries[i].segments) ids.insert(ref.id);
    }
    for (const auto& [segment,ref]:files.known)
      if (ids.contains(ref.id)) files.removed.insert(segment);
    state.gone.push_back({row.identity,row.tokens});
    for (const auto& path:paths) {
      const auto found=std::ranges::find(files.entries,path,&DiskEntry::path);
      if (found!=files.entries.end()) files.erase(size_t(found-files.entries.begin()),false);
    }
    return {};
  }
  return failure("that conversation is no longer in the disk cache");
}

std::vector<DiskRemoved> DiskCache::removed_since(uint64_t& seen) const {
  std::lock_guard lock(state_->files.mutex);
  std::vector<DiskRemoved> out;
  for (;seen<state_->gone.size();++seen) out.push_back(state_->gone[size_t(seen)]);
  return out;
}

uint64_t DiskCache::used() const {
  std::lock_guard lock(state_->files.mutex);
  return state_->files.bytes;
}
uint64_t DiskCache::limit() const { return state_->files.max_bytes; }
size_t DiskCache::min_tokens() const { return state_->files.policy.min_tokens; }
}
