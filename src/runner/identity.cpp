#include "runner/identity.hpp"
#include <cerrno>
#include <sys/stat.h>

namespace zero {
namespace {
void mix(uint64_t& hash,uint64_t value) {
  for (unsigned i=0;i<8;++i) {
    hash=(hash^(value&255))*1099511628211ull;
    value>>=8;
  }
}

[[nodiscard]] Status identify(uint64_t& hash,const struct stat& st,const std::string& name) {
  if (!S_ISREG(st.st_mode)) return failure(name+" is not a regular file",ErrorCode::io);
  for (uint64_t value:{uint64_t(st.st_dev),uint64_t(st.st_ino),uint64_t(st.st_size),
                       uint64_t(st.st_mtim.tv_sec),uint64_t(st.st_mtim.tv_nsec),
                       uint64_t(st.st_ctim.tv_sec),uint64_t(st.st_ctim.tv_nsec)})
    mix(hash,value);
  return {};
}

[[nodiscard]] Status mapped(uint64_t& hash,int fd,const std::string& name) {
  struct stat st{};
  if (fstat(fd,&st)) return failure("cannot identify "+name,ErrorCode::io,errno);
  return identify(hash,st,name);
}

// Only DFlash2 keeps no file descriptor after the upload. Check the same
// paths before and after the upload and again when accessing persisted state.
[[nodiscard]] Status draft_file(uint64_t& hash,const std::string& path,bool optional) {
  struct stat st{};
  if (stat(path.c_str(),&st)) {
    if (!optional || errno!=ENOENT) return failure("cannot identify "+path,ErrorCode::io,errno);
    mix(hash,0);
    return {};
  }
  mix(hash,1);
  return identify(hash,st,path);
}
}

Result<uint64_t> checkpoint_source_identity(int model,int engram,const std::string& dflash2) {
  uint64_t hash=14695981039346656037ull;
  ZERO_CHECK(mapped(hash,model,"model GGUF"));
  ZERO_CHECK(mapped(hash,engram,"engram GGUF"));
  mix(hash,!dflash2.empty());
  if (!dflash2.empty()) {
    ZERO_CHECK(draft_file(hash,dflash2+"/model.safetensors",false));
    ZERO_CHECK(draft_file(hash,dflash2+"/config.json",true));
  }
  return hash;
}
}
