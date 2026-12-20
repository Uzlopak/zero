#include "qwen-asr/resample_twiddle_plan.hpp"
#include "core/test_support.hpp"
#include <bit>
#include <cstdio>
#include <fstream>
#include <vector>
namespace {
using namespace zero;
std::vector<uint32_t> read(const std::string& path) {
  std::ifstream f(path,std::ios::binary|std::ios::ate);test_require(bool(f),"open PFFFT twiddle fixture");
  auto n=f.tellg();test_require(n>0 && n%4==0,"PFFFT twiddle size");
  std::vector<uint32_t> v(static_cast<size_t>(n)/4);f.seekg(0);
  f.read(reinterpret_cast<char*>(v.data()),n);test_require(bool(f),"read PFFFT twiddle fixture");return v;
}
void check(const std::string& dir) {
  const auto plan=asr::resample_twiddle_plan_2048();
  const auto final=read(dir+"/pffft_finalize_coeff.bin");
  test_require(final.size()>=1536,"finalization coefficient size");
  for(size_t i=0;i<1536;++i) test_require(std::bit_cast<uint32_t>(plan.finalization[i])==final[i],"finalization coefficient bits");
  for (uint32_t pass : {2u,3u,4u,5u}) {
    auto ref=read(dir+(pass==5?"/radf2_last_twiddle.bin":"/radf4_pass"+std::to_string(pass)+"_twiddle.bin"));
    const uint32_t ido=pass==2?4:pass==3?16:pass==4?64:256;
    const uint32_t iw=pass==2?496:pass==3?448:pass==4?256:0;
    const uint32_t cols=pass==5?1:3;
    test_require(ref.size()>=512,"butterfly coefficient size");
    for(uint32_t col=0;col<cols;++col) for(uint32_t i=2;i<ido;i+=2) for(uint32_t j=0;j<2;++j) {
      const size_t index=iw+col*ido+i-2+j;
      if(std::bit_cast<uint32_t>(plan.butterfly[index])!=ref[index]) std::fprintf(stderr,"pass=%u coefficient=%zu\n",pass,index);
      test_require(std::bit_cast<uint32_t>(plan.butterfly[index])==ref[index],"butterfly coefficient bits");
    }
  }
}
}
int main(int argc,char** argv) {
  using namespace zero;test_require(argc==3,"usage: twiddle_plan_test REF_44100 REF_48000");check(argv[1]);check(argv[2]);
}
