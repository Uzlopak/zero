#include "gguf.hpp"

#include <algorithm>
#include <array>
#include <bit>
#include <charconv>
#include <chrono>
#include <fcntl.h>
#include <iostream>
#include <limits>
#include <stdexcept>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>
#include <utility>

namespace zero {
namespace {

enum MetadataType : uint32_t {
  U8, I8, U16, I16, U32, I32, F32, Bool, String, Array, U64, I64, F64,
};

template <typename T>
T load_le(const uint8_t* data) {
  std::array<uint8_t, sizeof(T)> bytes;
  std::copy_n(data, bytes.size(), bytes.begin());
  if constexpr (std::endian::native == std::endian::big)
    std::reverse(bytes.begin(), bytes.end());
  return std::bit_cast<T>(bytes);
}

struct Reader {
  std::span<const uint8_t> bytes;
  size_t at = 0;

  size_t remaining() const { return bytes.size() - at; }

  std::span<const uint8_t> take(size_t n) {
    if (n > remaining()) throw std::runtime_error("truncated GGUF");
    const auto value = bytes.subspan(at, n);
    at += n;
    return value;
  }

  template <typename T>
  T get() { return load_le<T>(take(sizeof(T)).data()); }

  std::string_view str() {
    const auto n = get<uint64_t>();
    if (n > remaining()) throw std::runtime_error("invalid GGUF string length");
    const auto value = take(static_cast<size_t>(n));
    return {reinterpret_cast<const char*>(value.data()), value.size()};
  }
};

void read_array(Reader& reader, GgufMetadata* metadata, unsigned depth = 0) {
  constexpr std::array<size_t, 13> widths{1, 1, 2, 2, 4, 4, 4, 1, 8, 12, 8, 8, 8};
  if (depth >= 64) throw std::runtime_error("GGUF metadata array nesting too deep");
  const auto type = reader.get<uint32_t>();
  const auto n = reader.get<uint64_t>();
  if (type >= widths.size()) throw std::runtime_error("unknown GGUF array element type");
  const size_t width = widths[type];
  if (n > reader.remaining() / width) throw std::runtime_error("invalid GGUF array length");
  const auto count = static_cast<size_t>(n);
  const auto start = reader.at;
  if (metadata) {
    metadata->array_type = type;
    metadata->array_size = count;
  }
  if (type == String) {
    if (metadata) metadata->strings.reserve(count);
    for (size_t i = 0; i < count; ++i) {
      const auto value = reader.str();
      if (metadata) metadata->strings.push_back(value);
    }
  } else if (type == Array) {
    // The API stores nested arrays as their serialized payload in the mmap.
    for (size_t i = 0; i < count; ++i) read_array(reader, nullptr, depth + 1);
  } else {
    const auto values = reader.take(count * width);
    if (type == Bool && std::ranges::any_of(values, [](uint8_t value) { return value > 1; }))
      throw std::runtime_error("invalid GGUF boolean array element");
  }
  if (metadata && type != String)
    metadata->array_bytes = reader.bytes.subspan(start, reader.at - start);
}

GgufMetadata read_value(Reader& r, uint32_t type) {
  GgufMetadata m{};
  m.type = type;
  switch (type) {
    case U8: m.integer = r.get<uint8_t>(); break;
    case I8: m.signed_integer = r.get<int8_t>(); break;
    case U16: m.integer = r.get<uint16_t>(); break;
    case I16: m.signed_integer = r.get<int16_t>(); break;
    case U32: m.integer = r.get<uint32_t>(); break;
    case I32: m.signed_integer = r.get<int32_t>(); break;
    case U64: m.integer = r.get<uint64_t>(); break;
    case I64: m.signed_integer = r.get<int64_t>(); break;
    case F32: m.real = r.get<float>(); break;
    case F64: m.real = r.get<double>(); break;
    case Bool: {
      const auto value = r.get<uint8_t>();
      if (value > 1) throw std::runtime_error("invalid GGUF boolean");
      m.boolean = value != 0;
      break;
    }
    case String: m.text = r.str(); break;
    case Array: read_array(r, &m); break;
    default: throw std::runtime_error("unknown GGUF metadata type");
  }
  return m;
}

template <typename T>
T array_element(const GgufMetadata& metadata, uint32_t type, size_t index) {
  if (metadata.type != Array || metadata.array_type != type)
    throw std::invalid_argument("incorrect GGUF array element type");
  if (index >= metadata.array_size || index >= metadata.array_bytes.size() / sizeof(T))
    throw std::out_of_range("GGUF array index out of range");
  return load_le<T>(metadata.array_bytes.data() + index * sizeof(T));
}

uint64_t align_up(uint64_t offset, uint64_t alignment) {
  const auto padding = (alignment - offset % alignment) % alignment;
  if (offset > std::numeric_limits<uint64_t>::max() - padding)
    throw std::runtime_error("GGUF alignment overflow");
  return offset + padding;
}

struct TensorFormat { GgufType type; const char* name; uint32_t block, bytes; };
constexpr TensorFormat kTensorFormats[] = {
    {GgufType::F32, "F32", 1, 4}, {GgufType::F16, "F16", 1, 2},
    {GgufType::Q8_0, "Q8_0", 32, 34}, {GgufType::Q4_K, "Q4_K", 256, 144},
    {GgufType::Q6_K, "Q6_K", 256, 210}, {GgufType::BF16, "BF16", 1, 2},
    {GgufType::NVFP4, "NVFP4", 64, 36},
};

const TensorFormat* tensor_format(uint32_t raw_type) {
  for (const auto& format : kTensorFormats)
    if (static_cast<uint32_t>(format.type) == raw_type) return &format;
  return nullptr;
}

uint64_t checked_product(uint64_t a, uint64_t b) {
  if (b && a > std::numeric_limits<uint64_t>::max() / b)
    throw std::runtime_error("GGUF tensor size overflow");
  return a * b;
}

GgufTensor read_tensor(Reader& r) {
  GgufTensor tensor{};
  tensor.name = r.str();
  const auto dims = r.get<uint32_t>();
  if (dims > 64) throw std::runtime_error("invalid GGUF tensor rank");
  tensor.shape.resize(dims);
  uint64_t elements = 1;
  for (auto& dim : tensor.shape) {
    dim = r.get<uint64_t>();
    elements = checked_product(elements, dim);
  }
  tensor.raw_type = r.get<uint32_t>();
  tensor.relative_offset = r.get<uint64_t>();
  if (const auto* format = tensor_format(tensor.raw_type)) {
    tensor.type = format->type;
    const auto blocks = elements / format->block + (elements % format->block != 0);
    tensor.byte_size = checked_product(blocks, format->bytes);
  }
  return tensor;
}

void write_escaped(std::ostream& out, std::string_view value) {
  constexpr char hex[] = "0123456789abcdef";
  out.put('"');
  for (unsigned char c : value) {
    switch (c) {
      case '"': out << "\\\""; break;
      case '\\': out << "\\\\"; break;
      case '\n': out << "\\n"; break;
      case '\r': out << "\\r"; break;
      case '\t': out << "\\t"; break;
      default:
        if (c < 0x20 || c == 0x7f)
          out << "\\u00" << hex[c >> 4] << hex[c & 0xf];
        else
          out.put(static_cast<char>(c));
    }
  }
  out.put('"');
}

template <typename T>
void write_number(std::ostream& out, T value) {
  char buffer[32];
  const auto result = std::to_chars(buffer, buffer + sizeof(buffer), value);
  if (result.ec != std::errc{}) throw std::runtime_error("cannot format GGUF number");
  out.write(buffer, result.ptr - buffer);
}

void write_value(std::ostream& out, const GgufMetadata& m, bool full) {
  switch (m.type) {
    case String:
      if (full) write_escaped(out, m.text);
      else out << m.text;
      break;
    case Array: {
      out.put('[');
      Reader payload{m.array_bytes};
      for (size_t i = 0; i < m.array_size; ++i) {
        if (i != 0) out.put(',');
        if (m.array_type == String) write_escaped(out, m.strings[i]);
        else write_value(out, read_value(payload, m.array_type), true);
      }
      out.put(']');
      break;
    }
    case F32:
      if (full) write_number(out, static_cast<float>(m.real));
      else out << m.real;
      break;
    case F64:
      if (full) write_number(out, m.real);
      else out << m.real;
      break;
    case Bool: out << (m.boolean ? "true" : "false"); break;
    case I8: case I16: case I32: case I64: write_number(out, m.signed_integer); break;
    default: write_number(out, m.integer); break;
  }
}

bool inspected_tensor(std::string_view name, bool full) {
  if (!full)
    return name.find("blk.0.") != name.npos || name.find("blk.6.") != name.npos ||
           name.find("layer.0") != name.npos || name.find("layer.6") != name.npos;
  constexpr std::string_view prefixes[] = {
      "token_embd.", "position_embd.", "output_norm.", "output.",
      "blk.0.", "blk.1.", "blk.6.", "blk.17.",
  };
  return std::ranges::any_of(prefixes, [&](auto prefix) { return name.starts_with(prefix); });
}

}  // namespace

int32_t GgufMetadata::int32_at(size_t index) const { return array_element<int32_t>(*this, I32, index); }
float GgufMetadata::float32_at(size_t index) const { return array_element<float>(*this, F32, index); }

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

GgufFile GgufFile::open(const std::string& path, bool populate) {
  GgufFile f;
  f.fd_ = ::open(path.c_str(), O_RDONLY | O_CLOEXEC);
  if (f.fd_ < 0) throw std::runtime_error("cannot open GGUF: " + path);
  struct stat st{};
  if (fstat(f.fd_, &st) != 0 || st.st_size < 24)
    throw std::runtime_error("invalid GGUF file size");
  const auto file_size = static_cast<uint64_t>(st.st_size);
  const long page = sysconf(_SC_PAGESIZE);
  const auto mapped = align_up(file_size, page > 0 ? static_cast<uint64_t>(page) : 4096u);
  if (mapped > std::numeric_limits<size_t>::max())
    throw std::runtime_error("GGUF mapping exceeds addressable size");
  f.size_ = static_cast<size_t>(file_size);
  f.map_length_ = static_cast<size_t>(mapped);
  const int flags = MAP_PRIVATE | (populate ? MAP_POPULATE : 0);
  void* mapping = mmap(nullptr, f.map_length_, PROT_READ, flags, f.fd_, 0);
  if (mapping == MAP_FAILED) throw std::runtime_error("mmap GGUF failed");
  f.mapping_ = mapping;
  madvise(mapping, f.map_length_, MADV_HUGEPAGE);

  Reader r{{f.data(), f.size_}};
  if (r.get<uint32_t>() != 0x46554747u) throw std::runtime_error("bad GGUF magic");
  f.version_ = r.get<uint32_t>();
  if (f.version_ != 3) throw std::runtime_error("unsupported GGUF version or byte order");
  f.tensor_count_ = r.get<uint64_t>();
  f.metadata_count_ = r.get<uint64_t>();
  for (uint64_t i = 0; i < f.metadata_count_; ++i) {
    const auto key = r.str();
    auto value = read_value(r, r.get<uint32_t>());
    if (!f.metadata_.emplace(key, std::move(value)).second)
      throw std::runtime_error("duplicate GGUF metadata key: " + std::string(key));
  }
  if (const auto it = f.metadata_.find("general.alignment"); it != f.metadata_.end()) {
    const auto& value = it->second;
    if (value.type != U32 || value.integer == 0 || value.integer % 8 != 0)
      throw std::runtime_error("invalid GGUF general.alignment");
    f.alignment_ = value.integer;
  }
  for (uint64_t i = 0; i < f.tensor_count_; ++i)
    f.tensors_.push_back(read_tensor(r));
  f.data_offset_ = align_up(r.at, f.alignment_);
  if (!f.tensors_.empty() && f.data_offset_ > f.size_)
    throw std::runtime_error("GGUF tensor data starts outside file");
  for (auto& t : f.tensors_) {
    if (t.relative_offset > f.size_ - f.data_offset_)
      throw std::runtime_error("GGUF tensor offset outside file");
    t.byte_offset = f.data_offset_ + t.relative_offset;
    if (t.byte_size > f.size_ - t.byte_offset)
      throw std::runtime_error("GGUF tensor size outside file");
  }
  return f;
}

const char* gguf_type_name(GgufType type) {
  const auto* format = tensor_format(static_cast<uint32_t>(type));
  return format ? format->name : "OTHER";
}

int inspect_gguf(const std::string& path, bool full_model) {
  const auto f = GgufFile::open(path, false);
  std::cout << "GGUF version=" << f.version() << " tensors=" << f.tensor_count()
            << " metadata=" << f.metadata_count() << " alignment=" << f.alignment()
            << " data_offset=" << f.data_offset() << '\n';
  using Entry = std::pair<const std::string, GgufMetadata>;
  std::vector<const Entry*> entries;
  for (const auto& entry : f.metadata()) {
    const auto& key = entry.first;
    if (key.starts_with("inkling2_loop.") ||
        (full_model && (key.starts_with("tokenizer.ggml.") || key == "tokenizer.chat_template" ||
                        key == "general.architecture")))
      entries.push_back(&entry);
  }
  std::ranges::sort(entries, {}, [](const Entry* entry) { return std::string_view(entry->first); });
  for (const auto* entry : entries) {
    const auto& [key, value] = *entry;
    std::cout << "metadata " << key << " type=" << value.type << " value=";
    write_value(std::cout, value, full_model);
    std::cout.put('\n');
  }
  for (const auto& t : f.tensors()) {
    if (!inspected_tensor(t.name, full_model)) continue;
    std::cout << t.name << " shape=";
    for (size_t i = 0; i < t.shape.size(); ++i) std::cout << (i ? "x" : "") << t.shape[i];
    std::cout << " offset=" << t.byte_offset << " bytes=" << t.byte_size
              << " type=" << gguf_type_name(t.type) << " raw_type=" << t.raw_type
              << " aligned=" << (t.byte_offset % f.alignment() == 0);
    if (full_model) std::cout << " relative_offset=" << t.relative_offset;
    std::cout.put('\n');
  }
  return 0;
}

int benchmark_gguf(const std::string& path) {
  using clock = std::chrono::steady_clock;
  const auto t0 = clock::now();
  const auto f = GgufFile::open(path, false);
  const auto t1 = clock::now();
  volatile uint8_t sink = 0;
  uint64_t bytes = 0;
  const auto t2 = clock::now();
  for (const auto& t : f.tensors())
    if (t.name.find("blk.0.") != std::string::npos || t.name.find("blk.6.") != std::string::npos)
      for (uint64_t off = 0; off < t.byte_size; off += 4096) {
        sink = sink ^ f.data()[t.byte_offset + off];
        bytes += 4096;
      }
  const auto t3 = clock::now();
  const double parse = std::chrono::duration<double, std::milli>(t1 - t0).count();
  const double touch = std::chrono::duration<double, std::milli>(t3 - t2).count();
  std::cout << "gguf_bench file_bytes=" << f.mapped_size() << " selected_bytes_touched=" << bytes
            << " parse_ms=" << parse << " touch_ms=" << touch
            << " touch_GBps=" << (touch > 0 ? bytes / touch / 1.0e6 : 0)
            << " mapping_length=" << f.mapped_length() << " sink=" << unsigned(sink) << '\n';
  return 0;
}

}  // namespace zero
