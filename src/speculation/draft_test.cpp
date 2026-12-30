// The Level Zero MTP block's kernels against the CPU reference operations: mtp_join_m, the block's input
// (the normed token embedding beside each normed residual stream).
#include "reference/ops.hpp"
#include "runner/kernel.hpp"
#include "core/test_support.hpp"
#include "ze/batch.hpp"

#include <cmath>
#include <cstring>
#include <random>

namespace {
using namespace zero;
void close(const std::string& what, std::span<const float> got, std::span<const float> want) {
  double largest=0, scale=0;
  for (size_t i=0;i<want.size();++i) {
    largest=std::max(largest,std::abs(double(got[i])-want[i]));
    scale=std::max(scale,std::abs(double(want[i])));
  }
  test_require(scale>0 && largest<=1e-5*scale,
      what+": differs by "+std::to_string(largest)+" at scale "+std::to_string(scale));
}
template<class T> ZeBuffer upload(ZeContext& context, const std::vector<T>& values) {
  auto buffer=test_value(ZeBuffer::create(context,values.size()*sizeof(T)));
  std::memcpy(buffer.mapped(),values.data(),values.size()*sizeof(T));
  return buffer;
}
}
int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_draft_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto join=test_value(Qwen4ZeKernel::load(*context,argv[1],"mtp_join_m"));
  std::mt19937 rng(23);
  const auto noise=[&](size_t n, float scale) {
    std::vector<float> v(n);
    for (float& x:v) x=scale*float(int(rng()%2001)-1000)/1000.f;
    return v;
  };
  constexpr uint32_t width=2048, streams=4;
  constexpr float epsilon=1e-6f;
  // The residual streams at different magnitudes: one norm over all of them, as the block was trained, keeps
  // their ratios, and a norm per stream would not.
  auto h=noise(size_t(streams)*width,1.f);
  for (uint32_t s=0;s<streams;++s)
    for (uint32_t i=0;i<width;++i) h[size_t(s)*width+i]*=float(1+3*s);
  const auto e=noise(width,0.05f), enorm=noise(width,1.5f), hnorm=noise(size_t(streams)*width,1.5f);
  const auto e_b=upload(*context,e), h_b=upload(*context,h), enorm_b=upload(*context,enorm),
      hnorm_b=upload(*context,hnorm), joined=upload(*context,std::vector<float>(2*size_t(streams)*width));
  auto batch=test_value(ZeBatch::create(*context,1));
  test_ok(batch.add("mtp_join_m",join.kernel,{streams,1,1},{128,1,1},
      {e_b,h_b,enorm_b,hnorm_b,joined,ZeArg::u32(width),ZeArg::f32(epsilon)}));
  test_ok(batch.prepare());
  test_ok(batch.run());

  std::vector<float> e_n=e, h_n=h;
  test_ok(qwen4_stream_norm(e_n,enorm,1,epsilon));
  test_ok(qwen4_stream_norm(h_n,hnorm,1,epsilon));
  for (uint32_t s=0;s<streams;++s) {
    const float* got=joined.data<float>()+2*size_t(s)*width;
    test_require(std::memcmp(got,joined.data<float>(),width*sizeof(float))==0,
                 "EH projection needs the same embedding bits in every stream");
    const std::string at=" of stream "+std::to_string(s);
    close("normed embedding"+at,{got,width},e_n);
    close("normed residual"+at,{got+width,width},std::span(h_n).subspan(size_t(s)*width,width));
  }
}
