#include "core/test_support.hpp"
#include "probe.hpp"
#include <algorithm>
#include <array>
#include <bit>

namespace zero::opcodes {
namespace {
std::array<uint32_t,8> want(const std::vector<Family>& families, const std::string& name) {
  const auto it=std::find_if(families.begin(),families.end(),[&](const Family& f) { return f.name==name; });
  test_require(it!=families.end(),"no family "+name);
  test_require(it->on_request,name+" may hang the GPU: it runs only when named");
  // The form itself and the same conversion in two documented steps, so that the second proves the kernel around it.
  test_require(it->probes.size()==2 && it->probes[1].slot==1 && 64<=it->thread_bytes,name+": the form and its control");
  std::array<uint32_t,8> out{}, control{};
  it->probes[0].expect(it->inputs,0,out.data());
  it->probes[1].expect(it->inputs,0,control.data());
  test_require(out==control,name+": both expect the same");
  return out;
}
}
}

// x = 1, -2; bf = 2.5, -2.5, ...; hf = -2, 3, ...; the integers start 7, -8, 1000003.
int main() {
  using namespace zero::opcodes;
  using zero::test_require;
  const auto families=cross_families();
  test_require(want(families,"bf_to_hf")[0]==0xc1004100,"2.5 and -2.5 as fp16");
  test_require(want(families,"hf_to_bf")[0]==0x4040c000,"-2 and 3 as bf16");
  test_require((want(families,"d_to_bf")[1]&0xffff)==0x4974,"1000003 rounds to bf16");
  test_require(want(families,"bf_to_d")[0]==2 && want(families,"bf_to_d")[1]==uint32_t(-2),"toward zero");
  test_require(want(families,"mad_hf_bf")[0]==std::bit_cast<uint32_t>(.5f),"hf + bf*x = -2 + 2.5*1");
}
