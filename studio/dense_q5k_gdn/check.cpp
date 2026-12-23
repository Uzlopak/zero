// dense_q5k_gdn as a decoded token runs it: 30 layers, each with its own 17.3 MB of Q5_K weights, so nothing is served from
// a cache. Compares each kernel folder with the first bit for bit, then times all of them interleaved, beside read_bw reading
// the same weights (the memory limit). Not part of the build; README.md says how to run it.
// Usage: check READ_BW_DIR SHIPPED_DIR [VARIANT_DIR ...]
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <stdfloat>
using namespace zero;
int main(int argc,char** argv) {
  test_require(argc>=3,"usage: check READ_BW_DIR SHIPPED_DIR [VARIANT_DIR ...]");
  auto context=test_value(ZeContext::create()); auto& c=*context;
  const auto read=test_value(Qwen4ZeKernel::load(c,argv[1],"read_bw"));
  std::vector<Qwen4ZeKernel> kernels;
  for (int i=2;i<argc;++i) kernels.push_back(test_value(Qwen4ZeKernel::load(c,argv[i],"dense_q5k_gdn")));
  constexpr uint32_t layers=30, rows=12288, rates=64, k=2048;
  constexpr size_t weight_bytes=size_t(rows)*1408;
  std::mt19937 rng(3);
  const auto device=[&](const void* data,size_t bytes) {
    auto b=test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); test_ok(c.copy(b.data<char>(),data,bytes)); return b; };
  // Random bits everywhere but in the scales, which stay finite and near the model's size.
  const auto halves=[&](std::vector<uint32_t>& words,size_t word,float size) {
    const std::float16_t v[2]{std::float16_t(size*float(1+rng()%3)),std::float16_t(size*float(rng()%9))};
    std::memcpy(&words[word],v,4); };
  struct Layer { ZeBuffer x,weights,words,scales; };
  std::vector<Layer> net;
  for (uint32_t l=0;l<layers;++l) {
    std::vector<uint32_t> w(weight_bytes/4), q(rates*k/4), s(rates*k/32/2);
    for (auto& v:w) v=rng();
    for (auto& v:q) v=rng();
    for (size_t at=0;at<w.size();at+=44) halves(w,at,2e-5f);
    for (size_t at=0;at<s.size();++at) halves(s,at,2e-4f);
    const auto x=qwen4_test_noise(rng,k,1.f);
    net.push_back({device(x.data(),k*4),device(w.data(),weight_bytes),device(q.data(),q.size()*4),device(s.data(),s.size()*4)});
  }
  const std::vector<float> fill(rows+64,-777.f);
  const size_t n=kernels.size();
  std::vector<ZeBuffer> y,r;
  std::vector<ZeBatch> batches;
  for (size_t i=0;i<n;++i) { y.push_back(qwen4_test_upload(c,fill)); r.push_back(qwen4_test_upload(c,fill)); }
  const auto add=[&](ZeBatch& b,size_t i,const Layer& l) {
    test_ok(b.add("q5",kernels[i].kernel,{(rows+rates)/8,1,1},{64,1,1},{l.x,l.weights,y[i],l.words,l.scales,r[i]})); };
  uint32_t checked=0;
  for (uint32_t round=0;round<3;++round)
    for (const auto& l:net) {
      auto b=test_value(ZeBatch::create(c,uint32_t(n)));
      for (size_t i=0;i<n;++i) add(b,i,l);
      test_ok(b.prepare()); test_ok(b.run());
      for (size_t i=0;i<n;++i) {
        const auto *yi=y[i].data<float>(), *ri=r[i].data<float>();
        if (std::memcmp(yi,y[0].data<float>(),fill.size()*4) || std::memcmp(ri,r[0].data<float>(),fill.size()*4) ||
            yi[rows]!=-777.f || ri[rates]!=-777.f || !std::isfinite(yi[7]) || yi[7]==-777.f) {
          std::printf("%s: DIFFERENT\n",argv[i+2]); return 1; }
      }
      ++checked;
    }
  std::printf("%u layers: identical bits\n",checked);
  auto sink=qwen4_test_upload(c,std::vector<float>(512*128));
  for (size_t i=0;i<=n;++i) {
    batches.push_back(test_value(ZeBatch::create(c,layers)));
    for (const auto& l:net)
      if (i<n) add(batches.back(),i,l); else
        test_ok(batches.back().add("read",read.kernel,{512,1,1},{128,1,1},{l.weights,sink,ZeArg::u32(weight_bytes/16)}));
    test_ok(batches.back().prepare());
  }
  constexpr int reps=60;
  std::vector<std::vector<double>> ms(n+1);
  for (int rep=0;rep<reps;++rep)
    for (size_t j=0;j<=n;++j) { const size_t i=(j+size_t(rep))%(n+1); test_ok(batches[i].run(true)); ms[i].push_back(test_value(batches[i].timings()).total_ms); }
  for (size_t i=0;i<=n;++i) {
    auto& v=ms[i]; std::ranges::sort(v);
    std::printf("%-46s %.3f ms (quartiles %.3f-%.3f), %.1f GB/s, speed %.3f\n",i<n?argv[i+2]:"read_bw",v[reps/2],v[reps/4],v[reps*3/4],
                double(layers)*double(weight_bytes)/v[reps/2]/1e6,ms[0].size()?ms[0][reps/2]/v[reps/2]:0.);
  }
}
