#include "q2_head_select.hpp"
#include <algorithm>
#include <chrono>
#include <iomanip>
#include <iostream>
#include <numeric>

namespace zero {
[[nodiscard]] Status benchmark_selector() {
  constexpr uint32_t n=200058;
  ZERO_ASSIGN(ctx,VkDeviceContext::create(false));
  std::vector<float> scores(n);
  for (uint32_t i=0;i<n;++i) scores[i]=float((i*73)%100003)*0.0001f;
  std::vector<uint32_t> ids(n);std::iota(ids.begin(),ids.end(),0);
  std::partial_sort(ids.begin(),ids.begin()+64,ids.end(),[&](uint32_t a,uint32_t b) {
    return scores[a]!=scores[b]?scores[a]>scores[b]:a<b;
  });
  ZERO_ASSIGN(input,kernel_upload<float>(ctx,scores));
  ZERO_ASSIGN(output,kernel_buffer(ctx,64*8));
  ZERO_ASSIGN(batch,KernelBatch::create(ctx));
  ZERO_ASSIGN(scratch,record_q2_head_shortlist(ctx,batch,input,n,output));
  ZERO_CHECK(batch.prepare());ZERO_CHECK(batch.run());
  for (uint32_t i=0;i<64;++i)
    if (output.data<uint32_t>()[2*i]!=ids[i]) return failure("benchmark shortlist oracle mismatch",ErrorCode::validation);
  std::vector<double> gpu,wall;
  for (unsigned i=0;i<16;++i) {
    const auto started=std::chrono::steady_clock::now();ZERO_CHECK(batch.run());
    const double ms=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-started).count();
    ZERO_ASSIGN(t,batch.timings());
    if (i>=5) {gpu.push_back(t.total_ms);wall.push_back(ms);}
  }
  std::ranges::sort(gpu);std::ranges::sort(wall);
  uint32_t grf=0,slm=0;
  for (const auto& m:batch.measurements()) {grf=std::max(grf,m.diagnostics.registers);slm=std::max(slm,m.diagnostics.slm_bytes);}
  std::cout<<std::setprecision(9)<<"gpu_ms="<<gpu[gpu.size()/2]<<" wall_ms="<<wall[wall.size()/2]
      <<" grf="<<grf<<" slm="<<slm<<" warmups=5 samples=11 rows="<<n<<'\n';
  return ctx.validation_status();
}
}
int main() {
  const auto status=zero::benchmark_selector();
  if (!status) {std::cerr<<status.error().message<<'\n';return 1;}
}
