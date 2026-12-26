#include "format/gguf.hpp"
#include "core/file_read.hpp"
#include "core/startup_trace.hpp"
#include "format/gguf_parse.hpp"

#include <algorithm>
#include <bit>
#include <fcntl.h>
#include <limits>
#include <sys/mman.h>
#include <unistd.h>
#include <unordered_set>
#include <utility>

namespace zero {
namespace {
template <typename T>
Result<T> array_element(const GgufMetadata& metadata, uint32_t type, size_t index) {
  if (metadata.type != GgufMetadata::Array || metadata.array_type != type)
    return failure("incorrect GGUF array element type");
  if (index >= metadata.array_size || index >= metadata.array_bytes.size() / sizeof(T))
    return failure("GGUF array index out of range");
  return load_le<T>(metadata.array_bytes.data() + index * sizeof(T));
}

Result<uint64_t> align_up(uint64_t offset, uint64_t alignment) {
  if (!alignment) return failure("invalid GGUF alignment",ErrorCode::validation);
  const auto padding = (alignment - offset % alignment) % alignment;
  if (offset > std::numeric_limits<uint64_t>::max() - padding)
    return failure("GGUF alignment overflow",ErrorCode::validation);
  return offset + padding;
}

Status check_overlap(const std::vector<GgufTensor>& tensors) {
  std::vector<const GgufTensor*> order;
  for (const auto& t : tensors)
    if (t.byte_size) order.push_back(&t);
  std::ranges::sort(order, {}, [](const GgufTensor* t) { return t->byte_offset; });
  for (size_t i = 1; i < order.size(); ++i)
    if (order[i-1]->byte_offset + order[i-1]->byte_size > order[i]->byte_offset)
      return failure("GGUF tensors overlap: "+order[i-1]->name+" and "+order[i]->name,ErrorCode::validation);
  return {};
}
}  // namespace

Result<int32_t> GgufMetadata::int32_at(size_t index) const { return array_element<int32_t>(*this,I32,index); }
Result<float> GgufMetadata::float32_at(size_t index) const { return array_element<float>(*this,F32,index); }

void GgufFile::release() noexcept {
  metadata_.clear();
  tensors_.clear();
  if (mapping_) munmap(mapping_, map_length_);
  if (fd_ >= 0) close(fd_);
  mapping_ = nullptr;
  fd_ = -1;
}

GgufFile::~GgufFile() { release(); }
GgufFile::GgufFile(GgufFile&& other) noexcept { *this = std::move(other); }

GgufFile& GgufFile::operator=(GgufFile&& other) noexcept {
  if (this == &other) return *this;
  release();
  mapping_ = std::exchange(other.mapping_, nullptr);
  fd_ = std::exchange(other.fd_, -1);
  size_ = std::exchange(other.size_, 0);
  map_length_ = std::exchange(other.map_length_, 0);
  version_ = std::exchange(other.version_, 0);
  tensor_count_ = std::exchange(other.tensor_count_, 0);
  metadata_count_ = std::exchange(other.metadata_count_, 0);
  alignment_ = std::exchange(other.alignment_, 32);
  data_offset_ = std::exchange(other.data_offset_, 0);
  metadata_ = std::move(other.metadata_);
  tensors_ = std::move(other.tensors_);
  return *this;
}

size_t GgufFile::mapped_length() const { return map_length_; }

Result<GgufFile> GgufFile::open(const std::string& path, bool populate) {
  StartupScope loading("Open and index GGUF");
  auto opened = open_regular_file(path);
  if (!opened) return failure("GGUF: "+opened.error().message,opened.error().code,opened.error().native_code);
  if (opened->size < 24) return failure("invalid GGUF file size",ErrorCode::validation);
  const uint64_t file_size = opened->size;
  const long page = sysconf(_SC_PAGESIZE);
  ZERO_ASSIGN(mapped,align_up(file_size,page>0?static_cast<uint64_t>(page):4096u));
  if (mapped > std::numeric_limits<size_t>::max())
    return failure("GGUF mapping exceeds addressable size",ErrorCode::unsupported);
  GgufFile f;
  f.fd_ = opened->fd.release();
  f.size_ = static_cast<size_t>(file_size);
  const int advice=posix_fadvise(f.fd_,0,off_t(file_size),POSIX_FADV_SEQUENTIAL);
  if (advice) return failure("GGUF sequential read advice failed: "+std::to_string(advice),ErrorCode::io);
  f.map_length_ = static_cast<size_t>(mapped);
  const int flags = MAP_PRIVATE | (populate ? MAP_POPULATE : 0);
  StartupScope mapping_phase(populate?"mmap GGUF / MAP_POPULATE":"mmap GGUF / lazy page faults");
  void* mapping = mmap(nullptr, f.map_length_, PROT_READ, flags, f.fd_, 0);
  if (mapping == MAP_FAILED) return failure("mmap GGUF failed",ErrorCode::io);
  f.mapping_ = mapping;
  if (madvise(mapping,f.map_length_,MADV_SEQUENTIAL)!=0)
    return failure("madvise sequential GGUF failed",ErrorCode::io);
  madvise(mapping, f.map_length_, MADV_HUGEPAGE);  // only advice
  mapping_phase.add({.mapped_bytes=f.map_length_});
  mapping_phase.finish();

  StartupScope directory("Parse GGUF metadata and tensor directory");
  ZERO_CHECK(f.parse());
  return f;
}

Status GgufFile::parse() {
  GgufReader r{{data(), size_}};
  ZERO_ASSIGN(magic,r.get<uint32_t>());
  if (magic != 0x46554747u) return failure("bad GGUF magic",ErrorCode::validation);
  ZERO_ASSIGN(version,r.get<uint32_t>());
  version_=version;
  if (version_ != 3) return failure("unsupported GGUF version or byte order",ErrorCode::unsupported);
  ZERO_ASSIGN(tensor_count,r.get<uint64_t>());
  ZERO_ASSIGN(metadata_count,r.get<uint64_t>());
  tensor_count_=tensor_count;
  metadata_count_=metadata_count;
  for (uint64_t i = 0; i < metadata_count_; ++i) {
    ZERO_ASSIGN(key,r.str());
    ZERO_ASSIGN(type,r.get<uint32_t>());
    ZERO_ASSIGN(value,read_gguf_value(r,type));
    if (!metadata_.emplace(key, std::move(value)).second)
      return failure("duplicate GGUF metadata key: "+std::string(key),ErrorCode::validation);
  }
  if (const auto it = metadata_.find("general.alignment"); it != metadata_.end()) {
    const auto& value = it->second;
    if (value.type != GgufMetadata::U32 || value.integer < 8 || !std::has_single_bit(value.integer))
      return failure("invalid GGUF general.alignment",ErrorCode::validation);
    alignment_ = value.integer;
  }
  std::unordered_set<std::string> names;
  for (uint64_t i = 0; i < tensor_count_; ++i) {
    ZERO_ASSIGN(tensor,read_gguf_tensor(r));
    if (!names.emplace(tensor.name).second)
      return failure("duplicate GGUF tensor name: "+tensor.name,ErrorCode::validation);
    tensors_.push_back(std::move(tensor));
  }
  return place_tensors(r.at);
}

// Each offset is a multiple of the alignment, as the specification requires, and no two tensors share bytes.
Status GgufFile::place_tensors(uint64_t directory_end) {
  ZERO_ASSIGN(data_offset,align_up(directory_end,alignment_));
  data_offset_=data_offset;
  if (!tensors_.empty() && data_offset_ > size_)
    return failure("GGUF tensor data starts outside file",ErrorCode::validation);
  for (auto& t : tensors_) {
    if (t.relative_offset > size_ - data_offset_)
      return failure("GGUF tensor offset outside file",ErrorCode::validation);
    if (t.relative_offset % alignment_)
      return failure("GGUF tensor offset not aligned: "+t.name,ErrorCode::validation);
    t.byte_offset = data_offset_ + t.relative_offset;
    if (t.byte_size > size_ - t.byte_offset)
      return failure("GGUF tensor size outside file",ErrorCode::validation);
  }
  return check_overlap(tensors_);
}
}  // namespace zero
