#include "core/memory.hpp"
#include "core/test_support.hpp"
#include <filesystem>
#include <fstream>
#include <unistd.h>

using namespace zero;
int main() {
  char pattern[]="/tmp/zero-memory-XXXXXX";
  test_require(mkdtemp(pattern)!=nullptr,"create memory fixtures");
  const std::string dir=pattern, cg=dir+"/groups", child=cg+"/leaf";
  std::error_code ec;
  test_require(std::filesystem::create_directories(child,ec),"create cgroup hierarchy");
  const auto read=[&]{return memory_budget(dir+"/meminfo",dir+"/cgroup",dir+"/mountinfo");};
  const auto missing=read();
  test_require(!missing && missing.error().message.find(dir+"/meminfo")!=std::string::npos &&
               missing.error().native_code.has_value(),"meminfo open failure identifies path and system error");
  std::ofstream(dir+"/meminfo")<<"MemTotal: 100 kB\nMemAvailable: 32 kB\nGPUReclaim: 12 kB\n";
  std::ofstream(dir+"/cgroup")<<"0::/tenant/leaf\n";
  std::ofstream(dir+"/mountinfo")<<"12 11 0:44 /tenant "<<cg<<" rw,nosuid shared:5 - cgroup2 cgroup rw\n";
  std::ofstream(cg+"/memory.max")<<"max\n";
  auto m=test_value(read());
  test_require(m.host==44*1024 && m.available()==m.host && !m.cgroup,"unlimited parent and controller absent on leaf");
  std::ofstream(child+"/memory.max")<<"40960\n";
  std::ofstream(child+"/memory.current")<<"1024\n";
  std::ofstream(cg+"/memory.max")<<"98304\n";
  std::ofstream(cg+"/memory.current")<<"82000\n";
  m=test_value(read());
  test_require(m.available()==16304 && m.cgroup==16304,"tightest remaining budget across ancestors");
  // File cache the kernel would reclaim is not counted as used.
  std::ofstream(cg+"/memory.stat")<<"anon 5\ninactive_file 20000\n";
  test_require(test_value(read()).cgroup==36304,"reclaimable file cache of an ancestor");
  std::ofstream(cg+"/memory.stat")<<"inactive_file 90000\n";
  test_require(test_value(read()).cgroup==39936,"more file cache than the current charge");
  std::ofstream(cg+"/memory.stat")<<"inactive_file x\n";
  test_require(!read(),"unreadable file cache size");
  std::filesystem::remove(cg+"/memory.stat",ec);
  std::ofstream(child+"/memory.current")<<"81920\n";
  test_require(test_value(read()).available()==0,"overcommitted group underflow");
  std::ofstream(child+"/memory.current")<<"bad\n";
  test_require(!read(),"finite limit with unreadable usage");
  std::ofstream(dir+"/cgroup")<<"7:cpu,memory:/leaf\n";
  std::ofstream(dir+"/mountinfo")<<"12 11 0:44 / "<<cg<<" rw,nosuid - cgroup cgroup rw,memory,cpu\n";
  std::ofstream(child+"/memory.limit_in_bytes")<<"102400\n";
  std::ofstream(child+"/memory.usage_in_bytes")<<"1024\n";
  m=test_value(read());
  test_require(m.available()==m.host && m.cgroup==101376,"host bound, v1 memory controller");
  // Version 1 gives the cache of the group and its descendants as total_inactive_file.
  std::ofstream(child+"/memory.stat")<<"inactive_file 5\ntotal_inactive_file 1024\n";
  test_require(test_value(read()).cgroup==102400,"reclaimable file cache, v1");
  // No such file means no control groups; a file that cannot be opened is an error.
  test_require(!test_value(memory_budget(dir+"/meminfo",dir+"/none",dir+"/mountinfo")).cgroup,"no control groups");
  test_require(!memory_budget(dir+"/meminfo",dir+"/meminfo/cgroup",dir+"/mountinfo") &&
      !memory_budget(dir+"/meminfo",dir+"/cgroup",dir+"/meminfo/mountinfo"),"unreadable group files");
  std::ofstream(dir+"/meminfo")<<"MemTotal: 123 kB\n";
  test_require(!read(),"missing MemAvailable");
  std::ofstream(dir+"/meminfo")<<"MemAvailable: 18446744073709551615 kB\n";
  test_require(!read(),"host memory byte overflow");
  std::filesystem::remove_all(dir,ec);
  test_require(!ec,"remove memory fixtures");
}
