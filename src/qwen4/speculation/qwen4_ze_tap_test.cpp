// tap_copy: the mixed rows of a window go to the tap ring at (position + token) % capacity, side by side with the
// other taps at their slots; everything else in the ring stays as it was.
#include "qwen4/ze/qwen4_ze_kernel.hpp"
#include "qwen4/ze/qwen4_ze_test_support.hpp"
#include "ze/ze_batch.hpp"

#include <cstring>

using namespace zero;
int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_tap_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto copy=test_value(Qwen4ZeKernel::load(*context,argv[1],"tap_copy"));
  constexpr uint32_t width=2048, capacity=8, taps=3, slot=1, m=5;
  std::mt19937 rng(11);
  const auto rows=qwen4_test_noise(rng,size_t(m)*width,2.f);
  const auto source=qwen4_test_upload(*context,rows);
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  // Starting at position 6 the window wraps: rows 6, 7, 0, 1, 2.
  for (const uint32_t start:{0u,6u,21u}) {
    auto ring=test_value(ZeBuffer::create(*context,size_t(capacity)*taps*width*4));
    auto where=test_value(ZeBuffer::create(*context,16));
    for (size_t i=0;i<ring.size()/4;++i) ring.data<float>()[i]=-7.f;
    where.data<uint32_t>()[0]=start;
    auto batch=test_value(ZeBatch::create(*context,1));
    test_ok(batch.add("tap_copy",copy.kernel,{width/128,m,1},{128,1,1},{source,ring,where,u(width),u(capacity),u(taps),u(slot)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    for (uint32_t row=0;row<capacity;++row)
      for (uint32_t tap=0;tap<taps;++tap)
        for (uint32_t c=0;c<width;++c) {
          const float got=ring.data<float>()[(size_t(row)*taps+tap)*width+c];
          const uint32_t token=(row+capacity-start%capacity)%capacity;
          const bool written=tap==slot && token<m;
          test_require(got==(written?rows[size_t(token)*width+c]:-7.f),
                       "start "+std::to_string(start)+" row "+std::to_string(row)+" tap "+std::to_string(tap));
        }
    // The position is read at run time: the same batch follows a new value.
    where.data<uint32_t>()[0]=start+3;
    test_ok(batch.run());
    const uint32_t row=(start+3)%capacity;
    test_require(ring.data<float>()[(size_t(row)*taps+slot)*width+5]==rows[5],"a new position is followed");
  }
}
