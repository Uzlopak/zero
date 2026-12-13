#include "format/safetensors.hpp"

#include <algorithm>
#include <array>
#include <bit>
#include <cstring>
#include <fcntl.h>
#include <simdjson.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>
#include <utility>

namespace zero {
namespace {
static_assert(std::endian::native == std::endian::little, "tensor views assume a little-endian host");
constexpr uint64_t kMaxHeader = 64ull << 20;

std::unexpected<Error> invalid(std::string_view detail) {
  return failure("invalid SafeTensors file: " + std::string(detail), ErrorCode::validation);
}

Result<uint64_t> dtype_bytes(std::string_view dtype) {
  if (dtype == "F64" || dtype == "I64" || dtype == "U64") return 8;
  if (dtype == "F32" || dtype == "I32" || dtype == "U32") return 4;
  if (dtype == "BF16" || dtype == "F16" || dtype == "I16" || dtype == "U16") return 2;
  if (dtype == "I8" || dtype == "U8" || dtype == "BOOL" || dtype == "F8_E4M3") return 1;
  return invalid("unknown dtype " + std::string(dtype));
}

Result<SafeTensor> tensor_view(std::string name, simdjson::dom::element entry,
                              std::span<const uint8_t> data) {
  std::string_view dtype;
  simdjson::dom::array shape, offsets;
  if (entry["dtype"].get_string().get(dtype) || entry["shape"].get_array().get(shape) ||
      entry["data_offsets"].get_array().get(offsets))
    return invalid(name + " lacks dtype, shape or data_offsets");
  SafeTensor tensor{std::move(name), std::string(dtype), {}, {}};
  ZERO_ASSIGN(width, dtype_bytes(tensor.dtype));
  uint64_t bytes = width;
  for (const auto item : shape) {
    uint64_t size = 0;
    if (item.get_uint64().get(size)) return invalid(tensor.name + " has a non-integer shape");
    if (size && bytes > UINT64_MAX / size) return invalid(tensor.name + " shape overflows");
    bytes *= size;
    tensor.shape.push_back(size);
  }
  std::array<uint64_t, 2> range{};
  size_t count = 0;
  for (const auto item : offsets) {
    if (count == range.size() || item.get_uint64().get(range[count]))
      return invalid(tensor.name + " needs two data offsets");
    ++count;
  }
  const auto [begin, end] = range;
  if (count != range.size() || begin > end || end > data.size() || end - begin != bytes)
    return invalid(tensor.name + " data range does not match its shape");
  tensor.bytes = data.subspan(begin, bytes);
  return tensor;
}
}

uint64_t SafeTensor::elements() const {
  uint64_t count = 1;
  for (const auto size : shape) count *= size;
  return count;
}

SafeTensorsFile::~SafeTensorsFile() { release(); }
SafeTensorsFile::SafeTensorsFile(SafeTensorsFile&& other) noexcept
    : mapping_(std::exchange(other.mapping_, nullptr)), size_(std::exchange(other.size_, 0)),
      tensors_(std::move(other.tensors_)) {}
SafeTensorsFile& SafeTensorsFile::operator=(SafeTensorsFile&& other) noexcept {
  if (this != &other) {
    release();
    mapping_ = std::exchange(other.mapping_, nullptr);
    size_ = std::exchange(other.size_, 0);
    tensors_ = std::move(other.tensors_);
  }
  return *this;
}
void SafeTensorsFile::release() noexcept {
  if (mapping_) munmap(mapping_, size_);
  mapping_ = nullptr;
  size_ = 0;
}

Result<SafeTensorsFile> SafeTensorsFile::open(const std::string& path) {
  const int descriptor = ::open(path.c_str(), O_RDONLY | O_CLOEXEC);
  if (descriptor < 0) return failure("cannot open " + path, ErrorCode::io);
  struct stat info{};
  if (fstat(descriptor, &info) != 0 || !S_ISREG(info.st_mode)) {
    ::close(descriptor);
    return failure("cannot stat " + path, ErrorCode::io);
  }
  if (info.st_size < 8) {
    ::close(descriptor);
    return invalid("shorter than its header length");
  }
  void* mapping = mmap(nullptr, size_t(info.st_size), PROT_READ, MAP_PRIVATE, descriptor, 0);
  ::close(descriptor);
  if (mapping == MAP_FAILED) return failure("cannot map " + path, ErrorCode::io);
  // The owner releases the mapping on every later failure.
  SafeTensorsFile file;
  file.mapping_ = mapping;
  file.size_ = size_t(info.st_size);
  ZERO_CHECK(file.parse());
  return file;
}

Status SafeTensorsFile::parse() {
  const auto* base = static_cast<const uint8_t*>(mapping_);
  uint64_t length;
  std::memcpy(&length, base, sizeof(length));
  if (length > kMaxHeader || length > size_ - 8) return invalid("header exceeds the file");
  // simdjson reads past the text, so it parses a padded copy of the header.
  const simdjson::padded_string text(reinterpret_cast<const char*>(base + 8), size_t(length));
  simdjson::dom::parser parser;
  simdjson::dom::object header;
  if (const auto error = parser.parse(text).get(header))
    return invalid("header: " + std::string(simdjson::error_message(error)));
  const std::span<const uint8_t> data{base + 8 + length, size_ - 8 - size_t(length)};
  for (const auto field : header) {
    if (field.key == "__metadata__") {
      // The format allows an object of strings here; nothing in it is used.
      simdjson::dom::object metadata;
      if (field.value.get_object().get(metadata)) return invalid("__metadata__ is not an object");
      for (const auto item : metadata)
        if (!item.value.is_string()) return invalid("__metadata__ holds a value that is not a string");
      continue;
    }
    if (field.key.empty()) return invalid("empty tensor name");
    ZERO_ASSIGN(tensor, tensor_view(std::string(field.key), field.value, data));
    tensors_.push_back(std::move(tensor));
  }
  std::vector<std::span<const uint8_t>> ranges;
  for (const auto& tensor : tensors_) ranges.push_back(tensor.bytes);
  std::ranges::sort(ranges, {}, [](auto range) { return std::pair{range.data(), range.size()}; });
  auto* cursor = data.data();
  for (const auto range : ranges) {
    if (range.data() != cursor) return invalid("tensor data ranges overlap or leave a gap");
    cursor += range.size();
  }
  if (cursor != data.data() + data.size()) return invalid("unclaimed tensor data");
  std::ranges::sort(tensors_, {}, &SafeTensor::name);
  // JSON parsers keep repeated keys; a header may name each tensor once.
  if (std::ranges::adjacent_find(tensors_, {}, &SafeTensor::name) != tensors_.end())
    return invalid("duplicate tensor name");
  return {};
}

Result<const SafeTensor*> SafeTensorsFile::find(std::string_view name) const {
  const auto found = std::ranges::lower_bound(tensors_, name, {}, [](const SafeTensor& tensor) {
    return std::string_view(tensor.name);
  });
  if (found == tensors_.end() || found->name != name)
    return failure("missing SafeTensors tensor " + std::string(name), ErrorCode::validation);
  return &*found;
}
}
