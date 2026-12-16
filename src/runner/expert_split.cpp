#include "runner/expert_file.hpp"
#include "runner/expert_reader.hpp"
#include "model/config.hpp"

#include <algorithm>
#include <cerrno>
#include <cstring>
#include <fcntl.h>
#include <filesystem>
#include <ostream>
#include <numeric>
#include <sys/stat.h>
#include <unistd.h>

namespace zero {
namespace {
struct Temporary {
  std::string name;
  int fd=-1;
  ~Temporary() {
    if (fd>=0) {
      close(fd);
      unlink(name.c_str());
    }
  }
};
[[nodiscard]] Status write_all(int fd,std::span<const uint8_t> bytes) {
  while (!bytes.empty()) {
    const auto n=write(fd,bytes.data(),bytes.size());
    if (n<0 && errno==EINTR) continue;
    if (n<=0) return failure("cannot write packed experts",ErrorCode::io,errno);
    bytes=bytes.subspan(size_t(n));
  }
  return {};
}

// Use exactly the live GGUF reader's conversions, in bounded batches.
[[nodiscard]] Status walk(const GgufFile& file,const Qwen4Config& c,const ExpertHeader& h,
                          uint32_t threads,int output,const ExpertFile* verify) {
  ZERO_ASSIGN(reader,ExpertReader::create(file,c,c.layers,threads));
  const size_t count=std::min<size_t>(c.experts,std::max<size_t>(1,(32u<<20)/h.record));
  std::vector<uint32_t> ids(c.experts);
  std::iota(ids.begin(),ids.end(),0u);
  std::vector<uint8_t> batch(count*h.record),compare(verify?h.record:0);
  for (uint32_t layer=0;layer<c.layers;++layer) {
    for (size_t start=0;start<c.experts;start+=count) {
      auto group=std::span(ids).subspan(start,std::min(count,c.experts-start));
      auto records=std::span(batch).first(group.size()*h.record);
      ZERO_CHECK(reader->read(layer,group,records));
      if (!verify) {
        ZERO_CHECK(write_all(output,records));
        continue;
      }
      for (size_t j=0;j<group.size();++j) {
        ZERO_CHECK(verify->read(layer,group[j],compare));
        if (std::memcmp(compare.data(),records.data()+j*h.record,h.record))
          return failure("packed expert mismatch at layer "+std::to_string(layer)+", expert "+
                         std::to_string(group[j]),ErrorCode::validation);
      }
    }
  }
  ZERO_ASSIGN(after,ExpertHeader::create(file,c));
  if (h!=after) return failure("source GGUF changed while reading experts",ErrorCode::validation);
  return {};
}
}

Status split_experts(const GgufFile& file,const Qwen4Config& c,const std::string& path,uint32_t threads) {
  ZERO_CHECK(check_expert_read_threads(threads));
  ZERO_ASSIGN(header,ExpertHeader::create(file,c));
  struct stat existing{};
  if (lstat(path.c_str(),&existing)==0) return failure("refusing to overwrite "+path);
  if (errno!=ENOENT) return failure("cannot access "+path,ErrorCode::io,errno);
  Temporary tmp{path+".tmp.XXXXXX"};
  tmp.fd=mkstemp(tmp.name.data());
  if (tmp.fd<0) return failure("cannot create temporary file for "+path,ErrorCode::io,errno);
  const int error=posix_fallocate(tmp.fd,0,off_t(header.bytes()));
  if (error && error!=EOPNOTSUPP && error!=ENOSYS && error!=EINVAL)
    return failure("cannot allocate "+path+": "+strerror(error),ErrorCode::io,error);
  ZERO_CHECK(write_all(tmp.fd,{reinterpret_cast<const uint8_t*>(&header),sizeof(header)}));
  ZERO_CHECK(walk(file,c,header,threads,tmp.fd,nullptr));
  if (fdatasync(tmp.fd)) return failure("cannot flush "+path,ErrorCode::io,errno);
  // The freshly written duplicate is otherwise hot in the Linux page cache.
  (void)posix_fadvise(tmp.fd,0,0,POSIX_FADV_DONTNEED);
  // Only expose a complete file. link also refuses a racing destination.
  if (link(tmp.name.c_str(),path.c_str())) return failure("cannot publish "+path,ErrorCode::io,errno);
  return {};
}

Result<std::shared_ptr<ExpertFile>> open_expert_directory(const GgufFile& file,const Qwen4Config& c,
    const std::string& model,const std::string& directory,uint32_t threads,std::ostream& notice) {
  if (directory.empty() || model.empty()) return failure("missing expert directory or model path");
  ZERO_CHECK(check_expert_read_threads(threads));
  const auto path=expert_file_path(model,directory);
  auto packed=ExpertFile::open(file,c,path);
  if (packed) {
    notice<<"Using packed experts from "<<path<<'\n';
    return packed;
  }
  if (packed.error().native_code!=ENOENT)
    return failure("cannot use "+path+": "+packed.error().message,packed.error().code,packed.error().native_code);
  std::error_code error;
  std::filesystem::create_directories(directory,error);
  if (error) return failure("cannot create "+directory+": "+error.message(),ErrorCode::io,error.value());
  const bool empty=std::filesystem::is_empty(directory,error);
  if (error) return failure("cannot inspect "+directory+": "+error.message(),ErrorCode::io,error.value());
  if (!empty) return failure("no matching packed experts in "+directory+". Choose an empty --expert-cache-unpacked-path");
  ZERO_ASSIGN(h,ExpertHeader::create(file,c));
  notice<<"Packing "<<h.layers*h.experts<<" experts into "<<path<<" ("<<h.bytes()<<" bytes)\n";
  ZERO_CHECK(split_experts(file,c,path,threads));
  return ExpertFile::open(file,c,path);
}

Status verify_experts(const GgufFile& file,const Qwen4Config& c,const std::string& path,uint32_t threads) {
  ZERO_ASSIGN(header,ExpertHeader::create(file,c));
  ZERO_ASSIGN(packed,ExpertFile::open(file,c,path));
  return walk(file,c,header,threads,-1,packed.get());
}
}
