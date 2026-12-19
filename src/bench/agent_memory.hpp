#pragma once
#include <cstdint>
#include <map>
#include <mutex>
#include <iosfwd>

namespace zero::agent {
enum class Kind {host,device,reservation};
struct Totals {
  uint64_t host=0,device=0,reserved=0,aliases=0,peak=0,peak_host=0,peak_device=0;
  uint64_t maps=0,unmaps=0,fills=0,fill_bytes=0,waits=0,h2d=0,d2h=0,d2d=0,other=0;
  uint64_t mapped_bytes=0,unmapped_bytes=0;
};
class Ledger {
 public:
  void add(const void*,size_t,Kind);
  void remove(const void*);
  void map(const void*,size_t,uintptr_t handle);
  void unmap(const void*);
  void copy(const void* dst,const void* src,size_t);
  void fill(size_t);
  void wait();
  Totals snapshot();
  void begin_wave();
 private:
  void peak();
  bool device(const void*) const;
  struct Allocation {size_t size;Kind kind;};
  struct Backing {size_t size,count;};
  struct Mapping {size_t size;uintptr_t handle;};
  std::map<uintptr_t,Allocation> blocks_;
  std::map<uintptr_t,Mapping> mappings_;
  std::map<uintptr_t,Backing> backing_;
  std::mutex mutex_;
  Totals t_;
};
void print_memory(std::ostream&,Totals);
Ledger& ledger();
}
