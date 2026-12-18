#include "runner/disk_cache_files.hpp"

#include <algorithm>
#include <cstdio>
#include <cstring>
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
      if (invalid.regular(st)) unlink((root+name).c_str());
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

Status DiskFiles::trim(uint64_t incoming) {
  while (bytes>max_bytes-incoming && !entries.empty()) {
    if (unlink(entries.front().path.c_str()) && errno!=ENOENT)
      return failure("cannot evict disk cache entry",ErrorCode::io,errno);
    bytes-=entries.front().bytes;
    if (metrics) ++metrics->disk_evictions;
    entries.erase(entries.begin());
  }
  return {};
}

Status DiskFiles::publish(uint64_t identity, const Checkpoint& entry) {
  struct stat st{};
  if (stat(staging.c_str(),&st)) return failure("cannot stat disk cache entry",ErrorCode::io,errno);
  const uint64_t size=uint64_t(st.st_size);
  if (size>max_bytes) return {};
  ZERO_CHECK(trim(size));
  char model[17]{};
  std::snprintf(model,sizeof model,"%016llx",static_cast<unsigned long long>(identity));
  std::string path=root+"zero-"+model+"-"+staging.substr(staging.size()-6)+".qzc";
  // A token prefix is not a unique filename. Never replace an unrelated file on publication.
  std::string unique=root+".zero-stage-XXXXXX";
  const File next{mkostemp(unique.data(),O_CLOEXEC)};
  if (next.fd<0) return failure("cannot reserve disk cache stage",ErrorCode::io,errno);
  if (renameat2(AT_FDCWD,staging.c_str(),AT_FDCWD,path.c_str(),RENAME_NOREPLACE)) {
    unlink(unique.c_str());
    return failure("cannot publish disk cache entry",ErrorCode::io,errno);
  }
  staging=std::move(unique);
  bytes+=size;
  if (metrics) metrics->disk_written_bytes+=size;
  entries.push_back({identity,size,entry.tokens,std::move(path),st.st_mtim});
  return {};
}

Result<DiskCache::Entry> DiskFiles::load(size_t index, const HostAlloc& memory) {
  auto& entry=entries[index];
  const File file{::open(entry.path.c_str(),O_RDONLY|O_NOFOLLOW|O_CLOEXEC|O_NONBLOCK)};
  struct stat st{};
  const bool regular=file.regular(st);
  CheckpointStore restored({1,size_t(entry.bytes)},memory);
  if (regular && uint64_t(st.st_size)==entry.bytes) {
    ZERO_CHECK(read_checkpoints(file.path(),entry.identity,restored));
    if (restored.entries().size()==1 && restored.entries().front()->tokens==entry.tokens) {
      if (futimens(file.fd,nullptr)) return failure("cannot touch cached state",ErrorCode::io,errno);
      if (metrics) metrics->disk_read_bytes+=entry.bytes;
      std::rotate(entries.begin()+std::ptrdiff_t(index),entries.begin()+std::ptrdiff_t(index+1),entries.end());
      return restored.entries().front();
    }
  }
  if (regular && unlink(entry.path.c_str()) && errno!=ENOENT)
    return failure("cannot remove corrupt disk cache entry",ErrorCode::io,errno);
  bytes-=entry.bytes;
  entries.erase(entries.begin()+std::ptrdiff_t(index));
  return DiskCache::Entry{};
}
}
