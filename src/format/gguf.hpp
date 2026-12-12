#pragma once
#include "core/status.hpp"
#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <unordered_map>
#include <vector>

namespace zero {
enum class GgufType : uint32_t { F32=0, F16=1, Q6_K=14, Q8_0=8, Q4_K=12, Q5_K=13, IQ4_XS=23, BF16=30, NVFP4=40, Unknown=0xffffffffu };
struct GgufMetadata {
  uint32_t type{};
  std::string_view text;
  uint64_t integer{};
  int64_t signed_integer{};
  double real{};
  bool boolean{};
  uint32_t array_type{};
  size_t array_size{};
  // Metadata views borrow the GgufFile mapping. Numeric values may be unaligned.
  std::span<const uint8_t> array_bytes;
  std::vector<std::string_view> strings;

  [[nodiscard]] Result<int32_t> int32_at(size_t index) const;
  [[nodiscard]] Result<float> float32_at(size_t index) const;
};
struct GgufTensor {
  std::string name; std::vector<uint64_t> shape; GgufType type{GgufType::Unknown};
  uint32_t raw_type{}; uint64_t relative_offset{}; uint64_t byte_offset{}; uint64_t byte_size{};
};

class GgufFile {
 public:
  GgufFile() = default;
  ~GgufFile();
  GgufFile(const GgufFile&) = delete; GgufFile& operator=(const GgufFile&) = delete;
  GgufFile(GgufFile&&) noexcept; GgufFile& operator=(GgufFile&&) noexcept;
  [[nodiscard]] static Result<GgufFile> open(const std::string& path, bool populate = false);
  uint32_t version() const { return version_; }
  uint64_t tensor_count() const { return tensor_count_; }
  uint64_t metadata_count() const { return metadata_count_; }
  uint64_t alignment() const { return alignment_; }
  uint64_t data_offset() const { return data_offset_; }
  size_t mapped_size() const { return size_; }
  size_t mapped_length() const;
  [[nodiscard]] Status read_into(uint64_t offset,std::span<uint8_t>) const;
  // Asks the kernel to start reading these bytes into the page cache (posix_fadvise WILLNEED): issuing it
  // for several scattered ranges before reading them lets the disk serve them together.
  [[nodiscard]] Status prefetch(uint64_t offset,size_t bytes) const;
  [[nodiscard]] Status discard_source_pages(std::span<const uint8_t>, uint64_t reclaim_below=6ull<<30) const;
  const uint8_t* data() const { return static_cast<const uint8_t*>(mapping_); }
  const std::unordered_map<std::string, GgufMetadata>& metadata() const { return metadata_; }
  const std::vector<GgufTensor>& tensors() const { return tensors_; }
 private:
  void release() noexcept;
  void* mapping_{}; size_t size_{},map_length_{}; int fd_{-1}; uint32_t version_{}; uint64_t tensor_count_{},metadata_count_{},alignment_{32},data_offset_{};
  std::unordered_map<std::string,GgufMetadata> metadata_; std::vector<GgufTensor> tensors_;
};

// Missing pressure telemetry preserves residency. A zero threshold disables reclaim.
[[nodiscard]] bool gguf_memory_pressure(uint64_t reclaim_below);
[[nodiscard]] Status prefetch_mapped_pages(std::span<const uint8_t> mapping,std::span<const uint8_t> source);

const char* gguf_type_name(GgufType type);
bool run_gguf_tests();
[[nodiscard]] Status inspect_gguf(const std::string& path, bool full_model = false);
[[nodiscard]] Status benchmark_gguf(const std::string& path);
}
