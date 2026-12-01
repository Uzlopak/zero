#include "gguf.hpp"
#include <chrono>
#include <iostream>
#include <algorithm>
#include <sys/mman.h>
#include <unistd.h>

namespace {
zero::Result<double> prime(const char* path) {
  const auto start=std::chrono::steady_clock::now();
  ZERO_ASSIGN(file,zero::GgufFile::open(path,true));
  return std::chrono::duration<double>(std::chrono::steady_clock::now()-start).count();
}
zero::Result<uint64_t> resident_bytes(const zero::GgufFile& file) {
  const long page=sysconf(_SC_PAGESIZE);
  if (page<=0) return zero::failure("cannot determine page size",zero::ErrorCode::io);
  std::vector<unsigned char> resident(file.mapped_length()/size_t(page));
  if (mincore(const_cast<uint8_t*>(file.data()),file.mapped_length(),resident.data())!=0)
    return zero::failure("mincore GGUF failed",zero::ErrorCode::io);
  uint64_t pages=0;
  for (auto value:resident) pages+=value&1u;
  return std::min(uint64_t(file.mapped_size()),pages*uint64_t(page));
}
zero::Status inspect(const char* path,bool drop) {
  ZERO_ASSIGN(file,zero::GgufFile::open(path));
  ZERO_ASSIGN(before,resident_bytes(file));
  if (drop) ZERO_CHECK(file.discard_source_pages({file.data(),file.mapped_size()},UINT64_MAX));
  ZERO_ASSIGN(after,resident_bytes(file));
  std::cout<<"{\"file_bytes\":"<<file.mapped_size()<<",\"resident_bytes_before\":"<<before
      <<",\"resident_bytes_after\":"<<after<<"}\n";
  return {};
}
}
int main(int argc,char** argv) {
  if (argc==3) {
    const std::string_view mode=argv[2];
    if (mode!="--drop-cache" && mode!="--resident") { std::cerr<<"unknown cache option\n"; return 2; }
    const auto status=inspect(argv[1],mode=="--drop-cache");
    if (!status) { std::cerr<<status.error().message<<'\n'; return 1; }
    return 0;
  }
  if (argc!=2) { std::cerr<<"usage: gguf_prime MODEL.gguf [--drop-cache|--resident]\n"; return 2; }
  const auto result=prime(argv[1]);
  if (!result) { std::cerr<<result.error().message<<'\n'; return 1; }
  std::cout<<*result<<'\n';
}
