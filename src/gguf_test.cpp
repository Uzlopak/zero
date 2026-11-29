#include "gguf.hpp"
#include "vk_buffer.hpp"
#include <bit>
#include <cstring>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <limits>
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
  if (metadata.at("test.u8").integer != 241 || metadata.at("test.u16").integer != 50000 ||
      metadata.at("test.i8").signed_integer != -7 || metadata.at("test.i16").signed_integer != -1234 ||
      metadata.at("test.i32").signed_integer != -123456 ||
      metadata.at("test.i64").signed_integer != -1099511627777LL || !metadata.at("test.bool").boolean) {
    std::cerr << "GGUF scalar metadata values differ\n";
    return false;
  }

  const auto& strings = metadata.at("test.strings");
  const auto& raw = metadata.at("test.u16_array");
  const auto& ints = metadata.at("test.i32_array");
  const auto& floats = metadata.at("test.f32_array");
  const bool arrays_ok = strings.type == 9 && strings.array_type == 8 && strings.array_size == 3 &&
      strings.strings.size() == 3 && strings.strings[0].empty() && strings.strings[1] == "Grüße" &&
      strings.strings[2] == std::string_view("a\0b", 3) &&
      raw.type == 9 && raw.array_type == 2 && raw.array_size == 2 && raw.array_bytes.size() == 4 &&
      uint8_t(raw.array_bytes[0]) == 0x34 && uint8_t(raw.array_bytes[1]) == 0x12 &&
      uint8_t(raw.array_bytes[2]) == 0xcd && uint8_t(raw.array_bytes[3]) == 0xab &&
      ints.array_type == 5 && ints.array_size == 3 && ints.array_bytes.size() == 12 &&
      ints.int32_at(0) == -1 && ints.int32_at(1) == 0x12345678 &&
      ints.int32_at(2) == std::numeric_limits<int32_t>::min() &&
      floats.array_type == 6 && floats.array_size == 2 && floats.array_bytes.size() == 8 &&
      floats.float32_at(0) == -2.5f && floats.float32_at(1) == 0.25f;
  if (!arrays_ok) std::cerr << "GGUF array metadata values differ\n";
  return arrays_ok;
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
  std::string path = (std::filesystem::temp_directory_path() / "zero-gguf-test-XXXXXX").string();
  const int fd = mkstemp(path.data());
  if (fd < 0) return false;
  close(fd);
  std::ofstream out(path, std::ios::binary);
  out.write(reinterpret_cast<const char*>(b.data()), b.size());
  out.close();
  if (!out) {
    std::filesystem::remove(path);
    return false;
  }
  bool passed = false;
  try {
    auto f = GgufFile::open(path);
    passed = f.version() == 3 && f.tensor_count() == 2 && f.metadata_count() == 13 &&
        f.alignment() == 64 && f.data_offset() % 64 == 0 && f.mapped_length() >= f.mapped_size() &&
        f.tensors().size() == 2 && f.tensors()[0].byte_offset % 64 == 0 &&
        f.tensors()[0].type == GgufType::Q4_K && f.tensors()[1].byte_size == ((768ull * 2048 + 255) / 256) * 144 &&
        check_metadata(f);
  } catch (const std::exception& error) {
    std::cerr << "GGUF test: " << error.what() << '\n';
  }
  std::filesystem::remove(path);
  return passed;
}

bool run_gguf_import_tests() {
  const long page = sysconf(_SC_PAGESIZE);
  void* memory = nullptr;
  if (page <= 0 || posix_memalign(&memory, static_cast<size_t>(page), static_cast<size_t>(page)) != 0)
    return false;
  std::memset(memory, 0x5a, static_cast<size_t>(page));
  try {
    VkDeviceContext context;
    HostImportedBuffer tensor(context, memory, static_cast<VkDeviceSize>(page));
    if (!tensor.handle() || tensor.size() != static_cast<VkDeviceSize>(page)) {
      std::free(memory);
      return false;
    }
    std::cout << "PASS gguf_host_buffer storage=" << (tensor.imported() ? "imported" : "fallback_memcpy")
              << " alignment=" << tensor.min_alignment() << '\n';
    auto* unaligned = static_cast<uint8_t*>(std::malloc(static_cast<size_t>(page) + 1u));
    if (!unaligned) { std::free(memory); return false; }
    std::memset(unaligned + 1u, 0x3c, static_cast<size_t>(page));
    HostImportedBuffer fallback(context, unaligned + 1u, static_cast<VkDeviceSize>(page));
    const bool fallback_ok = !fallback.imported() && !fallback.fallback_reason().empty();
    std::free(unaligned);
    if (!fallback_ok) { std::free(memory); return false; }
    std::cout << "PASS gguf_host_fallback reason=\"" << fallback.fallback_reason() << "\"\n";
  } catch (const std::exception& error) {
    std::cerr << "GGUF host buffer test: " << error.what() << '\n';
    std::free(memory);
    return false;
  }
  std::free(memory);
  return true;
}
}
