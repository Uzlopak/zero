// The grouped IQ4_XS expert product on int8 activations against the CPU, using the activations
// exactly as the GPU packed them, so only float accumulation order differs.
#include "qwen4_ze_kernel.hpp"
#include "qwen4_ze_test_support.hpp"
#include "ze_batch.hpp"

#include <algorithm>
#include <bit>

int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc==2,"usage: qwen4_ze_group_experts_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto pack=test_value(Qwen4ZeKernel::load(*context,argv[1],"q8_pack"));
  const auto group=test_value(Qwen4ZeKernel::load(*context,argv[1],"moe_group"));
  const auto product=test_value(Qwen4ZeKernel::load(*context,argv[1],"moe_iq4xs_xmx"));
  constexpr uint32_t experts=16, used=4, capacity=24, tokens=21, k=512, n=256, blocks=k/32;
  std::mt19937 rng(31);
  std::vector<uint32_t> routes(size_t(capacity)*2*used,0);
  for (uint32_t t=0;t<capacity;++t) {
    std::vector<uint32_t> ids(experts-1);
    for (uint32_t e=0;e<ids.size();++e) ids[e]=e+1;
    std::ranges::shuffle(ids,rng);
    // Every token takes expert 0, so one list spans several token tiles.
    for (uint32_t s=0;s<used;++s) routes[t*2*used+s]=s?ids[s]:0;
  }
  const auto weights=qwen4_test_blocks(rng,size_t(experts)*n*(k/256),136,{0},0.002f);
  const auto x=qwen4_test_noise(rng,size_t(capacity)*k,1.f);
  const auto xb=qwen4_test_upload(*context,x);
  const auto wb=qwen4_test_upload(*context,weights);
  const auto rb=qwen4_test_upload(*context,routes);
  const auto step=qwen4_test_upload(*context,std::vector<uint32_t>{0,tokens,0,0});
  auto packed=test_value(ZeBuffer::create(*context,size_t(capacity)*(blocks+k/4)*4));
  auto counts=test_value(ZeBuffer::create(*context,experts*4));
  auto order=test_value(ZeBuffer::create(*context,size_t(experts)*capacity*4));
  auto y=test_value(ZeBuffer::create(*context,size_t(capacity)*used*n*4));
  std::memset(y.mapped(),0,y.size());
  auto batch=test_value(ZeBatch::create(*context,3));
  test_ok(batch.add("q8_pack",pack.kernel,{(capacity*blocks+127)/128,1,1},{128,1,1},
      {xb,xb,packed,step,ZeArg::u32(capacity),ZeArg::u32(k),ZeArg::u32(1)}));
  test_ok(batch.add("moe_group",group.kernel,{experts/16,1,1},{16,1,1},
      {rb,counts,order,ZeArg::u32(tokens),ZeArg::u32(used),ZeArg::u32(capacity)}));
  test_ok(batch.add("moe_iq4xs_xmx",product.kernel,{(capacity+7)/8,(n+127)/128,experts},{64,1,1},
      {packed,wb,counts,order,y,ZeArg::u32(capacity),ZeArg::u32(k),ZeArg::u32(n),ZeArg::u32(used),
       ZeArg::u32(capacity)}));
  test_ok(batch.prepare());
  test_ok(batch.run());

  const uint32_t* words=packed.data<uint32_t>();
  const size_t row_bytes=test_value(qwen4_row_bytes(GgufType::IQ4_XS,k));
  std::vector<float> row(k), want(size_t(capacity)*used*n,0.f);
  for (uint32_t t=0;t<tokens;++t) {
    std::vector<double> a(k);
    for (uint32_t i=0;i<k;++i) {
      const auto byte=int8_t(words[capacity*blocks+t*(k/4)+i/4]>>(8*(i%4)));
      a[i]=double(std::bit_cast<float>(words[(i/32)*capacity+t]))*byte;
    }
    for (uint32_t s=0;s<used;++s) {
      const size_t expert=routes[t*2*used+s];
      for (uint32_t r=0;r<n;++r) {
        test_ok(qwen4_decode_row(GgufType::IQ4_XS,std::span(weights).subspan((expert*n+r)*row_bytes,row_bytes),row));
        double sum=0;
        for (uint32_t i=0;i<k;++i) sum+=a[i]*row[i];
        want[(size_t(t)*used+s)*n+r]=float(sum);
      }
    }
  }
  // Rows of tokens past the batch stay untouched.
  qwen4_test_close("grouped IQ4_XS experts",{y.data<float>(),want.size()},want);

  // Q4_K down: the input has one row per routed slot (token * used + slot).
  constexpr uint32_t slots=capacity*used;
  const auto down=test_value(Qwen4ZeKernel::load(*context,argv[1],"moe_q4k_xmx"));
  const auto dw=qwen4_test_blocks(rng,size_t(experts)*n*(k/256),144,{0,2},0.002f);
  const auto dx=qwen4_test_noise(rng,size_t(slots)*k,1.f);
  const auto dxb=qwen4_test_upload(*context,dx);
  const auto dwb=qwen4_test_upload(*context,dw);
  const auto dstep=qwen4_test_upload(*context,std::vector<uint32_t>{0,slots,0,0});
  auto dpacked=test_value(ZeBuffer::create(*context,size_t(slots)*(blocks+k/4)*4));
  std::memset(y.mapped(),0,y.size());
  auto second=test_value(ZeBatch::create(*context,2));
  test_ok(second.add("q8_pack",pack.kernel,{(slots*blocks+127)/128,1,1},{128,1,1},
      {dxb,dxb,dpacked,dstep,ZeArg::u32(slots),ZeArg::u32(k),ZeArg::u32(1)}));
  test_ok(second.add("moe_q4k_xmx",down.kernel,{(capacity+7)/8,(n+127)/128,experts},{64,1,1},
      {dpacked,dwb,counts,order,y,ZeArg::u32(slots),ZeArg::u32(k),ZeArg::u32(n),ZeArg::u32(capacity)}));
  test_ok(second.prepare());
  test_ok(second.run());
  words=dpacked.data<uint32_t>();
  const size_t down_bytes=test_value(qwen4_row_bytes(GgufType::Q4_K,k));
  std::ranges::fill(want,0.f);
  for (uint32_t id=0;id<tokens*used;++id) {
    std::vector<double> a(k);
    for (uint32_t i=0;i<k;++i) {
      const auto byte=int8_t(words[slots*blocks+id*(k/4)+i/4]>>(8*(i%4)));
      a[i]=double(std::bit_cast<float>(words[(i/32)*slots+id]))*byte;
    }
    const size_t expert=routes[(id/used)*2*used+id%used];
    for (uint32_t r=0;r<n;++r) {
      test_ok(qwen4_decode_row(GgufType::Q4_K,std::span(dw).subspan((expert*n+r)*down_bytes,down_bytes),row));
      double sum=0;
      for (uint32_t i=0;i<k;++i) sum+=a[i]*row[i];
      want[size_t(id)*n+r]=float(sum);
    }
  }
  qwen4_test_close("grouped Q4_K experts",{y.data<float>(),want.size()},want);
}
