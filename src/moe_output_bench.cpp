#include "non_moe_gpu.hpp"
#include "specialization_ids.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <iostream>
#include <numeric>

namespace zero {
namespace {
[[nodiscard]] Status measure(VkDeviceContext& ctx,uint32_t rows) {
  constexpr uint32_t h=2304,top=8,taps=4,frames=16,repeats=48,guard=17;
  const std::array<uint32_t,4> tiles{32,1,2,4};
  std::vector<float> p(size_t(rows)*top*h),w(h*taps),r(size_t(rows)*h),history(frames*h+guard,1234.f);
  for (size_t i=0;i<p.size();++i) p[i]=float(int((i*17)%53)-26)*0.00637f;
  for (size_t i=0;i<w.size();++i) w[i]=float(int((i*11)%31)-15)*0.00473f;
  for (size_t i=0;i<r.size();++i) r[i]=float(int((i*7)%47)-23)*0.0083f;
  for (size_t i=0;i<frames*h;++i) history[i]=float(int((i*13)%41)-20)*0.0071f;
  ZERO_ASSIGN(partials,kernel_upload<float>(ctx,p));ZERO_ASSIGN(weights,kernel_upload<float>(ctx,w));
  ZERO_ASSIGN(residual,kernel_upload<float>(ctx,r));
  constexpr uint32_t past=200;
  ZERO_ASSIGN(step,kernel_upload<uint32_t>(ctx,std::array{past,rows,0u,0u}));
  std::vector<Buffer> state,output;
  std::vector<KernelBatch> batches;
  state.reserve(tiles.size());output.reserve(tiles.size());batches.reserve(tiles.size());
  for (const uint32_t tile:tiles) {
    ZERO_ASSIGN(s,kernel_upload<float>(ctx,history));state.push_back(std::move(s));
    ZERO_ASSIGN(o,kernel_upload<float>(ctx,std::vector<float>(rows*h+guard,1234.f)));output.push_back(std::move(o));
    ZERO_ASSIGN(b,KernelBatch::create(ctx));batches.push_back(std::move(b));
    for (uint32_t j=0;j<repeats;++j)
      ZERO_CHECK(batches.back().add("MoE finish","fused_moe_output",
          {rows,h,taps,frames,tile<<INKLING_MOE_OUTPUT_TOKEN_SHIFT},{h/128,(rows+tile-1)/tile,1},
          {{1,weights},{4,state.back(),true},{5,partials},{6,residual},{7,output.back(),true},{10,step}}));
    ZERO_CHECK(batches.back().prepare());ZERO_CHECK(batches.back().run());
    const auto& d=batches.back().measurements().front().diagnostics;
    if (!d.registers || d.registers>64 || d.spills || d.fills) return failure("finish benchmark resource gate");
    std::cout<<"resources rows="<<rows<<" tile="<<tile<<" grf="<<d.registers<<" slm="<<d.slm_bytes
        <<" spills="<<d.spills<<" fills="<<d.fills<<'\n';
  }
  // Independent scalar oracle for every output, old history and both guards.
  const auto sum=[&](uint32_t token,uint32_t c) {
    float v=0;for (uint32_t e=0;e<top;++e) v+=p[(size_t(token)*top+e)*h+c];return v;
  };
  auto next=history;
  std::vector<float> expected(size_t(rows)*h);
  for (uint32_t token=0;token<rows;++token) for (uint32_t c=0;c<h;++c) {
    float v=0;
    for (uint32_t tap=0;tap<taps;++tap) {
      const int t=int(token)+int(tap)-int(taps-1);
      const float x=t>=0?sum(uint32_t(t),c):history[((past-uint32_t(-t))%frames)*h+c];
      v=std::fma(x,w[c*taps+tap],v);
    }
    expected[token*h+c]=(sum(token,c)+v)*(1.f/std::sqrt(float(taps+1)))+r[token*h+c];
    next[((past+token)%frames)*h+c]=sum(token,c);
  }
  for (size_t arm=0;arm<tiles.size();++arm) {
    for (size_t i=0;i<expected.size();++i)
      if (!std::isfinite(output[arm].data<float>()[i]) || std::abs(output[arm].data<float>()[i]-expected[i])>2e-6f)
        return failure("finish benchmark independent output mismatch",ErrorCode::validation);
    for (size_t i=expected.size();i<expected.size()+guard;++i)
      if (output[arm].data<float>()[i]!=1234.f) return failure("finish output guard changed");
    for (size_t i=0;i<next.size();++i)
      if (state[arm].data<float>()[i]!=next[i]) return failure("finish history or guard changed");
  }
  std::array<std::vector<double>,4> samples;
  for (uint32_t round=0;round<29;++round) for (size_t j=0;j<tiles.size();++j) {
    const size_t arm=round%2?tiles.size()-1-j:j;
    ZERO_CHECK(batches[arm].run());ZERO_ASSIGN(t,batches[arm].timings());
    if (!(t.total_ms>0) || !std::isfinite(t.total_ms)) return failure("invalid finish timing");
    if (round>=5) {
      const double us=t.total_ms*1000/repeats;
      samples[arm].push_back(us);
      std::cout<<"sample rows="<<rows<<" round="<<round-5<<" order="<<j<<" tile="<<tiles[arm]<<" us="<<us<<'\n';
    }
  }
  const auto control_samples=samples[0];
  for (size_t arm=0;arm<tiles.size();++arm) {
    std::vector<double> ratios;
    for (size_t j=0;j<samples[arm].size();++j) ratios.push_back(samples[arm][j]/control_samples[j]);
    std::ranges::sort(samples[arm]);std::ranges::sort(ratios);
    std::cout<<"rows="<<rows<<" tile="<<tiles[arm]<<" median_us="<<samples[arm][12]
        <<" ratio="<<ratios[12]<<" ratio_q1="<<ratios[6]<<" ratio_q3="<<ratios[18]
        <<" samples=24 repeats=48 warmup_rounds=5 scope=warm_serial_dispatches\n";
  }
  return ctx.validation_status();
}
}
}
int main() {
  auto ctx=zero::VkDeviceContext::create(false);
  if (!ctx) {std::cerr<<ctx.error().message<<'\n';return 1;}
  for (const uint32_t rows:{4u,8u}) {
    const auto result=zero::measure(*ctx,rows);
    if (!result) {std::cerr<<result.error().message<<'\n';return 1;}
  }
}
