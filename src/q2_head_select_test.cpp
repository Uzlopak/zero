#include "q2_head_select.hpp"
#include "q8_codec.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <numeric>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create(false));
  for (const uint32_t n:{1u,37u,1025u,200058u}) {
    std::vector<float> scores(n);
    for (uint32_t i=0;i<n;++i) scores[i]=float(int((i*73)%257)-128);
    std::vector<uint32_t> expected(n); std::iota(expected.begin(),expected.end(),0);
    const uint32_t kept=std::min(n,64u);
    std::partial_sort(expected.begin(),expected.begin()+kept,expected.end(),[&](uint32_t a,uint32_t b) {
      return scores[a]!=scores[b]?scores[a]>scores[b]:a<b;
    });
    auto input=test_value(kernel_upload<float>(ctx,scores));
    auto output=test_value(kernel_buffer(ctx,64*8));
    auto batch=test_value(KernelBatch::create(ctx));
    auto scratch=test_value(record_q2_head_shortlist(ctx,batch,input,n,output));
    test_ok(batch.prepare()); test_ok(batch.run());
    for (uint32_t i=0;i<64;++i) {
      const auto* pair=output.data<uint32_t>()+2*i;
      test_require(pair[0]==(i<kept?expected[i]:UINT32_MAX),"GPU shortlist changed top64 order, tie or empty slot");
    }
    for (const auto& m:batch.measurements())
      test_require(m.diagnostics.registers<=64 && !m.diagnostics.spills && !m.diagnostics.fills,"GPU top64 spills");
  }
  constexpr uint32_t k=64,n=37;
  std::vector<int8_t> payload(k*n);
  std::vector<uint32_t> scales(n,0x3c003c00u);
  std::vector<uint8_t> raw(n*2*34);
  for (uint32_t r=0;r<n;++r) for (uint32_t b=0;b<2;++b) {
    raw[(r*2+b)*34+1]=0x3c;
    for (uint32_t i=0;i<32;++i) {
      const auto q=int8_t(int((r*17+b*3+i)%255)-127);
      payload[r*k+b*32+i]=q; raw[(r*2+b)*34+2+i]=uint8_t(q);
    }
  }
  std::array<float,k> x{};for (uint32_t i=0;i<k;++i) x[i]=float(int(i%13)-6)/64;
  auto weights=test_value(kernel_upload<int8_t>(ctx,payload));
  auto scale=test_value(kernel_upload<uint32_t>(ctx,scales));
  auto input=test_value(kernel_upload<float>(ctx,x));
  std::vector<uint32_t> candidates(128,UINT32_MAX);
  for (uint32_t j=0;j<7;++j) candidates[2*j]=j*5;
  auto shortlist=test_value(kernel_upload<uint32_t>(ctx,candidates));
  auto cap=test_value(kernel_upload<float>(ctx,std::array{2.f}));
  auto logits=test_value(kernel_buffer(ctx,n*4));
  auto partials=test_value(kernel_buffer(ctx,64*8));
  auto batch=test_value(KernelBatch::create(ctx));
  test_ok(record_q8_head_rescore(batch,{&weights,&scale,k,n,GgufType::Q8_0},input,shortlist,cap,logits,partials,n));
  test_ok(batch.prepare());test_ok(batch.run());
  for (uint32_t r=0;r<n;++r) {
    if (r%5==0 && r<=30) {
      const auto dot=test_value(q8_dot_row(std::span(raw).subspan(r*68,68),x));
      test_require(std::abs(logits.data<float>()[r]-2*std::tanh(dot/2))<2e-5,"Q8 selected-row dot or softcap");
    } else test_require(logits.data<float>()[r]==-INFINITY,"unselected q support is not masked");
  }
  auto invalid=test_value(KernelBatch::create(ctx));
  test_require(!record_q2_head_shortlist(ctx,invalid,input,0,shortlist),"empty shortlist accepted");
  test_require(!record_q8_head_rescore(invalid,{&weights,&scale,k,n,GgufType::Q8_0},input,shortlist,
      cap,input,partials,n),"rescore overwrote its activation input");
  test_ok(ctx.validation_status());
}
