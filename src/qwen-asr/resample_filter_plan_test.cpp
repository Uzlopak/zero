#include "core/test_support.hpp"
#include "qwen-asr/resample_filter_plan.hpp"
#include <bit>
#include <cstdio>
#include <fstream>
#include <vector>
namespace {
using namespace zero;
void check(uint32_t rate,const std::string& path,uint32_t taps) {
  auto p=test_value(asr::resample_filter_plan(rate));
  test_require(p.taps==taps && p.preload==taps/2,"filter taps and preload");
  std::ifstream f(path,std::ios::binary|std::ios::ate);test_require(bool(f),"open reference filter");
  test_require(f.tellg()==static_cast<std::streamoff>(p.time.size()*4),"filter reference length");
  std::vector<uint32_t> expected(p.time.size()); f.seekg(0);
  f.read(reinterpret_cast<char*>(expected.data()),static_cast<std::streamsize>(expected.size()*4));test_require(bool(f),"read reference filter");
  size_t bad=0;for(size_t i=0;i<expected.size();++i)bad+=std::bit_cast<uint32_t>(p.time[i])!=expected[i];
  std::fprintf(stderr,"filter rate=%u bit_differences=%zu/%zu\n",rate,bad,expected.size());
  test_require(bad==0,"filter coefficient bits match pinned libsoxr");
}
}
int main(int argc,char** argv) {
  using namespace zero;test_require(argc==3,"usage: filter_plan_test REF_44100 REF_48000");
  test_require(!asr::resample_filter_plan(16000),"unsupported setup rejected");
  check(44100,argv[1],561);check(48000,argv[2],581);
}
