#include "runner/expert_file.hpp"
#include "model/config.hpp"

#include <cerrno>
#include <fcntl.h>
#include <filesystem>
#include <iomanip>
#include <sstream>
#include <sys/stat.h>
#include <unistd.h>

namespace zero {
namespace {
[[nodiscard]] Status read_exact(int fd,uint64_t offset,std::span<uint8_t> dst) {
  while (!dst.empty()) {
    const auto n=pread(fd,dst.data(),dst.size(),off_t(offset));
    if (n<0 && errno==EINTR) continue;
    if (n<0) return failure("cannot read packed experts",ErrorCode::io,errno);
    if (!n) return failure("short read of packed experts",ErrorCode::io);
    dst=dst.subspan(size_t(n));
    offset+=uint64_t(n);
  }
  return {};
}
std::string shell_quote(const std::string& path) {
  std::string result="'";
  for (char c:path) {
    if (c=='\'') result+="'\\''";
    else result+=c;
  }
  return result+"'";
}
}

Result<ExpertHeader> ExpertHeader::create(const GgufFile& file,const Qwen4Config& c) {
  const uint64_t blocks=uint64_t(c.hidden)*c.expert_width/256;
  if (!c.layers || c.layers>file.tensors().size()/3 || !c.experts || c.experts>256 ||
      !blocks || c.hidden%256 || c.expert_width%256 || blocks>UINT32_MAX/416/c.experts)
    return failure("unsupported packed expert geometry",ErrorCode::unsupported);
  ExpertHeader h;
  h.layers=c.layers; h.experts=c.experts; h.hidden=c.hidden; h.width=c.expert_width;
  h.record=blocks*(2*136+144);
  if (h.layers>(INT64_MAX-sizeof(h))/(h.experts*h.record)) return failure("packed expert file too large");
  struct stat st{};
  if (fstat(file.descriptor(),&st)) return failure("cannot identify source GGUF",ErrorCode::io,errno);
  h.device=st.st_dev; h.inode=st.st_ino; h.size=uint64_t(st.st_size);
  h.seconds=uint64_t(st.st_mtim.tv_sec); h.nanos=uint64_t(st.st_mtim.tv_nsec);
  return h;
}

ExpertFile::~ExpertFile() {
  if (random_>=0) close(random_);
  if (direct_>=0) close(direct_);
  if (fd_>=0) close(fd_);
}
Result<std::shared_ptr<ExpertFile>> ExpertFile::open(const GgufFile& file,const Qwen4Config& c,const std::string& path) {
  ZERO_ASSIGN(expected,ExpertHeader::create(file,c));
  auto p=std::shared_ptr<ExpertFile>(new ExpertFile);
  p->path_=path;
  p->fd_=::open(path.c_str(),O_RDONLY|O_CLOEXEC|O_NONBLOCK);
  if (p->fd_<0) return failure("cannot open "+path,ErrorCode::io,errno);
  struct stat st{};
  if (fstat(p->fd_,&st)) return failure("cannot stat "+path,ErrorCode::io,errno);
  if (!S_ISREG(st.st_mode) || uint64_t(st.st_size)!=expected.bytes())
    return failure("invalid packed expert file size",ErrorCode::validation);
  ZERO_CHECK(read_exact(p->fd_,0,{reinterpret_cast<uint8_t*>(&p->header_),sizeof(ExpertHeader)}));
  if (p->header_!=expected) return failure("packed experts do not match this GGUF or layout",ErrorCode::validation);
  // Reopen the checked inode even if the directory entry has since changed.
  const auto self="/proc/self/fd/"+std::to_string(p->fd_);
  p->direct_=::open(self.c_str(),O_RDONLY|O_CLOEXEC|O_DIRECT);
  // Large prompt reads benefit from normal readahead. For short parallel
  // reads, a second descriptor prevents adjacent workers fetching the same pages.
  p->random_=::open(self.c_str(),O_RDONLY|O_CLOEXEC);
  if (p->random_>=0) (void)posix_fadvise(p->random_,0,0,POSIX_FADV_RANDOM);
  return p;
}
Status ExpertFile::check_source(const GgufFile& file,const Qwen4Config& c) const {
  ZERO_ASSIGN(expected,ExpertHeader::create(file,c));
  if (header_!=expected) return failure("packed expert source changed",ErrorCode::validation);
  return {};
}
Result<bool> ExpertFile::try_direct(uint64_t offset,std::span<uint8_t> dst) const {
  if (!direct_io() || reinterpret_cast<uintptr_t>(dst.data())%4096) return false;
  auto result=read_exact(direct_,offset,dst);
  if (result) return true;
  const auto error=result.error().native_code;
  if (error!=EINVAL && error!=EFAULT && error!=EOPNOTSUPP) return std::unexpected(result.error());
  // Some filesystems or host allocations reject direct I/O after open.
  // Retry the full range through the buffered descriptor in that case.
  buffered_.store(true,std::memory_order_relaxed);
  return false;
}
Status ExpertFile::read(uint32_t layer,uint32_t id,std::span<uint8_t> dst) const {
  if (layer>=header_.layers || id>=header_.experts || dst.size()!=header_.record)
    return failure("invalid packed expert read");
  const uint64_t offset=sizeof(header_)+(layer*header_.experts+id)*header_.record;
  ZERO_ASSIGN(done,try_direct(offset,dst));
  if (done) return {};
  iovec v{dst.data(),dst.size()};
  return scatter(layer,id,{&v,1});
}

void ExpertFile::release_read_ahead() const {
  (void)posix_fadvise(fd_,sizeof(header_),0,POSIX_FADV_DONTNEED);
}

std::string default_expert_directory(const std::string& model) {
  return std::filesystem::path(model).replace_extension(".experts").string();
}
std::string expert_file_path(const std::string& model,const std::string& directory) {
  const std::filesystem::path dir=directory.empty()?default_expert_directory(model):directory;
  return (dir/"experts.bin").string();
}
std::shared_ptr<ExpertFile> discover_experts(const GgufFile& file,const Qwen4Config& c,const std::string& model,
                                             uint32_t slots,std::ostream& notice) {
  if (!slots || model.empty()) return {};
  const auto path=expert_file_path(model);
  auto packed=ExpertFile::open(file,c,path);
  if (packed) {
    notice<<"Using packed experts from "<<path<<'\n';
    return *packed;
  }
  if (packed.error().native_code!=ENOENT) {
    notice<<"Ignoring "<<path<<" ("<<packed.error().message<<"). Reading experts from GGUF.\n";
    return {};
  }
  if (auto h=ExpertHeader::create(file,c)) {
    std::ostringstream size;
    size<<std::fixed<<std::setprecision(2)<<double(h->bytes())/(1ull<<30);
    notice<<"Reading experts from GGUF. To pack each expert into one contiguous record ("<<size.str()
          <<" GiB extra disk space), run once:\n  zero split-experts -m "<<shell_quote(model)
          <<"\nOr add --expert-cache-unpacked-path DIR to populate a new or empty directory at startup.\n";
  }
  return {};
}
}
