#include "core/memory.hpp"

#include <fstream>

namespace zero {
Result<uint64_t> available_memory() {
  std::ifstream info("/proc/meminfo");
  std::string key;
  uint64_t total=0;
  bool found=false;
  for (uint64_t kib=0;info>>key>>kib;info.ignore(64,'\n')) {
    if (key!="MemAvailable:" && key!="GPUReclaim:") continue;
    found=found || key=="MemAvailable:";
    total+=kib*1024;
  }
  if (!found) return failure("cannot read MemAvailable",ErrorCode::io);
  return total;
}
}
