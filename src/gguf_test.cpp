#include "gguf.hpp"
#include <cstring>
#include <filesystem>
#include <fstream>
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
  try{auto f=GgufFile::open(path.string());if(f.version()!=3||f.tensor_count()!=2||f.alignment()!=64||f.data_offset()%64!=0||f.tensors().size()!=2||f.tensors()[0].byte_offset%64!=0||f.tensors()[0].type!=GgufType::Q4_K||f.tensors()[1].byte_size!=((768ull*2048+255)/256)*144){std::filesystem::remove(path);return false;}}
  catch(...){std::filesystem::remove(path);return false;}
  std::filesystem::remove(path);return true;
}
}
