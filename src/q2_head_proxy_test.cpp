#include "q2_head_proxy.hpp"
#include "test_support.hpp"
#include <array>
#include <cmath>
#include <limits>

int main() {
  using namespace zero;
  std::vector<uint8_t> raw(3*34);
  for (uint32_t r=0;r<3;++r) {
    raw[r*34]=0;raw[r*34+1]=r==1?0xbc:r==2?0x80:0x3c;
    for (uint32_t j=0;j<32;++j) raw[r*34+2+j]=uint8_t(int8_t(int(j%4)*2-3));
  }
  const auto proxy=test_value(make_q2_head_proxy(raw,32,3));
  test_require(proxy.payload.size()==6 && proxy.scales.size()==2,"Q2 proxy extents");
  test_require(proxy.payload[0]==0xe4e4e4e4u && proxy.payload[2]==0x1b1b1b1bu &&
      proxy.payload[4]==0 && proxy.scales[0]==0x3c003c00u && proxy.scales[1]==0,
      "Q2 codes, negative source scale, zero block or odd scale padding");
  std::array<float,32> x{};x[0]=1;
  const auto scores=test_value(score_q2_head(proxy,x,3,0));
  test_require(scores==std::vector<float>({-3,3,0}),"Q2 independent exact-level dots");
  test_require(test_value(q2_head_candidates(proxy,x,3,2,0))==std::vector<uint32_t>({1,2}),"Q2 candidate ranking");
  test_require(test_value(q2_head_candidates(proxy,x,1,64,0))==std::vector<uint32_t>({0}),"Q2 visible boundary");
  const auto capped=test_value(score_q2_head(proxy,x,3,2));
  test_require(std::abs(capped[1]-float(2*std::tanh(1.5)))<1e-6,"Q2 softcap");
  x.fill(0);
  test_require(test_value(q2_head_candidates(proxy,x,3,64,0))==std::vector<uint32_t>({0,1,2}),"Q2 deterministic ties");
  test_require(!make_q2_head_proxy(raw,0,3) && !make_q2_head_proxy(raw,31,3) &&
      !make_q2_head_proxy(raw,32,0) && !make_q2_head_proxy(std::span(raw).first(raw.size()-1),32,3),"Q2 source shape");
  for (uint32_t bits : {0x7c00u,0xfc00u,0x7e01u}) {
    auto invalid=raw;invalid[0]=uint8_t(bits);invalid[1]=uint8_t(bits>>8);
    const auto rejected=make_q2_head_proxy(invalid,32,3);
    test_require(!rejected && rejected.error().code==ErrorCode::unsupported,"Q2 nonfinite scale fallback");
  }
  auto large=raw;large[0]=0xff;large[1]=0x7b;large[2]=127;
  const auto overflow=make_q2_head_proxy(large,32,3);
  test_require(!overflow && overflow.error().code==ErrorCode::unsupported,"Q2 scale overflow fallback");
  auto small=raw;small[0]=1;small[1]=0;
  for (uint32_t j=0;j<32;++j) small[2+j]=3;
  const auto subnormal=test_value(make_q2_head_proxy(small,32,3));
  test_require((subnormal.scales[0]&0xffffu)==1,"Q2 subnormal scale");
  std::vector<uint8_t> grouped(4*34);
  const std::array<uint16_t,4> group_scales{0x3c00,0x4000,0xbc00,0x3800};
  for (uint32_t b=0;b<4;++b) {
    grouped[b*34]=uint8_t(group_scales[b]);grouped[b*34+1]=uint8_t(group_scales[b]>>8);
    for (uint32_t j=0;j<32;++j) grouped[b*34+2+j]=uint8_t(int8_t(int(j%4)*2-3));
  }
  const auto multi=test_value(make_q2_head_proxy(grouped,64,2));
  std::array<float,64> two_groups{};two_groups[0]=1;two_groups[32]=2;
  test_require(test_value(score_q2_head(multi,two_groups,2,0))==std::vector<float>({-15,0}),
      "Q2 row/group strides or independent scale application");
  test_require(!score_q2_head(proxy,std::span(x).first(31),3,0) &&
      !score_q2_head(proxy,x,4,0) && !score_q2_head(proxy,x,0,0) &&
      !q2_head_candidates(proxy,x,3,0,0) && !q2_head_candidates(proxy,x,3,65,0),"Q2 selection bounds");
  x[0]=std::numeric_limits<float>::quiet_NaN();
  test_require(!score_q2_head(proxy,x,3,0),"Q2 nonfinite activation");x[0]=0;
  auto broken=proxy;broken.payload.pop_back();
  test_require(!score_q2_head(broken,x,3,0),"Q2 truncated payload");
  broken=proxy;broken.scales[0]=0x7c00;
  test_require(!score_q2_head(broken,x,3,0) &&
      !score_q2_head(proxy,x,3,std::numeric_limits<float>::infinity()),"Q2 invalid score domain");
}
