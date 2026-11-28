#include "gguf.hpp"
#include "vk_buffer.hpp"
#include <cstring>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <unistd.h>
#include <vector>

namespace zero {
namespace {
void u32(std::vector<uint8_t>& b,uint32_t x){for(unsigned i=0;i<4;++i)b.push_back(uint8_t(x>>(8*i)));}
void u64(std::vector<uint8_t>& b,uint64_t x){for(unsigned i=0;i<8;++i)b.push_back(uint8_t(x>>(8*i)));}
void str(std::vector<uint8_t>& b,const char* s){size_t n=std::strlen(s);u64(b,n);b.insert(b.end(),s,s+n);}
}
bool run_gguf_tests(){
  std::vector<uint8_t> b;u32(b,0x46554747u);u32(b,3);u64(b,2);u64(b,2);
  str(b,"general.alignment");u32(b,4);u32(b,64);
  str(b,"inkling2_loop.layers");u32(b,8);str(b,"3");
  str(b,"blk.0.ffn_gate");u32(b,2);u64(b,256);u64(b,768);u32(b,12);u64(b,0);
  str(b,"blk.6.ffn_down");u32(b,2);u64(b,768);u64(b,2048);u32(b,12);u64(b,144);
  while(b.size()%64)b.push_back(0);
  b.resize(b.size()+((256ull*768+255)/256)*144+((768ull*2048+255)/256)*144,0);
  auto path=std::filesystem::temp_directory_path()/"zero-gguf-test.gguf";
  std::ofstream out(path,std::ios::binary);out.write(reinterpret_cast<const char*>(b.data()),b.size());out.close();
  try{auto f=GgufFile::open(path.string());if(f.version()!=3||f.tensor_count()!=2||f.alignment()!=64||f.data_offset()%64!=0||f.mapped_length()<f.mapped_size()||f.tensors().size()!=2||f.tensors()[0].byte_offset%64!=0||f.tensors()[0].type!=GgufType::Q4_K||f.tensors()[1].byte_size!=((768ull*2048+255)/256)*144){std::filesystem::remove(path);return false;}}
  catch(...){std::filesystem::remove(path);return false;}
  std::filesystem::remove(path);return true;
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
