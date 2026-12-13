#include "format/gguf.hpp"
#include "core/test_support.hpp"
#include <bit>
#include <cstring>
#include <cstdlib>
#include <filesystem>
#include <iostream>
#include <limits>
#include <memory>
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
  if (at("test.u8").integer != 241 || at("test.u16").integer != 50000 ||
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

void check_invalid_files() {
  const auto rejected = [](const std::vector<uint8_t>& bytes, std::string_view reason) {
    const auto result = open_fixture(bytes);
    test_require(!result, reason);
    test_require(!result.error().message.empty(), "GGUF failure includes context");
  };
  auto b = header(); b[0] = 0; rejected(b, "GGUF accepted incorrect magic");
  b = header(); b[4] = 2; rejected(b, "GGUF accepted unsupported version");
  b = header(); b.resize(20); rejected(b, "GGUF accepted truncated header");
  b = header(0, 1); u64(b, UINT64_MAX); rejected(b, "GGUF accepted overflowing string length");
  b = header(0, 1); str(b, "bool"); u32(b, 7); b.push_back(2);
  rejected(b, "GGUF accepted invalid boolean");
  b = header(0, 1); array(b, "bools", 7, 1); b.push_back(2);
  rejected(b, "GGUF accepted invalid boolean array");
  b = header(0, 1); array(b, "array", 5, UINT64_MAX);
  rejected(b, "GGUF accepted overflowing array length");
  b = header(0, 1); str(b, "unknown"); u32(b, 99);
  rejected(b, "GGUF accepted unknown metadata type");
  b = header(0, 2);
  for (unsigned i = 0; i < 2; ++i) { str(b, "duplicate"); u32(b, 4); u32(b, i); }
  rejected(b, "GGUF accepted duplicate metadata keys");
  b = header(2);
  for (unsigned i = 0; i < 2; ++i) { str(b, "twice"); u32(b, 1); u64(b, 1); u32(b, 0); u64(b, 0); }
  while (b.size() % 32) b.push_back(0);
  b.resize(b.size() + 4);
  rejected(b, "GGUF accepted two tensors of one name");
  for (uint32_t alignment : {0u, 4u, 7u, 24u}) {
    b = header(0, 1); str(b, "general.alignment"); u32(b, 4); u32(b, alignment);
    rejected(b, "GGUF accepted invalid alignment");
  }
  b = header(1); str(b, "rank"); u32(b, 65);
  rejected(b, "GGUF accepted excessive tensor rank");
  b = header(1); str(b, "overflow"); u32(b, 2); u64(b, UINT64_MAX); u64(b, 2);
  rejected(b, "GGUF accepted overflowing tensor size");
  b = header(1); str(b, "outside"); u32(b, 1); u64(b, 1); u32(b, 0); u64(b, UINT64_MAX);
  while (b.size() % 32) b.push_back(0);
  rejected(b, "GGUF accepted tensor offset outside mapping");
}

// Arrays of arrays stay serialized in the mapping, to a bounded depth; read_into copies file bytes.
void check_nested_arrays_and_reads() {
  auto b = header(0, 1);
  array(b, "nested", 9, 2);
  for (uint32_t value : {7u, 8u}) { u32(b, 4); u64(b, 1); u32(b, value); }
  const auto file = test_value(open_fixture(b));
  const auto found = file.metadata().find("nested");
  test_require(found != file.metadata().end() && found->second.array_type == 9 && found->second.array_size == 2 &&
               found->second.array_bytes.size() == 32, "nested array payload");

  b = header(0, 1);
  array(b, "deep", 9, 1);
  for (unsigned i = 0; i < 70; ++i) { u32(b, 9); u64(b, 1); }
  u32(b, 4); u64(b, 0);
  test_require(!open_fixture(b), "accepted arrays nested past the limit");

  std::vector<uint8_t> copied(8);
  test_ok(file.read_into(0, copied));
  test_require(std::memcmp(copied.data(), file.data(), copied.size()) == 0, "read_into bytes");
  test_require(!file.read_into(file.mapped_size() - 4, copied) && !file.read_into(UINT64_MAX, copied),
               "read_into past the file");
}

void check_directory() {
  const auto directory = GgufFile::open("/tmp");
  test_require(!directory && directory.error().message.find("not a regular file") != std::string::npos,
               "a directory is named as such");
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
bool run_gguf_tests(){
  std::vector<uint8_t> b;u32(b,0x46554747u);u32(b,3);u64(b,2);u64(b,13);
  str(b,"general.alignment");u32(b,4);u32(b,64);
  str(b,"inkling2_loop.layers");u32(b,8);str(b,"3");
  append_metadata(b);
  str(b,"blk.0.ffn_gate");u32(b,2);u64(b,256);u64(b,768);u32(b,12);u64(b,0);
  str(b,"blk.6.ffn_down");u32(b,2);u64(b,768);u64(b,2048);u32(b,12);u64(b,144);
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
  check_invalid_files();
  check_nested_arrays_and_reads();
  check_directory();
  check_quantized_rows();
  for (uint64_t threshold : {uint64_t(0),UINT64_MAX}) {
    test_ok(prefetch_mapped_pages(std::span(f.data(),f.mapped_length()),std::span(f.data()+4098,17003)));
    test_ok(f.prefetch(4098,17003));
    test_ok(f.discard_source_pages(std::span(f.data()+4096,f.mapped_size()-8192),threshold));
    test_require(std::memcmp(f.data(),b.data(),b.size())==0,"GGUF page reclamation changed file views");
  }
  test_require(!f.discard_source_pages(std::span(b.data(),b.size())),"GGUF reclamation accepted foreign memory");
  test_require(!prefetch_mapped_pages(std::span(f.data(),f.mapped_length()),b),"GGUF prefetch accepted foreign memory");
  test_require(!f.prefetch(f.mapped_size()-16,17),"GGUF prefetch accepted a range past the file");
  test_require(!gguf_memory_pressure(0),"zero threshold did not disable reclaim");
  const auto missing = GgufFile::open("/zero-no-such-directory/fixture.gguf");
  test_require(!missing && missing.error().code == ErrorCode::io, "missing GGUF reports an IO error");
  return passed;
}
}
