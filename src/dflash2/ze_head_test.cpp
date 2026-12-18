// The seven-row DFlash2 head must match independent single-token projections bit for bit.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <cstring>

using namespace zero;
int main(int argc, char** argv) {
  test_require(argc==2,"usage: dflash2_ze_head_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto wide=test_value(Qwen4ZeKernel::load(*context,argv[1],"dense_q6k_m8"));
  const auto scalar=test_value(Qwen4ZeKernel::load(*context,argv[1],"dense_q6k"));
  constexpr uint32_t k=768, n=200, blocks=k/256, rows=7;   // n is not a multiple of 16
  std::mt19937 rng(77);
  std::vector<uint8_t> weights(size_t(n)*blocks*212);
  for (auto& byte:weights) byte=uint8_t(rng());
  for (size_t block=0;block<size_t(n)*blocks;++block) {   // a small finite d, so the sums stay finite
    const uint16_t d=0x2800;
    std::memcpy(&weights[block*212+208],&d,2);
  }
  const auto x=qwen4_test_noise(rng,size_t(rows)*k,1.f);
  const auto x_b=qwen4_test_upload(*context,x);
  const auto w_b=qwen4_test_upload(*context,weights);
  auto one=test_value(ZeBuffer::create(*context,size_t(rows)*n*4));
  auto expected=test_value(ZeBuffer::create(*context,size_t(rows)*n*4));
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  auto batch=test_value(ZeBatch::create(*context,rows+1));
  test_ok(batch.add("m8",wide.kernel,{(n+15)/16,1,1},{128,1,1},{x_b,w_b,one,u(k),u(n),u(rows)}));
  for (uint32_t t=0;t<rows;++t)
    test_ok(batch.add("dense_q6k",scalar.kernel,{(n+15)/16,1,1},{128,1,1},
        {ZeArg(x_b,size_t(t)*k*4),w_b,ZeArg(expected,size_t(t)*n*4),u(k),u(n)}));
  test_ok(batch.prepare());
  test_ok(batch.run());
  test_require(std::memcmp(one.mapped(),expected.mapped(),size_t(rows)*n*4)==0,"head differs from scalar projections");
  // Fewer rows than the tile: the rest are untouched.
  auto few=test_value(ZeBuffer::create(*context,size_t(rows)*n*4));
  auto small=test_value(ZeBatch::create(*context,1));
  test_ok(small.add("m2",wide.kernel,{(n+15)/16,1,1},{128,1,1},{x_b,w_b,few,u(k),u(n),u(2)}));
  test_ok(small.prepare());
  test_ok(small.run());
  test_require(std::memcmp(few.mapped(),one.mapped(),size_t(2)*n*4)==0,"two rows equal the first two");
  for (size_t i=size_t(2)*n;i<size_t(rows)*n;++i) test_require(few.data<float>()[i]==0.f,"rows past m stay untouched");
}
