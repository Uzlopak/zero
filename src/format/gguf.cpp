#include "format/gguf.hpp"
#include "core/startup_trace.hpp"

#include <algorithm>
#include <array>
#include <bit>
#include <charconv>
#include <chrono>
#include <fcntl.h>
#include <iostream>
#include <limits>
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

  Result<std::span<const uint8_t>> take(size_t n) {
    if (n > remaining()) return failure("truncated GGUF",ErrorCode::validation);
    const auto value = bytes.subspan(at, n);
    at += n;
    return value;
  }

  template <typename T>
  Result<T> get() {
    ZERO_ASSIGN(value,take(sizeof(T)));
    return load_le<T>(value.data());
  }

  Result<std::string_view> str() {
    ZERO_ASSIGN(n,get<uint64_t>());
    if (n > remaining()) return failure("invalid GGUF string length",ErrorCode::validation);
    ZERO_ASSIGN(value,take(static_cast<size_t>(n)));
    return std::string_view{reinterpret_cast<const char*>(value.data()),value.size()};
  }
};

Status read_array(Reader& reader, GgufMetadata* metadata, unsigned depth = 0) {
  constexpr std::array<size_t, 13> widths{1, 1, 2, 2, 4, 4, 4, 1, 8, 12, 8, 8, 8};
  if (depth >= 64) return failure("GGUF metadata array nesting too deep",ErrorCode::validation);
  ZERO_ASSIGN(type,reader.get<uint32_t>());
  ZERO_ASSIGN(n,reader.get<uint64_t>());
  if (type >= widths.size()) return failure("unknown GGUF array element type",ErrorCode::validation);
  const size_t width = widths[type];
  if (n > reader.remaining() / width) return failure("invalid GGUF array length",ErrorCode::validation);
  const auto count = static_cast<size_t>(n);
  const auto start = reader.at;
  if (metadata) {
    metadata->array_type = type;
    metadata->array_size = count;
  }
  if (type == String) {
    if (metadata) metadata->strings.reserve(count);
    for (size_t i = 0; i < count; ++i) {
      ZERO_ASSIGN(value,reader.str());
      if (metadata) metadata->strings.push_back(value);
    }
  } else if (type == Array) {
    // The API stores nested arrays as their serialized payload in the mmap.
    for (size_t i = 0; i < count; ++i) ZERO_CHECK(read_array(reader,nullptr,depth+1));
  } else {
    ZERO_ASSIGN(values,reader.take(count*width));
    if (type == Bool && std::ranges::any_of(values, [](uint8_t value) { return value > 1; }))
      return failure("invalid GGUF boolean array element",ErrorCode::validation);
  }
  if (metadata && type != String)
    metadata->array_bytes = reader.bytes.subspan(start, reader.at - start);
  return {};
}

Result<GgufMetadata> read_value(Reader& r, uint32_t type) {
  GgufMetadata m{};
  m.type = type;
  switch (type) {
    case U8: { ZERO_ASSIGN(value,r.get<uint8_t>()); m.integer=value; break; }
    case I8: { ZERO_ASSIGN(value,r.get<int8_t>()); m.signed_integer=value; break; }
    case U16: { ZERO_ASSIGN(value,r.get<uint16_t>()); m.integer=value; break; }
    case I16: { ZERO_ASSIGN(value,r.get<int16_t>()); m.signed_integer=value; break; }
    case U32: { ZERO_ASSIGN(value,r.get<uint32_t>()); m.integer=value; break; }
    case I32: { ZERO_ASSIGN(value,r.get<int32_t>()); m.signed_integer=value; break; }
    case U64: { ZERO_ASSIGN(value,r.get<uint64_t>()); m.integer=value; break; }
    case I64: { ZERO_ASSIGN(value,r.get<int64_t>()); m.signed_integer=value; break; }
    case F32: { ZERO_ASSIGN(value,r.get<float>()); m.real=value; break; }
    case F64: { ZERO_ASSIGN(value,r.get<double>()); m.real=value; break; }
    case Bool: {
      ZERO_ASSIGN(value,r.get<uint8_t>());
      if (value > 1) return failure("invalid GGUF boolean",ErrorCode::validation);
      m.boolean = value != 0;
      break;
    }
    case String: { ZERO_ASSIGN(value,r.str()); m.text=value; break; }
    case Array: ZERO_CHECK(read_array(r,&m)); break;
    default: return failure("unknown GGUF metadata type",ErrorCode::validation);
  }
  return m;
}

template <typename T>
Result<T> array_element(const GgufMetadata& metadata, uint32_t type, size_t index) {
  if (metadata.type != Array || metadata.array_type != type)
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

struct TensorFormat { GgufType type; const char* name; uint32_t block, bytes; };
constexpr TensorFormat kTensorFormats[] = {
    {GgufType::F32, "F32", 1, 4}, {GgufType::F16, "F16", 1, 2},
    {GgufType::Q8_0, "Q8_0", 32, 34}, {GgufType::Q4_K, "Q4_K", 256, 144},
    {GgufType::Q6_K, "Q6_K", 256, 210}, {GgufType::BF16, "BF16", 1, 2},
    {GgufType::NVFP4, "NVFP4", 64, 36}, {GgufType::Q5_K, "Q5_K", 256, 176},
    {GgufType::IQ4_XS, "IQ4_XS", 256, 136},
};

const TensorFormat* tensor_format(uint32_t raw_type) {
  for (const auto& format : kTensorFormats)
    if (static_cast<uint32_t>(format.type) == raw_type) return &format;
  return nullptr;
}

Result<uint64_t> checked_product(uint64_t a, uint64_t b) {
  if (b && a > std::numeric_limits<uint64_t>::max() / b)
    return failure("GGUF tensor size overflow",ErrorCode::validation);
  return a * b;
}

Result<GgufTensor> read_tensor(Reader& r) {
  GgufTensor tensor{};
  ZERO_ASSIGN(name,r.str());
  tensor.name=name;
  ZERO_ASSIGN(dims,r.get<uint32_t>());
  if (dims > 64) return failure("invalid GGUF tensor rank",ErrorCode::validation);
  tensor.shape.resize(dims);
  uint64_t elements = 1;
  for (auto& dim : tensor.shape) {
    ZERO_ASSIGN(value,r.get<uint64_t>());
    dim=value;
    ZERO_ASSIGN(product,checked_product(elements,dim));
    elements=product;
  }
  ZERO_ASSIGN(type,r.get<uint32_t>());
  tensor.raw_type=type;
  ZERO_ASSIGN(offset,r.get<uint64_t>());
  tensor.relative_offset=offset;
  if (const auto* format = tensor_format(tensor.raw_type)) {
    tensor.type = format->type;
    if (format->block > 1 && (tensor.shape.empty() || tensor.shape.front() % format->block))
      return failure("GGUF quantized rows must contain whole blocks", ErrorCode::validation);
    const auto blocks = elements / format->block;
    ZERO_ASSIGN(bytes,checked_product(blocks,format->bytes));
    tensor.byte_size=bytes;
  }
  return tensor;
}

void write_escaped(std::ostream& out, std::string_view value) {
  constexpr char hex[] = "0123456789abcdef";
  out.put('"');
  for (char raw : value) {
    const auto c = static_cast<unsigned char>(raw);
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
Status write_number(std::ostream& out, T value) {
  char buffer[32];
  const auto result = std::to_chars(buffer, buffer + sizeof(buffer), value);
  if (result.ec != std::errc{}) return failure("cannot format GGUF number",ErrorCode::internal);
  out.write(buffer, result.ptr - buffer);
  if (!out) return failure("cannot write GGUF inspection output",ErrorCode::io);
  return {};
}

Status write_value(std::ostream& out, const GgufMetadata& m, bool full) {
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
        if (m.array_type == String) {
          if (i >= m.strings.size()) return failure("invalid GGUF string array",ErrorCode::validation);
          write_escaped(out,m.strings[i]);
        } else {
          ZERO_ASSIGN(value,read_value(payload,m.array_type));
          ZERO_CHECK(write_value(out,value,true));
        }
      }
      out.put(']');
      break;
    }
    case F32:
      if (full) ZERO_CHECK(write_number(out,static_cast<float>(m.real)));
      else out << m.real;
      break;
    case F64:
      if (full) ZERO_CHECK(write_number(out,m.real));
      else out << m.real;
      break;
    case Bool: out << (m.boolean ? "true" : "false"); break;
    case I8: case I16: case I32: case I64: ZERO_CHECK(write_number(out,m.signed_integer)); break;
    default: ZERO_CHECK(write_number(out,m.integer)); break;
  }
  if (!out) return failure("cannot write GGUF inspection output",ErrorCode::io);
  return {};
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
  GgufFile f;
  f.fd_ = ::open(path.c_str(), O_RDONLY | O_CLOEXEC);
  if (f.fd_ < 0) return failure("cannot open GGUF: "+path,ErrorCode::io);
  struct stat st{};
  if (fstat(f.fd_, &st) != 0 || st.st_size < 24)
    return failure("invalid GGUF file size",ErrorCode::io);
  const auto file_size = static_cast<uint64_t>(st.st_size);
  const long page = sysconf(_SC_PAGESIZE);
  ZERO_ASSIGN(mapped,align_up(file_size,page>0?static_cast<uint64_t>(page):4096u));
  if (mapped > std::numeric_limits<size_t>::max())
    return failure("GGUF mapping exceeds addressable size",ErrorCode::unsupported);
  f.size_ = static_cast<size_t>(file_size);
  const int advice=posix_fadvise(f.fd_,0,st.st_size,POSIX_FADV_SEQUENTIAL);
  if (advice) return failure("GGUF sequential read advice failed: "+std::to_string(advice),ErrorCode::io);
  loading.add({.files=1});
  f.map_length_ = static_cast<size_t>(mapped);
  const int flags = MAP_PRIVATE | (populate ? MAP_POPULATE : 0);
  StartupScope mapping_phase(populate?"mmap GGUF / MAP_POPULATE":"mmap GGUF / lazy page faults");
  void* mapping = mmap(nullptr, f.map_length_, PROT_READ, flags, f.fd_, 0);
  if (mapping == MAP_FAILED) return failure("mmap GGUF failed",ErrorCode::io);
  f.mapping_ = mapping;
  if (madvise(mapping,f.map_length_,MADV_SEQUENTIAL)!=0)
    return failure("madvise sequential GGUF failed",ErrorCode::io);
  madvise(mapping, f.map_length_, MADV_HUGEPAGE);
  mapping_phase.add({.mapped_bytes=f.map_length_});
  mapping_phase.finish();

  StartupScope directory("Parse GGUF metadata and tensor directory");
  Reader r{{f.data(), f.size_}};
  ZERO_ASSIGN(magic,r.get<uint32_t>());
  if (magic != 0x46554747u) return failure("bad GGUF magic",ErrorCode::validation);
  ZERO_ASSIGN(version,r.get<uint32_t>());
  f.version_=version;
  if (f.version_ != 3) return failure("unsupported GGUF version or byte order",ErrorCode::unsupported);
  ZERO_ASSIGN(tensor_count,r.get<uint64_t>());
  ZERO_ASSIGN(metadata_count,r.get<uint64_t>());
  f.tensor_count_=tensor_count;
  f.metadata_count_=metadata_count;
  for (uint64_t i = 0; i < f.metadata_count_; ++i) {
    ZERO_ASSIGN(key,r.str());
    ZERO_ASSIGN(type,r.get<uint32_t>());
    ZERO_ASSIGN(value,read_value(r,type));
    if (!f.metadata_.emplace(key, std::move(value)).second)
      return failure("duplicate GGUF metadata key: "+std::string(key),ErrorCode::validation);
  }
  if (const auto it = f.metadata_.find("general.alignment"); it != f.metadata_.end()) {
    const auto& value = it->second;
    if (value.type != U32 || value.integer == 0 || value.integer % 8 != 0)
      return failure("invalid GGUF general.alignment",ErrorCode::validation);
    f.alignment_ = value.integer;
  }
  for (uint64_t i = 0; i < f.tensor_count_; ++i) {
    ZERO_ASSIGN(tensor,read_tensor(r));
    f.tensors_.push_back(std::move(tensor));
  }
  ZERO_ASSIGN(data_offset,align_up(r.at,f.alignment_));
  f.data_offset_=data_offset;
  if (!f.tensors_.empty() && f.data_offset_ > f.size_)
    return failure("GGUF tensor data starts outside file",ErrorCode::validation);
  for (auto& t : f.tensors_) {
    if (t.relative_offset > f.size_ - f.data_offset_)
      return failure("GGUF tensor offset outside file",ErrorCode::validation);
    t.byte_offset = f.data_offset_ + t.relative_offset;
    if (t.byte_size > f.size_ - t.byte_offset)
      return failure("GGUF tensor size outside file",ErrorCode::validation);
  }
  return f;
}

const char* gguf_type_name(GgufType type) {
  const auto* format = tensor_format(static_cast<uint32_t>(type));
  return format ? format->name : "OTHER";
}

Status inspect_gguf(const std::string& path, bool full_model) {
  ZERO_ASSIGN(f,GgufFile::open(path,false));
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
    ZERO_CHECK(write_value(std::cout,value,full_model));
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
  if (!std::cout) return failure("cannot write GGUF inspection output",ErrorCode::io);
  return {};
}

Status benchmark_gguf(const std::string& path) {
  using clock = std::chrono::steady_clock;
  const auto t0 = clock::now();
  ZERO_ASSIGN(f,GgufFile::open(path,false));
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
            << " touch_GBps=" << (touch > 0 ? double(bytes) / touch / 1.0e6 : 0)
            << " mapping_length=" << f.mapped_length() << " sink=" << unsigned(sink) << '\n';
  if (!std::cout) return failure("cannot write GGUF benchmark output",ErrorCode::io);
  return {};
}

}  // namespace zero
