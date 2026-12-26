#include "core/memory.hpp"

#include <algorithm>
#include <cerrno>
#include <filesystem>
#include <fstream>
#include <sstream>
#include <vector>

namespace zero {
namespace {
[[nodiscard]] Result<uint64_t> host_bytes(const std::string& path) {
  std::ifstream info(path);
  if (!info) {
    const int error=errno;
    return failure("cannot open "+path+": "+std::error_code(error,std::generic_category()).message(),ErrorCode::io,error);
  }
  std::string key,number;
  uint64_t total=0;
  bool found=false;
  while (info>>key>>number) {
    info.ignore(1024,'\n');
    if (key!="MemAvailable:" && key!="GPUReclaim:") continue;
    ZERO_ASSIGN(kib,parse_number<uint64_t>(number,key));
    if (kib>(UINT64_MAX-total)/1024) return failure("host memory size overflow",ErrorCode::io);
    found=found || key=="MemAvailable:";
    total+=kib*1024;
  }
  if (info.bad()) return failure("cannot read "+path,ErrorCode::io);
  if (!found) return failure("cannot read MemAvailable from "+path,ErrorCode::io);
  return total;
}

bool has_memory(const std::string& list) { return (","+list+",").contains(",memory,"); }

// Linux mountinfo quotes whitespace and backslashes as octal byte escapes.
std::string unescape(std::string_view text) {
  std::string out;
  for (size_t i=0;i<text.size();++i) {
    if (text[i]=='\\' && text.size()-i>=4) {
      unsigned value=0;
      const auto end=text.data()+i+4;
      auto parsed=std::from_chars(text.data()+i+1,end,value,8);
      if (parsed.ec==std::errc{} && parsed.ptr==end && value<=255) {
        out+=char(value);
        i+=3;
        continue;
      }
    }
    out+=text[i];
  }
  return out;
}

// `stat` names the group's file cache under the key `reclaimable`; its usage counts that cache as well.
struct Group { std::string limit,usage,stat,reclaimable; };

[[nodiscard]] Status cannot_read(const std::string& path) {
  const int error=errno;
  return failure("cannot read "+path+": "+std::error_code(error,std::generic_category()).message(),ErrorCode::io,error);
}

// A missing file means no control groups; passing over any other failure would silently lift a limit.
[[nodiscard]] Result<std::vector<Group>> groups(const std::string& membership,const std::string& mounts) {
  std::ifstream members(membership);
  if (!members && errno!=ENOENT) ZERO_CHECK(cannot_read(membership));
  std::ifstream mountinfo(mounts);
  if (!mountinfo && errno!=ENOENT) ZERO_CHECK(cannot_read(mounts));
  std::string line,v1,v2;
  while (std::getline(members,line)) {
    const auto first=line.find(':');
    if (first==line.npos) continue;
    const auto last=line.find(':',first+1);
    if (last==line.npos) continue;
    if (line.starts_with("0::")) v2=line.substr(last+1);
    else if (has_memory(line.substr(first+1,last-first-1))) v1=line.substr(last+1);
  }
  std::vector<Group> result;
  while (std::getline(mountinfo,line)) {
    const auto sep=line.find(" - ");
    if (sep==line.npos) continue;
    std::istringstream fs(line.substr(sep+3));
    std::string type,unused,options;
    if (!(fs>>type>>unused>>options)) continue;
    const bool unified=type=="cgroup2";
    if (!unified && (type!="cgroup" || !has_memory(options))) continue;
    const auto& member=unified?v2:v1;
    if (member.empty() || member[0]!='/') continue;
    std::istringstream fields(line.substr(0,sep));
    std::string root,mount;
    if (!(fields>>unused>>unused>>unused>>root>>mount)) continue;
    const std::filesystem::path base=unescape(mount);
    auto relative=std::filesystem::path(member).lexically_relative(unescape(root));
    if (relative.empty() || *relative.begin()=="..") continue;
    // A child can be unlimited while a shared ancestor is close to its limit.
    auto directory=relative=="."?base:base/relative;
    for (;;) {
      result.push_back({directory/(unified?"memory.max":"memory.limit_in_bytes"),
                        directory/(unified?"memory.current":"memory.usage_in_bytes"),directory/"memory.stat",
                        unified?"inactive_file":"total_inactive_file"});
      if (directory==base || directory==directory.root_path()) break;
      directory=directory.parent_path();
    }
  }
  if (members.bad()) return failure("cannot read "+membership,ErrorCode::io);
  if (mountinfo.bad()) return failure("cannot read "+mounts,ErrorCode::io);
  return result;
}

// File cache that the kernel reclaims before it refuses an allocation, as MemAvailable counts for the host.
[[nodiscard]] Result<uint64_t> reclaimable_bytes(const Group& group) {
  std::ifstream stat(group.stat);
  if (!stat) {
    if (errno!=ENOENT) ZERO_CHECK(cannot_read(group.stat));
    return 0;
  }
  std::string key,number;
  while (stat>>key>>number)
    if (key==group.reclaimable) return parse_number<uint64_t>(number,group.stat);
  return 0;
}

[[nodiscard]] Result<MemoryBudget> budget(uint64_t host,const std::vector<Group>& paths) {
  MemoryBudget out{.host=host,.cgroup={}};
  for (const auto& group:paths) {
    std::ifstream limit(group.limit);
    if (!limit) {
      if (errno==ENOENT) continue;  // No memory controller here, e.g. the v2 hierarchy root.
      ZERO_CHECK(cannot_read(group.limit));
    }
    std::string value;
    if (!(limit>>value)) return failure("cannot read "+group.limit,ErrorCode::io);
    if (value=="max") continue;
    ZERO_ASSIGN(maximum,parse_number<uint64_t>(value,group.limit));
    std::ifstream current(group.usage);
    if (!(current>>value)) return failure("cannot read "+group.usage,ErrorCode::io);
    ZERO_ASSIGN(used,parse_number<uint64_t>(value,group.usage));
    ZERO_ASSIGN(cache,reclaimable_bytes(group));
    const auto remaining=maximum-std::min(maximum,used-std::min(used,cache));
    if (!out.cgroup || remaining<*out.cgroup) out.cgroup=remaining;
  }
  return out;
}
}

Result<MemoryBudget> memory_budget(const std::string& meminfo,const std::string& membership,const std::string& mounts) {
  ZERO_ASSIGN(host,host_bytes(meminfo));
  ZERO_ASSIGN(paths,groups(membership,mounts));
  return budget(host,paths);
}

Result<uint64_t> available_memory() {
  // Growth checks run once for each mapping. Cache the hierarchy, but read
  // both the limit and current charge again whenever more memory is needed.
  static const auto paths=groups("/proc/self/cgroup","/proc/self/mountinfo");
  if (!paths) return std::unexpected(paths.error());
  ZERO_ASSIGN(host,host_bytes("/proc/meminfo"));
  ZERO_ASSIGN(m,budget(host,*paths));
  return m.available();
}
}
