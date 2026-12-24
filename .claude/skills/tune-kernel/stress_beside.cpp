// Build: like repeat.cpp.
// stress_beside KERNEL_DIR KERNEL M ROUNDS [alone]: dense_q5k_gdn_verify or dense_q5k_m8 at the engine's shape, 12,288 rows of 2,048, 30 dispatches a round;
// bits against the first round. Two small projections run beside each dispatch, without a barrier. With "alone" they are left out, and a missing wait hides.
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <random>
#include <vector>
using namespace zero;
int main(int argc,char** v) {
  if (argc<5) return 2;
  constexpr uint32_t k=2048,n=12288,split=8192; const uint32_t m=uint32_t(std::atoi(v[3])); const int rounds=std::atoi(v[4]); constexpr size_t layers=30;
  auto c=test_value(ZeContext::create()); auto kernel=test_value(Qwen4ZeKernel::load(*c,v[1],v[2]));
  const auto device=[&](size_t b) { auto x=test_value(ZeBuffer::create(*c,b,ZeMemory::device)); test_ok(c->fill_zero(x.mapped(),b)); return x; };
  std::mt19937 rng(5); const size_t bytes=size_t(n)*(k/256)*176;
  std::vector<ZeBuffer> w; for (size_t l=0;l<layers;++l) { std::vector<uint8_t> raw(bytes),out(bytes); for (auto& b:raw) b=uint8_t(rng());
    for (size_t b=0;b<bytes;b+=176) { const _Float16 d=0.0002f,dm=0.002f; std::memcpy(&raw[b],&d,2); std::memcpy(&raw[b+2],&dm,2); }
    if (!std::strcmp(v[2],"dense_q5k_m8")) out=raw; else test_ok(qwen4_ze_interleave_q5k(raw,n,k,out)); w.push_back(device(bytes)); test_ok(c->copy(w.back().mapped(),out.data(),bytes)); }
  std::vector<float> x(size_t(m)*k); std::normal_distribution<float> g; for (auto& a:x) a=g(rng); const auto xb=device(x.size()*4); test_ok(c->copy(xb.mapped(),x.data(),x.size()*4));
  const bool beside=argc<6 || std::strcmp(v[5],"alone"); auto q8=test_value(Qwen4ZeKernel::load(*c,v[1],"dense_proj_q8_m8"));
  // Bytes in any order will do for the two small projections beside it.
  std::vector<uint8_t> qb(size_t(64)*k); for (auto& b:qb) b=uint8_t(rng()); const auto words=device(qb.size()); test_ok(c->copy(words.mapped(),qb.data(),qb.size()));
  std::vector<_Float16> qs(size_t(64)*k/16,_Float16(0.001f)); const auto scales=device(qs.size()*4); test_ok(c->copy(scales.mapped(),qs.data(),qs.size()*2));
  const auto beta=device(size_t(m)*64*4), alpha=device(size_t(m)*64*4);
  std::vector<ZeBuffer> y; auto batch=test_value(ZeBatch::create(*c,layers*3));
  for (size_t l=0;l<layers;++l) { y.push_back(device(size_t(m)*n*4));
    if (beside) for (int half=0;half<2;++half) test_ok(batch.add("q8",q8.kernel,{4,1,1},{128,1,1},{xb,ZeArg(words,size_t(half)*32*k),ZeArg(scales,size_t(half)*32*k/8),half?alpha:beta,ZeArg::u32(k),ZeArg::u32(32),ZeArg::u32(m)},false));
    test_ok(batch.add(v[2],kernel.kernel,{n/16,1,1},{128,1,1},{xb,w[l],ZeArg(y[l]),ZeArg(y[l],size_t(m)*split*4),ZeArg::u32(k),ZeArg::u32(n),ZeArg::u32(split),ZeArg::u32(m)})); }
  test_ok(batch.prepare()); std::vector<std::vector<float>> first(layers); std::vector<float> now(size_t(m)*n); int bad=0;
  for (int r=0;r<rounds;++r) { test_ok(batch.run());
    for (size_t l=0;l<layers;++l) { test_ok(c->copy(now.data(),y[l].mapped(),now.size()*4)); if (!r) { first[l]=now; continue; }
      if (!std::memcmp(now.data(),first[l].data(),now.size()*4)) continue;
      ++bad; std::printf("round %d layer %zu:",r,l); int shown=0; size_t count=0;
      for (size_t i=0;i<now.size();++i) if (std::memcmp(&now[i],&first[l][i],4)) { ++count; if (shown++<18) { const bool z=i>=size_t(m)*split; const size_t j=z?i-size_t(m)*split:i, s=z?n-split:split; std::printf(" [t%zu row %zu] %.5g->%.5g",j/s,j%s+(z?split:0),double(first[l][i]),double(now[i])); } }
      std::printf(" (%zu values)\n",count); std::fflush(stdout); } }
  std::printf("%s m=%u: %d of %zu dispatches differ\n",v[2],m,bad,size_t(rounds-1)*layers);
}
