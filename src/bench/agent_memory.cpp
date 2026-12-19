#include "bench/agent_memory.hpp"
#include <format>
#include <ostream>

namespace zero::agent {
Ledger& ledger() {static Ledger instance;return instance;}
void Ledger::peak() {
  if(t_.host+t_.device>t_.peak) {
    t_.peak=t_.host+t_.device;t_.peak_host=t_.host;t_.peak_device=t_.device;
  }
}
void Ledger::add(const void* ptr,size_t bytes,Kind kind) {
  std::lock_guard lock(mutex_);
  blocks_.emplace(uintptr_t(ptr),Allocation{bytes,kind});
  (kind==Kind::reservation?t_.reserved:kind==Kind::device?t_.device:t_.host)+=bytes;
  peak();
}
void Ledger::remove(const void* ptr) {
  std::lock_guard lock(mutex_);
  const auto it=blocks_.find(uintptr_t(ptr));
  if(it==blocks_.end()) return;
  const auto [size,kind]=it->second;
  (kind==Kind::reservation?t_.reserved:kind==Kind::device?t_.device:t_.host)-=size;
  blocks_.erase(it);
}
void Ledger::map(const void* ptr,size_t bytes,uintptr_t id) {
  std::lock_guard lock(mutex_);
  mappings_.emplace(uintptr_t(ptr),Mapping{bytes,id});
  auto& block=backing_[id];
  if(block.count++) ++t_.aliases;
  else {t_.device+=bytes;t_.mapped_bytes+=bytes;block.size=bytes;}
  ++t_.maps;peak();
}
void Ledger::unmap(const void* ptr) {
  std::lock_guard lock(mutex_);
  const auto it=mappings_.find(uintptr_t(ptr));
  if(it==mappings_.end()) return;
  const auto block=backing_.find(it->second.handle);
  if(--block->second.count) --t_.aliases;
  else {
    t_.device-=block->second.size;
    t_.unmapped_bytes+=block->second.size;
    backing_.erase(block);
  }
  mappings_.erase(it);++t_.unmaps;
}
bool Ledger::device(const void* ptr) const {
  const uintptr_t p=uintptr_t(ptr);
  auto mapping=mappings_.upper_bound(p);
  if(mapping!=mappings_.begin()) {
    --mapping;
    if(p-mapping->first<mapping->second.size) return true;
  }
  auto it=blocks_.upper_bound(p);
  if(it==blocks_.begin()) return false;
  --it;
  return p-it->first<it->second.size && it->second.kind==Kind::device;
}
void Ledger::copy(const void* dst,const void* src,size_t bytes) {
  std::lock_guard lock(mutex_);
  const bool d=device(dst),s=device(src);
  (d?(s?t_.d2d:t_.h2d):(s?t_.d2h:t_.other))+=bytes;
}
void Ledger::fill(size_t bytes) {std::lock_guard lock(mutex_);++t_.fills;t_.fill_bytes+=bytes;}
void Ledger::wait() {std::lock_guard lock(mutex_);++t_.waits;}
Totals Ledger::snapshot() {std::lock_guard lock(mutex_);return t_;}
void Ledger::begin_wave() {
  std::lock_guard lock(mutex_);
  t_={t_.host,t_.device,t_.reserved,t_.aliases};
  peak();
}
void print_memory(std::ostream& out,Totals t) {
  out<<std::format(R"({{"kind":"level_zero","host_shared_bytes":{},"device_bytes":{},"reserved_bytes":{},"shared_mappings":{},"peak_bytes":{},"host_at_peak":{},"device_at_peak":{},"maps":{},"unmaps":{},"mapped_bytes":{},"unmapped_bytes":{},"fills":{},"fill_bytes":{},"queue_waits":{},"h2d":{},"d2h":{},"d2d":{},"other_copy_bytes":{}}})",
      t.host,t.device,t.reserved,t.aliases,t.peak,t.peak_host,t.peak_device,t.maps,t.unmaps,
      t.mapped_bytes,t.unmapped_bytes,t.fills,t.fill_bytes,t.waits,
      t.h2d,t.d2h,t.d2d,t.other)<<'\n';
}
}
