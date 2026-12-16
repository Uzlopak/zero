#pragma once
#include "core/status.hpp"
#include <array>
#include <atomic>
#include <iosfwd>
#include <memory>
#include <span>
#include <sys/uio.h>

namespace zero {
class GgufFile;
struct Qwen4Config;

// A page of metadata followed by page-aligned [layer][expert][gate,up,down] records.
// Bump the version if either the interleaving or projection formats change.
struct ExpertHeader {
  uint64_t magic=0x54525058454f525a, version=1;
  uint64_t layers{},experts{},hidden{},width{},record{};
  uint64_t device{},inode{},size{},seconds{},nanos{};
  std::array<uint64_t,500> reserved{};
  bool operator==(const ExpertHeader&) const = default;
  uint64_t bytes() const { return sizeof(*this)+record*layers*experts; }
  [[nodiscard]] static Result<ExpertHeader> create(const GgufFile&,const Qwen4Config&);
};
static_assert(sizeof(ExpertHeader)==4096);

class ExpertFile {
 public:
  [[nodiscard]] static Result<std::shared_ptr<ExpertFile>> open(const GgufFile&,const Qwen4Config&,const std::string&);
  ~ExpertFile();
  ExpertFile(const ExpertFile&)=delete;
  ExpertFile& operator=(const ExpertFile&)=delete;
  [[nodiscard]] Status check_source(const GgufFile&,const Qwen4Config&) const;
  [[nodiscard]] Status read(uint32_t layer,uint32_t id,std::span<uint8_t>) const;
  bool direct_io() const { return direct_>=0 && !buffered_.load(std::memory_order_relaxed); }
  uint64_t scratch_bytes() const { return direct_io()?header_.record:0; }
  // Divide one record into disjoint page-aligned pieces. Several workers
  // can share the destination vector. Each needs its own aligned scratch.
  [[nodiscard]] Status scatter(uint32_t layer,uint32_t id,std::span<const iovec>,
                               size_t piece=0,size_t parts=1,std::span<uint8_t> scratch={}) const;
  // Advise the OS to release unused readahead, including on kernels that
  // cannot honor RWF_DONTCACHE for this filesystem.
  void release_read_ahead() const;
  const std::string& path() const { return path_; }
 private:
  ExpertFile()=default;
  [[nodiscard]] Result<bool> try_direct(uint64_t offset,std::span<uint8_t>) const;
  std::string path_;
  ExpertHeader header_;
  int fd_=-1,direct_=-1,random_=-1;
  mutable std::atomic<bool> buffered_{false};
};

std::string default_expert_directory(const std::string& model);
std::string expert_file_path(const std::string& model,const std::string& directory={});
[[nodiscard]] Result<std::shared_ptr<ExpertFile>> open_expert_directory(const GgufFile&,const Qwen4Config&,
    const std::string& model,const std::string& directory,uint32_t threads,std::ostream& notice);
std::shared_ptr<ExpertFile> discover_experts(const GgufFile&,const Qwen4Config&,const std::string& model,
                                             uint32_t slots,std::ostream& notice);
[[nodiscard]] Status split_experts(const GgufFile&,const Qwen4Config&,const std::string&,uint32_t threads);
[[nodiscard]] Status verify_experts(const GgufFile&,const Qwen4Config&,const std::string&,uint32_t threads);
}
