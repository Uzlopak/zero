// A new hc_down_decode against the shipped one: `check SHIPPED.bin NEW.bin [ROUNDS]`.
// - Bits: rows and norms on random inputs, with 256 and 260 rows. The shipped kernel runs on another input between the two,
//   so that partial sums left in local memory cannot pass for the new kernel's.
// - Time: dispatches of the two in turn, eight weight matrices taking turns, as each layer of the model has its own.
// Build from the root:
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/hc_down_decode/check.cpp -Wl,--start-group build/libqwen4_ze.a
//     build/libzero_ze.a build/libzero_core.a build/librapidyaml.a build/libsimdjson.a -Wl,--end-group -lze_loader -lpthread
//     -o build/hc_down_decode_check
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstring>
#include <random>
#include <string>
using namespace zero;

int main(int argc,char** argv) {
  test_require(argc>=3 && argc<=6,"check SHIPPED.bin NEW.bin [ROUNDS [TIMED_ROWS [one-gate-group]]]");
  constexpr size_t H=2048, K=4*H, N=260, RANK=256, W=8, GUARD=N+32;
  const size_t rounds=argc>=4?std::stoul(argv[3]):400;
  const uint32_t timed_rows=argc>=5?uint32_t(std::stoul(argv[4])):uint32_t(N);
  // NEW takes the four gate rows in one group, as the variants from before gate-row-groups do.
  const bool one_gate_group=argc==6 && std::string(argv[5])=="one-gate-group";
  auto ctx=test_value(ZeContext::create());
  auto& c=*ctx;
  auto load=[&](const std::string& file) {
    auto module=test_value(ZeModule::load(c,file));
    auto k=test_value(module.kernel("hc_down_decode"));
    return std::pair(std::move(module),std::move(k));
  };
  const auto shipped=load(argv[1]), fresh=load(argv[2]);
  auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); };
  auto put=[&](const ZeBuffer& b,const void* data,size_t bytes) { test_ok(c.copy(b.data<char>(),data,bytes)); };
  auto get=[&](const ZeBuffer& b,size_t floats) {
    std::vector<float> out(floats);
    test_ok(c.copy(out.data(),b.data<char>(),floats*4));
    return out;
  };
  const auto x=device(K*4), other=device(K*4), w=device(K*4), words=device(N*K), scales=device(N*256*2);
  const auto y_old=device(GUARD*4), y_new=device(GUARD*4), y_other=device(GUARD*4), n_old=device(32*4), n_new=device(32*4),
      n_other=device(32*4);
  auto add=[&](ZeBatch& to,const ZeKernel& kernel,const ZeBuffer& in,const ZeBuffer& weights,const ZeBuffer& factors,
               const ZeBuffer& y,const ZeBuffer& norms,uint32_t rows) {
    const bool row_groups=rows>RANK && !(one_gate_group && &kernel==&fresh.second);
    const uint32_t groups=row_groups?uint32_t(RANK/8+rows-RANK):(rows+7)/8;
    return to.add("hc_down_decode",kernel,{groups,1,1},{64,1,1},{in,w,weights,factors,y,norms,ZeArg::u32(H),
        ZeArg::u32(rows),ZeArg::u32(RANK),ZeArg::f32(0.25f),ZeArg::f32(1e-6f)});
  };

  std::mt19937 rng(11);
  std::normal_distribution<float> normal(0.f,1.f);
  size_t differ=0, norm_differ=0, past=0, runs=0;
  for (const uint32_t rows:{uint32_t(RANK),uint32_t(N)}) {
    auto batch=test_value(ZeBatch::create(c,3));
    test_ok(add(batch,shipped.second,x,words,scales,y_old,n_old,rows));
    test_ok(add(batch,shipped.second,other,words,scales,y_other,n_other,rows));
    test_ok(add(batch,fresh.second,x,words,scales,y_new,n_new,rows));
    test_ok(batch.prepare());
    for (size_t seed=0;seed<48;++seed) {
      // Magnitudes from far below one to far above, so that rows land on both sides of the SiLU's limits.
      const float size=std::ldexp(1.f,int(seed%8)*3-9);
      std::vector<float> xs(K), os(K), ws(K), guard(GUARD,7.f), nguard(32,7.f);
      for (auto& v:xs) v=normal(rng)*size;
      for (auto& v:os) v=normal(rng)*size*3.f;
      for (auto& v:ws) v=0.2f+std::abs(normal(rng));
      std::vector<uint32_t> q(N*K/4);
      for (auto& v:q) v=rng();
      std::vector<uint16_t> s(N*256);
      for (auto& v:s) v=uint16_t(0x1000+rng()%0x1800);
      put(x,xs.data(),K*4); put(other,os.data(),K*4); put(w,ws.data(),K*4);
      put(words,q.data(),N*K); put(scales,s.data(),N*256*2);
      for (const auto* b:{&y_old,&y_new}) put(*b,guard.data(),GUARD*4);
      for (const auto* b:{&n_old,&n_new}) put(*b,nguard.data(),32*4);
      for (size_t run=0;run<4;++run,++runs) {
        test_ok(batch.run());
        const auto got=get(y_new,GUARD), want=get(y_old,GUARD), ng=get(n_new,32), nw=get(n_old,32);
        for (size_t i=0;i<rows;++i)
          if (std::memcmp(&got[i],&want[i],4)!=0 && ++differ<=8)
            std::printf("rows %u seed %zu row %zu: %.9g, shipped %.9g\n",rows,seed,i,got[i],want[i]);
        for (size_t i=rows;i<GUARD;++i) past+=got[i]!=7.f;
        for (size_t i=0;i<4;++i) norm_differ+=std::memcmp(&ng[i],&nw[i],4)!=0;
        for (size_t i=4;i<32;++i) past+=ng[i]!=7.f;
      }
    }
  }
  std::printf("%zu runs: rows that differ %zu, norms that differ %zu, written past the end %zu\n",runs,differ,norm_differ,past);
  std::fflush(stdout);
  // A probe's results are wrong on purpose: it is timed all the same, and the exit code still says that they differ.
  const int wrong=differ || norm_differ || past;
  if (past || !rounds) return wrong;

  std::vector<ZeBuffer> more_words, more_scales;
  for (size_t i=0;i<W;++i) {
    more_words.push_back(device(N*K)); more_scales.push_back(device(N*256*2));
    test_ok(c.copy(more_words.back().data<char>(),words.data<char>(),N*K));
    test_ok(c.copy(more_scales.back().data<char>(),scales.data<char>(),N*256*2));
  }
  const ZeKernel* kernels[]={&shipped.second,&fresh.second,&shipped.second};
  const char* names[]={"shipped","new","shipped again"};
  // One list of many dispatches for each kind: a lone dispatch leaves the GPU idle, and its clock low, as the model does not.
  constexpr size_t LIST=64;
  std::vector<ZeBatch> batches;
  for (size_t kind=0;kind<3;++kind) {
    auto list=test_value(ZeBatch::create(c,LIST));
    for (size_t i=0;i<LIST;++i)
      test_ok(add(list,*kernels[kind],x,more_words[i%W],more_scales[i%W],y_new,n_new,timed_rows));
    test_ok(list.prepare());
    batches.push_back(std::move(list));
  }
  std::vector<double> times[3];
  for (size_t round=0;round<rounds;++round)
    for (size_t kind=0;kind<3;++kind) {
      // Each kind takes each place in the round equally often.
      const size_t which=(kind+round)%3;
      test_ok(batches[which].run(true));
      double sum=0;
      for (const double ms:test_value(batches[which].timings()).dispatch_ms) sum+=ms;
      times[which].push_back(sum*1e3/LIST);
    }
  for (size_t kind=0;kind<3;++kind) {
    std::ranges::sort(times[kind]);
    std::printf("%-14s median %6.2f us  (p10 %6.2f, p90 %6.2f)\n",names[kind],times[kind][rounds/2],times[kind][rounds/10],
                times[kind][rounds*9/10]);
  }
  return wrong;
}
