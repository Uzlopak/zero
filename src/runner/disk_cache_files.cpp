#include "runner/disk_cache_files.hpp"

#include <algorithm>
#include <cstdio>
#include <cstring>
#include <iostream>
#include <dirent.h>
#include <fcntl.h>
#include <sys/file.h>
#include <sys/stat.h>
#include <unistd.h>

namespace zero {
namespace {
struct File {
  int fd;
  ~File() { if (fd>=0) close(fd); }
  std::string path() const { return "/proc/self/fd/"+std::to_string(fd); }
  bool regular(struct stat& st) const {
    return fd>=0 && !fstat(fd,&st) && S_ISREG(st.st_mode) && st.st_uid==geteuid() &&
           !(st.st_mode&0077) && st.st_nlink==1;
  }
};

bool nonce(std::string_view name) {
  return name.size()==6 &&
         name.find_first_not_of("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")==std::string_view::npos;
}

bool managed(std::string_view name) {
  return name.size()==32 && name.starts_with("zero-") && name[21]=='-' && name.ends_with(".qzc") && nonce(name.substr(22,6));
}

bool interrupted(std::string_view name) {
  constexpr std::string_view stage=".zero-stage-";
  if (!name.starts_with(stage)) return false;
  name.remove_prefix(stage.size());
  if (!nonce(name.substr(0,6))) return false;
  return name.size()==6 || (name.size()==17 && name.substr(6,5)==".tmp." && nonce(name.substr(11)));
}

// The token index is the fixed header and its u32 token array. Startup never reads state buffers or follows links.
std::optional<DiskEntry> inspect(const std::string& path, uint64_t identity) {
  const File file{::open(path.c_str(),O_RDONLY|O_NOFOLLOW|O_CLOEXEC|O_NONBLOCK)};
  struct stat st{};
  if (!file.regular(st)) return {};
  struct Header { char magic[8]; uint64_t model; uint32_t count,sections; } header{};
  if (pread(file.fd,&header,sizeof header,0)!=sizeof header || std::memcmp(header.magic,"QZSTATE1",8) ||
      header.model!=identity || !header.count || header.count>(1u<<24) || !header.sections ||
      sizeof header+size_t(header.count)*4>uint64_t(st.st_size)) return {};
  DiskEntry entry{identity,uint64_t(st.st_size),std::vector<uint32_t>(header.count),path,st.st_mtim};
  const auto bytes=entry.tokens.size()*4;
  if (pread(file.fd,entry.tokens.data(),bytes,sizeof header)!=ssize_t(bytes)) return {};
  return entry;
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
  const int fd=dup(directory);
  DIR* stream=fd<0?nullptr:fdopendir(fd);
  if (!stream) {
    if (fd>=0) close(fd);
    return failure("cannot list disk cache "+path,ErrorCode::io);
  }
  for (;;) {
    errno=0;
    const auto* item=readdir(stream);
    if (!item) break;
    const std::string name=item->d_name;
    if (interrupted(name)) {
      const File abandoned{::open((root+name).c_str(),O_RDONLY|O_NOFOLLOW|O_CLOEXEC|O_NONBLOCK)};
      if (abandoned.regular(st)) unlink((root+name).c_str());
      continue;
    }
    if (!managed(name)) continue;
    uint64_t identity=0;
    const auto [end,error]=std::from_chars(name.data()+5,name.data()+21,identity,16);
    if (error!=std::errc{} || end!=name.data()+21) continue;
    if (auto entry=inspect(root+name,identity)) {
      bytes+=entry->bytes;
      entries.push_back(std::move(*entry));
    } else {
      const File invalid{::open((root+name).c_str(),O_RDONLY|O_NOFOLLOW|O_CLOEXEC|O_NONBLOCK)};
      if (invalid.regular(st)) {
        report_damaged(name);
        unlink((root+name).c_str());
      }
    }
  }
  const int error=errno;
  closedir(stream);
  if (error) return failure("cannot scan disk cache "+path,ErrorCode::io,error);
  std::ranges::sort(entries,[](const DiskEntry& a,const DiskEntry& b) {
    return a.used.tv_sec!=b.used.tv_sec?a.used.tv_sec<b.used.tv_sec:a.used.tv_nsec<b.used.tv_nsec;
  });
  ZERO_CHECK(trim(0));
  std::string temporary=root+".zero-stage-XXXXXX";
  const File stage{mkostemp(temporary.data(),O_CLOEXEC)};
  if (stage.fd<0) return failure("cannot write disk cache "+path,ErrorCode::io,errno);
  staging=std::move(temporary);
  return {};
}

void DiskFiles::report_damaged(const std::string& file) const {
  std::cerr<<"cache: removed a damaged file: "<<given<<'/'<<file<<std::endl;
}

Status DiskFiles::discard(const std::string& path,bool remove_file,bool eviction) {
  if (remove_file && unlink(path.c_str()) && errno!=ENOENT)
    return failure("cannot remove disk cache entry",ErrorCode::io,errno);
  std::lock_guard lock(mutex);
  auto it=std::ranges::find(entries,path,&DiskEntry::path);
  if (it!=entries.end()) {
    bytes-=it->bytes;
    if (eviction && metrics) ++metrics->disk_evictions;
    entries.erase(it);
  }
  return {};
}

Status DiskFiles::trim(uint64_t incoming) {
  for (;;) {
    std::string path;
    {
      std::lock_guard lock(mutex);
      if (bytes<=max_bytes-incoming || entries.empty()) return {};
      path=entries.front().path;
    }
    ZERO_CHECK(discard(path,true,true));
  }
}

Status DiskFiles::publish(uint64_t identity, std::span<const uint32_t> tokens) {
  struct stat st{};
  if (stat(staging.c_str(),&st)) return failure("cannot stat disk cache entry",ErrorCode::io,errno);
  const uint64_t size=uint64_t(st.st_size);
  if (size>max_bytes) return {};
  char model[17]{};
  std::snprintf(model,sizeof model,"%016llx",static_cast<unsigned long long>(identity));
  std::string path=root+"zero-"+model+"-"+staging.substr(staging.size()-6)+".qzc";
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
  // Do not discard a good entry if the new file cannot be published.
  if (auto room=trim(size);!room) {
    unlink(path.c_str());
    return room;
  }
  std::lock_guard lock(mutex);
  bytes+=size;
  if (metrics) metrics->disk_written_bytes+=size;
  entries.push_back({identity,size,{tokens.begin(),tokens.end()},std::move(path),st.st_mtim});
  return {};
}

Result<DiskCache::Entry> DiskFiles::load(const DiskEntry& entry, const HostAlloc& memory) {
  const File file{::open(entry.path.c_str(),O_RDONLY|O_NOFOLLOW|O_CLOEXEC|O_NONBLOCK)};
  struct stat st{};
  const bool regular=file.regular(st);
  CheckpointStore restored({1,size_t(entry.bytes)},memory);
  if (regular && uint64_t(st.st_size)==entry.bytes) {
    ZERO_CHECK(read_checkpoints(file.path(),entry.identity,restored));
    if (restored.entries().size()==1 && restored.entries().front()->tokens==entry.tokens) {
      if (futimens(file.fd,nullptr)) return failure("cannot touch cached state",ErrorCode::io,errno);
      if (metrics) metrics->disk_read_bytes+=entry.bytes;
      std::lock_guard lock(mutex);
      auto it=std::ranges::find(entries,entry.path,&DiskEntry::path);
      if (it!=entries.end()) std::rotate(it,it+1,entries.end());
      return restored.entries().front();
    }
  }
  // A file that was removed is an ordinary miss; a present but unreadable one is deleted and named.
  if (regular) report_damaged(entry.path.substr(entry.path.rfind('/')+1));
  ZERO_CHECK(discard(entry.path,regular,false));
  return DiskCache::Entry{};
}
}
