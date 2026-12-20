#include "qwen-asr/resample_poly_plan.hpp"
#include "core/test_support.hpp"
#include <bit>
#include <cstdio>
#include <fstream>
#include <vector>
int main(int argc,char** argv) {
  using namespace zero;test_require(argc==2,"usage: poly_plan_test REFERENCE_COEFFICIENTS");
  auto p=test_value(asr::resample_poly_plan_44100());
  test_require(p.taps==12 && p.phases==160 && p.preload==5,"polyphase plan dimensions");
  std::ifstream f(argv[1],std::ios::binary|std::ios::ate);test_require(bool(f),"open polyphase coefficients");
  test_require(f.tellg()==static_cast<std::streamoff>(p.coefficients.size()*4),"polyphase coefficient size");
  std::vector<uint32_t> expected(p.coefficients.size());f.seekg(0);
  f.read(reinterpret_cast<char*>(expected.data()),static_cast<std::streamsize>(expected.size()*4));test_require(bool(f),"read polyphase coefficients");
  size_t bad=0;for(size_t i=0;i<expected.size();++i)bad+=std::bit_cast<uint32_t>(p.coefficients[i])!=expected[i];
  std::fprintf(stderr,"polyphase coefficient bit_differences=%zu/%zu\n",bad,expected.size());
  test_require(bad==0,"polyphase coefficient bits match pinned libsoxr");
}
