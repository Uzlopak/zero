// Startup: the index from the states' headers, and the removal of everything no state can use.
#include "runner/disk_cache_files.hpp"
#include "runner/disk_cache_names.hpp"

#include <algorithm>
#include <dirent.h>
#include <sys/file.h>
#include <sys/statvfs.h>
#include <ctime>
#include <unistd.h>

namespace zero {
namespace {
std::optional<DiskEntry> inspect(const std::string& path, uint64_t identity) {
  const File file{::open(path.c_str(),O_RDONLY|O_NOFOLLOW|O_CLOEXEC|O_NONBLOCK)};
  struct stat st{};
  if (!file.regular(st)) return {};
  auto index=read_state_index(file.path(),identity);
  if (!index || !*index || (*index)->tokens.empty()) return {};
  return DiskEntry{identity,uint64_t(st.st_size),std::move((*index)->tokens),path,st.st_mtim,
                   std::move((*index)->segments)};
}
// Removes a file of ours; a link or another user's file is left alone.
bool remove_own(const std::string& path) {
  const File file{::open(path.c_str(),O_RDONLY|O_NOFOLLOW|O_CLOEXEC|O_NONBLOCK)};
  struct stat st{};
  if (!file.regular(st)) return false;
  unlink(path.c_str());
  return true;
}
}

DiskFiles::~DiskFiles() {
  if (!staging.empty()) unlink(staging.c_str());
  if (directory>=0) close(directory);
}

Status DiskFiles::open(const std::string& path, uint64_t limit) {
  if (path.empty() || !limit) return failure("disk cache needs a directory and positive byte limit");
  auto folder=path;
  while (folder.size()>1 && folder.back()=='/') folder.pop_back();
  if (mkdir(folder.c_str(),0700) && errno!=EEXIST) return failure("cannot create "+path,ErrorCode::io,errno);
  directory=::open(folder.c_str(),O_DIRECTORY|O_RDONLY|O_NOFOLLOW|O_CLOEXEC);
  struct stat st{};
  if (directory<0 || fstat(directory,&st) || st.st_uid!=geteuid() || (st.st_mode&0077))
    return failure("disk cache needs a private directory owned by this user (mode 0700): "+path,ErrorCode::io);
  if (flock(directory,LOCK_EX|LOCK_NB)) return failure("cannot lock disk cache "+path,ErrorCode::io,errno);
  given=path;
  root="/proc/self/fd/"+std::to_string(directory)+"/";
  max_bytes=limit;
  if (!policy.now) policy.now=[] { return int64_t(std::time(nullptr)); };
  // A filesystem that will not say is taken to have room: the write itself still reports a failure.
  if (!policy.free_bytes) policy.free_bytes=[fd=directory] {
    struct statvfs info{};
    return fstatvfs(fd,&info)?UINT64_MAX:uint64_t(info.f_bavail)*uint64_t(info.f_frsize);
  };
  const int fd=dup(directory);
  DIR* stream=fd<0?nullptr:fdopendir(fd);
  if (!stream) {
    if (fd>=0) close(fd);
    return failure("cannot list disk cache "+path,ErrorCode::io);
  }
  std::vector<std::string> names;
  errno=0;
  while (const auto* item=readdir(stream)) names.emplace_back(item->d_name);
  const int error=errno;
  closedir(stream);
  if (error) return failure("cannot scan disk cache "+path,ErrorCode::io,error);

  std::map<uint64_t,uint64_t> found;  // segment files by id
  std::vector<std::pair<std::string,uint64_t>> states;
  for (const auto& name:names) {
    if (interrupted(name)) { remove_own(root+name); continue; }
    if (const auto id=segment_id(name)) {
      const File file{::open((root+name).c_str(),O_RDONLY|O_NOFOLLOW|O_CLOEXEC|O_NONBLOCK)};
      if (file.regular(st)) found[*id]=uint64_t(st.st_size);
    } else if (const auto identity=state_layout(name)) states.emplace_back(name,*identity);
  }
  for (const auto& [name,identity]:states) {
    auto entry=inspect(root+name,identity);
    const bool complete=entry && std::ranges::all_of(entry->segments,[&](const SegmentRef& ref) {
      return found.contains(ref.id);
    });
    if (!complete) {
      if (remove_own(root+name)) report_damaged(name);
      continue;
    }
    bytes+=entry->bytes;
    for (const auto& ref:entry->segments) {
      auto& segment=segments[ref.id];
      if (!segment.users++) bytes+=segment.bytes=found[ref.id];
    }
    entries.push_back(std::move(*entry));
  }
  for (const auto& [id,size]:found)
    if (!segments.contains(id)) unlink(segment_path(id).c_str());
  std::ranges::sort(entries,[](const DiskEntry& a,const DiskEntry& b) {
    return a.used.tv_sec!=b.used.tv_sec?a.used.tv_sec<b.used.tv_sec:a.used.tv_nsec<b.used.tv_nsec;
  });
  expire();
  trim({});
  std::string temporary=root+".zero-stage-XXXXXX";
  const File stage{mkostemp(temporary.data(),O_CLOEXEC)};
  if (stage.fd<0) return failure("cannot write disk cache "+path,ErrorCode::io,errno);
  staging=std::move(temporary);
  return {};
}
}
