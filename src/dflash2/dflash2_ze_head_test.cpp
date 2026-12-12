// dense_q6k_m8 (the drafter's head over 7 rows in one pass over the matrix) against dense_q6k_m run in the passes it
// replaces (4 rows, then 3): every row's result must be the same bits, since each row's sum runs in the same order.
#include "qwen4/ze/qwen4_ze_kernel.hpp"
#include "qwen4/ze/qwen4_ze_test_support.hpp"
#include "ze/ze_batch.hpp"

#include <cstring>

using namespace zero;
int main(int argc, char** argv) {
  test_require(argc==2,"usage: dflash2_ze_head_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto wide=test_value(Qwen4ZeKernel::load(*context,argv[1],"dense_q6k_m8"));
  const auto narrow=test_value(Qwen4ZeKernel::load(*context,argv[1],"dense_q6k_m"));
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
  auto one=test_value(ZeBuffer::create(*context,size_t(rows)*n*4)), two=test_value(ZeBuffer::create(*context,size_t(rows)*n*4));
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  auto batch=test_value(ZeBatch::create(*context,4));
  test_ok(batch.add("m8",wide.kernel,{(n+15)/16,1,1},{128,1,1},{x_b,w_b,one,u(k),u(n),u(rows)}));
  test_ok(batch.add("m4",narrow.kernel,{(n+15)/16,1,1},{128,1,1},{x_b,w_b,two,u(k),u(n),u(4)}));
  test_ok(batch.add("m3",narrow.kernel,{(n+15)/16,1,1},{128,1,1},
      {ZeArg(x_b,size_t(4)*k*4),w_b,ZeArg(two,size_t(4)*n*4),u(k),u(n),u(3)}));
  test_ok(batch.prepare());
  test_ok(batch.run());
  test_require(std::memcmp(one.mapped(),two.mapped(),size_t(rows)*n*4)==0,"the one-pass head equals the two passes, bit for bit");
  // Fewer rows than the tile: the rest are untouched.
  auto few=test_value(ZeBuffer::create(*context,size_t(rows)*n*4));
  auto small=test_value(ZeBatch::create(*context,1));
  test_ok(small.add("m2",wide.kernel,{(n+15)/16,1,1},{128,1,1},{x_b,w_b,few,u(k),u(n),u(2)}));
  test_ok(small.prepare());
  test_ok(small.run());
  test_require(std::memcmp(few.mapped(),one.mapped(),size_t(2)*n*4)==0,"two rows equal the first two");
  for (size_t i=size_t(2)*n;i<size_t(rows)*n;++i) test_require(few.data<float>()[i]==0.f,"rows past m stay untouched");
}
