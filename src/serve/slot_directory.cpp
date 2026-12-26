#include "serve/slot_control.hpp"
#include "serve/generate.hpp"
#include "model/state_file.hpp"
#include "runner/disk_cache_names.hpp"

#include <algorithm>
#include <cerrno>
#include <dirent.h>
#include <fcntl.h>
#include <sys/file.h>
#include <sys/stat.h>
#include <unistd.h>

namespace zero::serve {
namespace {
// Removes what a killed server left of a save: ".slot-XXXXXX" and its writer's ".slot-XXXXXX.tmp.XXXXXX", with a
// saved prompt in them. The caller holds the directory's lock, so no save is running.
void remove_staging(int directory) {
  const int fd=dup(directory);
  DIR* stream=fd<0?nullptr:fdopendir(fd);
  if (!stream) {
    if (fd>=0) close(fd);
    return;
  }
  while (const auto* item=readdir(stream)) {
    const std::string_view name=item->d_name;
    if (!name.starts_with(".slot-") || !nonce(name.substr(6,6))) continue;
    if (name.size()!=12 && !(name.size()==23 && name.substr(12,5)==".tmp." && nonce(name.substr(17)))) continue;
    struct stat st{};
    if (!fstatat(directory,item->d_name,&st,AT_SYMLINK_NOFOLLOW) && S_ISREG(st.st_mode) && st.st_uid==geteuid())
      unlinkat(directory,item->d_name,0);
  }
  closedir(stream);
}
}

SlotFile::~SlotFile() { close(fd_); }
SlotDirectory::~SlotDirectory() { close(fd_); }
std::string SlotFile::path() const { return "/proc/self/fd/"+std::to_string(fd_); }

size_t SlotFile::match(std::span<const uint32_t> prompt) const {
  size_t best=0;
  for (const auto& tokens:prefixes_)
    if (tokens.size()>best && tokens.size()<prompt.size() && std::ranges::equal(tokens,prompt.first(tokens.size())))
      best=tokens.size();
  return best;
}

Result<std::shared_ptr<SlotDirectory>> SlotDirectory::create(const std::string& path) {
  if (path.empty() || path.find('\0')!=path.npos) return failure("--slot-save-path needs a directory");
  auto folder=path;
  while (folder.size()>1 && folder.back()=='/') folder.pop_back();
  if (mkdir(folder.c_str(),0700) && errno!=EEXIST)
    return failure("cannot create slot save directory",ErrorCode::io,errno);
  const int fd=open(folder.c_str(),O_DIRECTORY|O_RDONLY|O_NOFOLLOW|O_CLOEXEC);
  if (fd<0) return failure("cannot open slot save directory",ErrorCode::io,errno);
  auto directory=std::shared_ptr<SlotDirectory>(new SlotDirectory(fd));
  struct stat st{};
  if (fstat(fd,&st) || st.st_uid!=geteuid() || (st.st_mode&0777)!=0700)
    return failure("--slot-save-path must be a private directory owned by this user (0700)");
  if (flock(fd,LOCK_EX|LOCK_NB)) return failure("slot save directory already in use",ErrorCode::io,errno);
  remove_staging(fd);
  return directory;
}

bool SlotDirectory::valid(std::string_view name) {
  const auto alnum=[](char c){ return (c>='a'&&c<='z') || (c>='A'&&c<='Z') || (c>='0'&&c<='9'); };
  return !name.empty() && name.size()<=255 && alnum(name.front()) &&
         std::ranges::all_of(name,[&](char c) { return alnum(c) || c=='.' || c=='_' || c=='-'; });
}

Result<SlotDirectory::Saved> SlotDirectory::save(const std::string& name,Session& session) const {
  if (!valid(name)) return failure("invalid slot filename");
  struct stat st{};
  if (!fstatat(fd_,name.c_str(),&st,AT_SYMLINK_NOFOLLOW)) return failure("slot file exists",ErrorCode::io,EEXIST);
  if (errno!=ENOENT) return failure("cannot inspect slot file",ErrorCode::io,errno);
  std::string path="/proc/self/fd/"+std::to_string(fd_)+"/.slot-XXXXXX";
  const int temp=mkostemp(path.data(),O_CLOEXEC);
  if (temp<0) return failure("cannot stage slot file",ErrorCode::io,errno);
  close(temp);
  struct Cleanup {
    const std::string& path;
    ~Cleanup() { unlink(path.c_str()); }
  } cleanup{path};
  ZERO_ASSIGN(count,session.save_slot(path));
  if (lstat(path.c_str(),&st) || !S_ISREG(st.st_mode) || st.st_uid!=geteuid() || (st.st_mode&0077) || st.st_nlink!=1)
    return failure("invalid saved state",ErrorCode::io);
  if (!st.st_size) return failure("this model cannot save slots",ErrorCode::unsupported);
  if (renameat2(AT_FDCWD,path.c_str(),fd_,name.c_str(),RENAME_NOREPLACE))
    return failure("cannot publish slot file",ErrorCode::io,errno);
  return Saved{count,uint64_t(st.st_size)};
}

Result<std::shared_ptr<const SlotFile>> SlotDirectory::read(const std::string& name,uint32_t context) const {
  if (!valid(name)) return failure("invalid slot filename");
  const int fd=openat(fd_,name.c_str(),O_RDONLY|O_CLOEXEC|O_NOFOLLOW|O_NONBLOCK);
  if (fd<0) return failure("cannot open slot file",ErrorCode::io,errno);
  auto file=std::shared_ptr<SlotFile>(new SlotFile(fd));
  struct stat st{};
  if (fstat(fd,&st) || !S_ISREG(st.st_mode) || st.st_uid!=geteuid() || (st.st_mode&0077) || st.st_nlink!=1)
    return failure("expected a private, regular slot file");
  // Read only the token index. The model checks its own identity, buffer layout and checksum in load_state().
  uint64_t identity=0;
  if (pread(fd,&identity,8,8)!=8) return failure("invalid slot file");
  ZERO_ASSIGN(reader,Qwen4StateReader::open(file->path(),identity));
  if (!reader) return failure("invalid slot file");
  file->indexed_=24+reader->tokens().size()*4;
  bool checksum=false;
  for (const auto& section:reader->sections()) {
    file->indexed_+=10+section.name.size();
    if (section.name=="checksum" && section.size==8) checksum=true;
    if (!section.name.starts_with("c") || section.name.size()<2 ||
        section.name.find_first_not_of("0123456789",1)!=std::string::npos) continue;
    uint32_t count=0;
    if (section.size<12 || section.size%4) return failure("invalid slot token index");
    ZERO_CHECK(reader->read(section,8,{reinterpret_cast<uint8_t*>(&count),4}));
    if (!count || count>context || count>(section.size-12)/4)
      return failure("slot token count does not fit the context");
    auto& prefix=file->prefixes_.emplace_back(count);
    ZERO_CHECK(reader->read(section,12,{reinterpret_cast<uint8_t*>(prefix.data()),size_t(count)*4}));
    file->indexed_+=4+size_t(count)*4;
  }
  if (!checksum || file->prefixes_.empty()) return failure("slot file has no checkpoint index");
  return std::shared_ptr<const SlotFile>(file);
}
}
