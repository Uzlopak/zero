#include "format/gguf_parse.hpp"
#include "format/q8_codec.hpp"

#include <algorithm>
#include <array>
#include <limits>

namespace zero {
namespace {
// Vocabularies hold a few hundred thousand strings; the views of far more would not fit memory.
constexpr uint64_t kMaxStrings = 1u << 24;

struct TensorFormat { GgufType type; const char* name; GgufBlock block; };
constexpr TensorFormat kTensorFormats[] = {
    {GgufType::F32, "F32", {1, 4}}, {GgufType::F16, "F16", {1, 2}},
    {GgufType::Q8_0, "Q8_0", {kQ8BlockValues, kQ8BlockBytes}}, {GgufType::Q4_K, "Q4_K", {256, 144}},
    {GgufType::Q6_K, "Q6_K", {256, 210}}, {GgufType::BF16, "BF16", {1, 2}},
    {GgufType::NVFP4, "NVFP4", {64, 36}}, {GgufType::Q5_K, "Q5_K", {256, 176}},
    {GgufType::IQ4_XS, "IQ4_XS", {256, 136}},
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

Status read_array(GgufReader& reader, GgufMetadata* metadata, unsigned depth = 0) {
  constexpr std::array<size_t, 13> widths{1, 1, 2, 2, 4, 4, 4, 1, 8, 12, 8, 8, 8};
  if (depth >= 64) return failure("GGUF metadata array nesting too deep",ErrorCode::validation);
  ZERO_ASSIGN(type,reader.get<uint32_t>());
  ZERO_ASSIGN(n,reader.get<uint64_t>());
  if (type >= widths.size()) return failure("unknown GGUF array element type",ErrorCode::validation);
  if (type == GgufMetadata::String && n > kMaxStrings)
    return failure("GGUF string array too long",ErrorCode::validation);
  const size_t width = widths[type];
  if (n > reader.remaining() / width) return failure("invalid GGUF array length",ErrorCode::validation);
  const auto count = static_cast<size_t>(n);
  const auto start = reader.at;
  if (metadata) {
    metadata->array_type = type;
    metadata->array_size = count;
  }
  if (type == GgufMetadata::String) {
    if (metadata) metadata->strings.reserve(count);
    for (size_t i = 0; i < count; ++i) {
      ZERO_ASSIGN(value,reader.str());
      if (metadata) metadata->strings.push_back(value);
    }
  } else if (type == GgufMetadata::Array) {
    // The API stores nested arrays as their serialized payload in the mmap.
    for (size_t i = 0; i < count; ++i) ZERO_CHECK(read_array(reader,nullptr,depth+1));
  } else {
    ZERO_ASSIGN(values,reader.take(count*width));
    if (type == GgufMetadata::Bool && std::ranges::any_of(values, [](uint8_t value) { return value > 1; }))
      return failure("invalid GGUF boolean array element",ErrorCode::validation);
  }
  if (metadata && type != GgufMetadata::String)
    metadata->array_bytes = reader.bytes.subspan(start, reader.at - start);
  return {};
}
}

Result<std::string_view> GgufReader::str() {
  ZERO_ASSIGN(n,get<uint64_t>());
  if (n > remaining()) return failure("invalid GGUF string length",ErrorCode::validation);
  ZERO_ASSIGN(value,take(static_cast<size_t>(n)));
  return std::string_view{reinterpret_cast<const char*>(value.data()),value.size()};
}

Result<GgufMetadata> read_gguf_value(GgufReader& r, uint32_t type) {
  GgufMetadata m{};
  m.type = type;
  switch (type) {
    case GgufMetadata::U8: { ZERO_ASSIGN(value,r.get<uint8_t>()); m.integer=value; break; }
    case GgufMetadata::I8: { ZERO_ASSIGN(value,r.get<int8_t>()); m.signed_integer=value; break; }
    case GgufMetadata::U16: { ZERO_ASSIGN(value,r.get<uint16_t>()); m.integer=value; break; }
    case GgufMetadata::I16: { ZERO_ASSIGN(value,r.get<int16_t>()); m.signed_integer=value; break; }
    case GgufMetadata::U32: { ZERO_ASSIGN(value,r.get<uint32_t>()); m.integer=value; break; }
    case GgufMetadata::I32: { ZERO_ASSIGN(value,r.get<int32_t>()); m.signed_integer=value; break; }
    case GgufMetadata::U64: { ZERO_ASSIGN(value,r.get<uint64_t>()); m.integer=value; break; }
    case GgufMetadata::I64: { ZERO_ASSIGN(value,r.get<int64_t>()); m.signed_integer=value; break; }
    case GgufMetadata::F32: { ZERO_ASSIGN(value,r.get<float>()); m.real=value; break; }
    case GgufMetadata::F64: { ZERO_ASSIGN(value,r.get<double>()); m.real=value; break; }
    case GgufMetadata::Bool: {
      ZERO_ASSIGN(value,r.get<uint8_t>());
      if (value > 1) return failure("invalid GGUF boolean",ErrorCode::validation);
      m.boolean = value != 0;
      break;
    }
    case GgufMetadata::String: { ZERO_ASSIGN(value,r.str()); m.text=value; break; }
    case GgufMetadata::Array: ZERO_CHECK(read_array(r,&m)); break;
    default: return failure("unknown GGUF metadata type",ErrorCode::validation);
  }
  return m;
}

Result<GgufTensor> read_gguf_tensor(GgufReader& r) {
  GgufTensor tensor{};
  ZERO_ASSIGN(name,r.str());
  tensor.name=name;
  ZERO_ASSIGN(dims,r.get<uint32_t>());
  if (dims > 64) return failure("invalid GGUF tensor rank",ErrorCode::validation);
  tensor.shape.resize(dims);
  for (auto& dim : tensor.shape) {
    ZERO_ASSIGN(value,r.get<uint64_t>());
    dim=value;
  }
  // A zero dimension empties the tensor wherever it stands, so it is looked for before a product can overflow.
  uint64_t elements = std::ranges::contains(tensor.shape,uint64_t(0)) ? 0 : 1;
  for (size_t i = 0; elements && i < tensor.shape.size(); ++i) {
    ZERO_ASSIGN(product,checked_product(elements,tensor.shape[i]));
    elements=product;
  }
  ZERO_ASSIGN(type,r.get<uint32_t>());
  tensor.raw_type=type;
  ZERO_ASSIGN(offset,r.get<uint64_t>());
  tensor.relative_offset=offset;
  if (const auto* format = tensor_format(tensor.raw_type)) {
    tensor.type = format->type;
    const auto [values, size] = format->block;
    if (values > 1 && (tensor.shape.empty() || tensor.shape.front() % values))
      return failure("GGUF quantized rows must contain whole blocks", ErrorCode::validation);
    ZERO_ASSIGN(bytes,checked_product(elements / values,size));
    tensor.byte_size=bytes;
  }
  return tensor;
}

std::optional<GgufBlock> gguf_block(GgufType type) {
  const auto* format = tensor_format(static_cast<uint32_t>(type));
  if (!format) return std::nullopt;
  return format->block;
}

const char* gguf_type_name(GgufType type) {
  const auto* format = tensor_format(static_cast<uint32_t>(type));
  return format ? format->name : "OTHER";
}
}
