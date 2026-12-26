#include "format/gguf.hpp"
#include "core/test_support.hpp"
#include <bit>
#include <cstring>
#include <cstdlib>
#include <filesystem>
#include <iostream>
#include <limits>
#include <memory>
#include <sstream>
#include <sys/stat.h>
#include <string_view>
#include <unistd.h>
#include <vector>

namespace zero {
namespace {
void u16(std::vector<uint8_t>& b,uint16_t x){for(unsigned i=0;i<2;++i)b.push_back(uint8_t(x>>(8*i)));}
void u32(std::vector<uint8_t>& b,uint32_t x){for(unsigned i=0;i<4;++i)b.push_back(uint8_t(x>>(8*i)));}
void u64(std::vector<uint8_t>& b,uint64_t x){for(unsigned i=0;i<8;++i)b.push_back(uint8_t(x>>(8*i)));}
void str(std::vector<uint8_t>& b,std::string_view s){u64(b,s.size());b.insert(b.end(),s.begin(),s.end());}

void array(std::vector<uint8_t>& b, std::string_view key, uint32_t type, uint64_t size) {
  str(b, key);
  u32(b, 9);
  u32(b, type);
  u64(b, size);
}

void append_metadata(std::vector<uint8_t>& b) {
  str(b, "test.u8"); u32(b, 0); b.push_back(241);
  str(b, "test.i8"); u32(b, 1); b.push_back(static_cast<uint8_t>(-7));
  str(b, "test.u16"); u32(b, 2); u16(b, 50000);
  str(b, "test.i16"); u32(b, 3); u16(b, static_cast<uint16_t>(-1234));
  str(b, "test.i32"); u32(b, 5); u32(b, static_cast<uint32_t>(-123456));
  str(b, "test.i64"); u32(b, 11); u64(b, static_cast<uint64_t>(-1099511627777LL));
  str(b, "test.bool"); u32(b, 7); b.push_back(1);

  array(b, "test.strings", 8, 3);
  str(b, ""); str(b, "Grüße"); str(b, std::string_view("a\0b", 3));
  array(b, "test.u16_array", 2, 2);
  u16(b, 0x1234); u16(b, 0xabcd);
  array(b, "test.i32_array", 5, 3);
  u32(b, 0xffffffffu); u32(b, 0x12345678u); u32(b, 0x80000000u);
  array(b, "test.f32_array", 6, 2);
  u32(b, std::bit_cast<uint32_t>(-2.5f)); u32(b, std::bit_cast<uint32_t>(0.25f));
}

bool check_metadata(const GgufFile& file) {
  const auto& metadata = file.metadata();
  const auto at = [&](const std::string& key) -> const GgufMetadata& {
    const auto found = metadata.find(key);
    test_require(found != metadata.end(), "missing GGUF fixture metadata: " + key);
    return found->second;
  };
  if (at("test.string").text != "3" || at("test.u8").integer != 241 || at("test.u16").integer != 50000 ||
      at("test.i8").signed_integer != -7 || at("test.i16").signed_integer != -1234 ||
      at("test.i32").signed_integer != -123456 ||
      at("test.i64").signed_integer != -1099511627777LL || !at("test.bool").boolean) {
    std::cerr << "GGUF scalar metadata values differ\n";
    return false;
  }

  const auto& strings = at("test.strings");
  const auto& raw = at("test.u16_array");
  const auto& ints = at("test.i32_array");
  const auto& floats = at("test.f32_array");
  const bool arrays_ok = strings.type == 9 && strings.array_type == 8 && strings.array_size == 3 &&
      strings.strings.size() == 3 && strings.strings[0].empty() && strings.strings[1] == "Grüße" &&
      strings.strings[2] == std::string_view("a\0b", 3) &&
      raw.type == 9 && raw.array_type == 2 && raw.array_size == 2 && raw.array_bytes.size() == 4 &&
      uint8_t(raw.array_bytes[0]) == 0x34 && uint8_t(raw.array_bytes[1]) == 0x12 &&
      uint8_t(raw.array_bytes[2]) == 0xcd && uint8_t(raw.array_bytes[3]) == 0xab &&
      ints.array_type == 5 && ints.array_size == 3 && ints.array_bytes.size() == 12 &&
      test_value(ints.int32_at(0)) == -1 && test_value(ints.int32_at(1)) == 0x12345678 &&
      test_value(ints.int32_at(2)) == std::numeric_limits<int32_t>::min() &&
      floats.array_type == 6 && floats.array_size == 2 && floats.array_bytes.size() == 8 &&
      test_value(floats.float32_at(0)) == -2.5f && test_value(floats.float32_at(1)) == 0.25f;
  test_require(!ints.int32_at(3) && !floats.float32_at(2), "GGUF accessors reject invalid indices");
  test_require(!ints.float32_at(0) && !floats.int32_at(0) && !strings.int32_at(0),
               "GGUF accessors reject incorrect element types");
  if (!arrays_ok) std::cerr << "GGUF array metadata values differ\n";
  return arrays_ok;
}

Result<GgufFile> open_fixture(const std::vector<uint8_t>& bytes) {
  std::error_code error;
  const auto directory = std::filesystem::temp_directory_path(error);
  if (error) return failure("cannot locate GGUF fixture directory: " + error.message(), ErrorCode::io);
  struct TempFile {
    std::string path;
    int fd = mkstemp(path.data());
    ~TempFile() { if (fd >= 0) { close(fd); unlink(path.c_str()); } }
  } file{(directory / "zero-gguf-test-XXXXXX").string()};
  if (file.fd < 0 || write(file.fd, bytes.data(), bytes.size()) != static_cast<ssize_t>(bytes.size()))
    return failure("cannot write GGUF fixture", ErrorCode::io);
  // Unlinking the fixture after open must leave all borrowed mmap views valid.
  return GgufFile::open(file.path);
}

std::vector<uint8_t> header(uint64_t tensors = 0, uint64_t metadata = 0) {
  std::vector<uint8_t> b;
  u32(b, 0x46554747u); u32(b, 3); u64(b, tensors); u64(b, metadata);
  return b;
}

// Each fixture breaks one rule; the message pins the refusal to that rule, not to a later truncation.
void rejected(const std::vector<uint8_t>& bytes, std::string_view message, ErrorCode code = ErrorCode::validation) {
  const auto result = open_fixture(bytes);
  test_require(!result && result.error().code == code && result.error().message.find(message) != std::string::npos,
               "GGUF refusal: " + std::string(message) + " / " + (result ? "accepted" : result.error().message));
}

void pad(std::vector<uint8_t>& b, size_t data = 0) {
  while (b.size() % 32) b.push_back(0);
  b.resize(b.size() + data);
}

// A tensor directory entry: name, shape, type, offset.
void entry(std::vector<uint8_t>& b, std::string_view name, std::initializer_list<uint64_t> shape, uint32_t type,
           uint64_t offset) {
  str(b, name); u32(b, uint32_t(shape.size()));
  for (const uint64_t d : shape) u64(b, d);
  u32(b, type); u64(b, offset);
}

void check_invalid_headers_and_metadata() {
  auto b = header(); b[0] = 0; rejected(b, "bad GGUF magic");
  b = header(); b[4] = 2; rejected(b, "unsupported GGUF version", ErrorCode::unsupported);
  b = header(); b.resize(20); rejected(b, "invalid GGUF file size");
  b = header(0, 1); u64(b, UINT64_MAX); rejected(b, "invalid GGUF string length");
  b = header(0, 1); str(b, "bool"); u32(b, 7); b.push_back(2);
  rejected(b, "invalid GGUF boolean");
  b = header(0, 1); array(b, "bools", 7, 1); b.push_back(2);
  rejected(b, "invalid GGUF boolean array element");
  b = header(0, 1); array(b, "array", 5, UINT64_MAX); u32(b, 1);
  rejected(b, "invalid GGUF array length");
  b = header(0, 1); array(b, "array", 99, 0); u32(b, 0);
  rejected(b, "unknown GGUF array element type");
  b = header(0, 1); array(b, "strings", 8, (1u << 24) + 1); u64(b, 0);
  rejected(b, "GGUF string array too long");
  b = header(0, 1); array(b, "deep", 9, 1);
  for (unsigned i = 0; i < 70; ++i) { u32(b, 9); u64(b, 1); }
  u32(b, 4); u64(b, 0);
  rejected(b, "nesting too deep");
  b = header(0, 1); str(b, "unknown"); u32(b, 99); u64(b, 0);
  rejected(b, "unknown GGUF metadata type");
  b = header(0, 2);
  for (unsigned i = 0; i < 2; ++i) { str(b, "duplicate"); u32(b, 4); u32(b, i); }
  rejected(b, "duplicate GGUF metadata key");
  for (uint32_t alignment : {0u, 4u, 7u, 24u}) {
    b = header(0, 1); str(b, "general.alignment"); u32(b, 4); u32(b, alignment);
    pad(b);
    rejected(b, "invalid GGUF general.alignment");
  }
}

void check_invalid_tensors() {
  constexpr uint32_t f32 = 0;
  auto b = header(2);
  entry(b, "twice", {1}, f32, 0); entry(b, "twice", {1}, f32, 32);
  pad(b, 64);
  rejected(b, "duplicate GGUF tensor name");
  b = header(1); str(b, "rank"); u32(b, 65);
  for (unsigned i = 0; i < 65; ++i) u64(b, 1);
  u32(b, f32); u64(b, 0); pad(b, 4);
  rejected(b, "invalid GGUF tensor rank");
  b = header(1); entry(b, "overflow", {uint64_t(1) << 32, uint64_t(1) << 32}, f32, 0); pad(b, 4);
  rejected(b, "GGUF tensor size overflow");
  b = header(1); entry(b, "bytes", {uint64_t(1) << 62}, f32, 0); pad(b, 4);
  rejected(b, "GGUF tensor size overflow");
  b = header(1); entry(b, "outside", {1}, f32, uint64_t(1) << 40); pad(b);
  rejected(b, "GGUF tensor offset outside file");
  b = header(1); entry(b, "long", {9}, f32, 0); pad(b, 32);
  rejected(b, "GGUF tensor size outside file");
  b = header(1); entry(b, "cut", {1}, f32, 0);
  rejected(b, "GGUF tensor data starts outside file");
  b = header(1); str(b, "directory");
  rejected(b, "truncated GGUF");
  // Type 8 is Q8_0, 32 values in a block: a row of 33 ends inside one.
  b = header(1); entry(b, "partial", {33}, 8, 0); pad(b, 64);
  rejected(b, "quantized rows must contain whole blocks");
  b = header(1); entry(b, "odd", {1}, f32, 1); pad(b, 64);
  rejected(b, "GGUF tensor offset not aligned");
  // 16 floats are 64 bytes; a second tensor at 32 lies inside them, in either order.
  for (const bool first : {true, false}) {
    b = header(2);
    if (first) entry(b, "wide", {16}, f32, 0);
    entry(b, "inside", {1}, f32, 32);
    if (!first) entry(b, "wide", {16}, f32, 0);
    pad(b, 64);
    rejected(b, "GGUF tensors overlap");
  }
}

// A zero dimension makes a tensor empty, wherever it stands; a type the reader does not know keeps size 0.
void check_tensor_sizes() {
  constexpr uint64_t huge = uint64_t(1) << 32;
  auto b = header(4);
  entry(b, "zero.first", {0, huge, huge}, 0, 0);
  entry(b, "zero.last", {huge, huge, 0}, 0, 0);
  entry(b, "unknown", {7}, 99, 0);
  entry(b, "data", {2}, 0, 0);
  pad(b, 8);
  const auto file = test_value(open_fixture(b));
  const auto& t = file.tensors();
  test_require(t.size() == 4 && !t[0].byte_size && !t[1].byte_size && t[3].byte_size == 8, "empty tensors");
  test_require(t[2].type == GgufType::Unknown && t[2].raw_type == 99 && !t[2].byte_size, "an unknown tensor type");
}

// Gaps between tensors and a directory out of offset order are both fine.
void check_tensor_order() {
  auto b = header(2);
  entry(b, "second", {1}, 0, 96); entry(b, "first", {8}, 0, 0);
  pad(b, 100);
  test_require(test_value(open_fixture(b)).tensors().size() == 2, "tensors in any order, with gaps");
}

// Arrays of arrays stay serialized in the mapping, to a bounded depth; read_into copies file bytes.
void check_nested_arrays_and_reads() {
  auto b = header(0, 1);
  array(b, "nested", 9, 2);
  for (uint32_t value : {7u, 8u}) { u32(b, 4); u64(b, 1); u32(b, value); }
  const auto file = test_value(open_fixture(b));
  const auto found = file.metadata().find("nested");
  test_require(found != file.metadata().end() && found->second.array_type == GgufMetadata::Array &&
               found->second.array_size == 2 && found->second.array_bytes.size() == 32, "nested array payload");

  std::vector<uint8_t> copied(8);
  test_ok(file.read_into(0, copied));
  test_require(std::memcmp(copied.data(), file.data(), copied.size()) == 0, "read_into bytes");
  test_require(!file.read_into(file.mapped_size() - 4, copied) && !file.read_into(UINT64_MAX, copied),
               "read_into past the file");
}

// Neither a directory nor a pipe is opened as a file; opening a pipe must not wait for a writer.
void check_not_regular() {
  std::error_code error;
  const auto temporary = std::filesystem::temp_directory_path(error);
  test_require(!error, "temporary directory");
  std::string directory = (temporary / "zero-gguf-test-XXXXXX").string();
  test_require(mkdtemp(directory.data()) != nullptr, "temporary directory for a pipe");
  const std::string pipe = directory + "/pipe";
  test_require(!mkfifo(pipe.c_str(), 0600), "make a pipe");
  alarm(10);
  for (const auto& path : {directory, pipe}) {
    const auto opened = GgufFile::open(path);
    test_require(!opened && opened.error().message.find("not a regular file") != std::string::npos,
                 "what is not a file is named as such");
  }
  alarm(0);
  unlink(pipe.c_str());
  rmdir(directory.c_str());
}

// Keys and names come from the file: none of their control characters reaches the terminal.
void check_inspection() {
  auto b = header(1, 2);
  str(b, "general.architecture"); u32(b, 8); str(b, "a\x1b[2J\xc2\x9b");
  str(b, "qwen4exp.\x1b]0;x\x07"); u32(b, 4); u32(b, 3);
  entry(b, "blk.0.\x1b[31m\nname", {2}, 0, 0);
  pad(b, 8);
  std::error_code error;
  const auto temporary = std::filesystem::temp_directory_path(error);
  std::string path = (temporary / "zero-gguf-test-XXXXXX").string();
  const int fd = mkstemp(path.data());
  test_require(!error && fd >= 0 && write(fd, b.data(), b.size()) == ssize_t(b.size()), "inspection fixture");
  std::ostringstream out;
  auto* console = std::cout.rdbuf(out.rdbuf());
  const Status status = inspect_gguf(path);
  std::cout.rdbuf(console);
  close(fd);
  unlink(path.c_str());
  test_ok(status);
  const std::string text = out.str();
  test_require(text.find('\x1b') == std::string::npos && text.find('\x07') == std::string::npos &&
               text.find("\xc2\x9b") == std::string::npos, "control characters are escaped");
  test_require(text.find("qwen4exp.\\u001b]0;x\\u0007 type=4 value=3\n") != std::string::npos &&
               text.find("blk.0.\\u001b[31m\\nname shape=2 ") != std::string::npos &&
               text.find("\"a\\u001b[2J\\u009b\"") != std::string::npos &&
               text.find(" bytes=8 type=F32 raw_type=0 aligned=1 relative_offset=0\n") != std::string::npos,
               "inspection text");
}

void check_quantized_rows() {
  const auto tensor = [](GgufType type, uint64_t columns, uint64_t rows, size_t bytes) {
    auto b = header(1);
    str(b,"quantized"); u32(b,2); u64(b,columns); u64(b,rows);
    u32(b,static_cast<uint32_t>(type)); u64(b,0);
    while (b.size()%32) b.push_back(0);
    b.resize(b.size()+bytes);
    return open_fixture(b);
  };
  struct Format { GgufType type; uint32_t block, bytes; };
  for (const auto f : {Format{GgufType::Q8_0,32,34}, Format{GgufType::Q4_K,256,144},
                       Format{GgufType::Q6_K,256,210}, Format{GgufType::NVFP4,64,36},
                       Format{GgufType::Q5_K,256,176}, Format{GgufType::IQ4_XS,256,136}}) {
    const auto aligned = test_value(tensor(f.type,f.block,2,size_t(f.bytes)*2));
    test_require(aligned.tensors().size()==1 && aligned.tensors()[0].byte_size==uint64_t(f.bytes)*2,
                 "GGUF rejected block-aligned quantized rows");
    const auto split = tensor(f.type,f.block/2,2,f.bytes);
    test_require(!split && split.error().code==ErrorCode::validation,
                 "GGUF accepted a quantization block split across two rows");
  }
}
}
bool run_gguf_tests();
bool run_gguf_tests(){
  std::vector<uint8_t> b;u32(b,0x46554747u);u32(b,3);u64(b,2);u64(b,13);
  str(b,"general.alignment");u32(b,4);u32(b,64);
  str(b,"test.string");u32(b,8);str(b,"3");
  append_metadata(b);
  str(b,"blk.0.ffn_gate");u32(b,2);u64(b,256);u64(b,768);u32(b,12);u64(b,0);
  str(b,"blk.6.ffn_down");u32(b,2);u64(b,768);u64(b,2048);u32(b,12);u64(b,110592);
  while(b.size()%64)b.push_back(0);
  b.resize(b.size()+((256ull*768+255)/256)*144+((768ull*2048+255)/256)*144,0);
  auto original = test_value(open_fixture(b));
  GgufFile f = std::move(original);
  GgufFile moved;
  moved = std::move(f);
  f = std::move(moved);
  const bool passed = f.version() == 3 && f.tensor_count() == 2 && f.metadata_count() == 13 &&
      f.alignment() == 64 && f.data_offset() % 64 == 0 && f.mapped_length() >= f.mapped_size() &&
      f.tensors().size() == 2 && f.tensors()[0].byte_offset % 64 == 0 &&
      f.tensors()[0].type == GgufType::Q4_K && f.tensors()[1].byte_size == ((768ull * 2048 + 255) / 256) * 144 &&
      check_metadata(f);
  check_invalid_headers_and_metadata();
  check_invalid_tensors();
  check_tensor_sizes();
  check_tensor_order();
  check_not_regular();
  check_inspection();
  check_nested_arrays_and_reads();
  check_quantized_rows();
  test_ok(f.prefetch(4098,17003));
  test_require(!f.prefetch(f.mapped_size()-16,17),"GGUF prefetch accepted a range past the file");
  const auto missing = GgufFile::open("/zero-no-such-directory/fixture.gguf");
  test_require(!missing && missing.error().code == ErrorCode::io, "missing GGUF reports an IO error");
  return passed;
}
}
