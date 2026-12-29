// A new hc_down_verify against an older one: `check OLD.bin NEW.bin [ROUNDS [row-groups]]`. OLD takes the four gate rows in one
// group ((rows + 15) / 16 groups), NEW a group each (16 + rows - 256), as variants/gate-row-groups does. With `row-groups`, OLD
// takes NEW's count: for two kernels of that layout.
// - Bits: rows and norms on random inputs, 1 to 8 tokens, with 256 and 260 rows. OLD runs on another input between the two,
//   so that partial sums left in local memory cannot pass for NEW's.
// - Time: a list of 64 dispatches of each in turn, eight weight matrices taking turns. A lone dispatch leaves the GPU idle
//   and its clock low.
// Build from the root:
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/hc_down_verify/check.cpp -Wl,--start-group build/libqwen4_ze.a
//     build/libzero_ze.a build/libzero_core.a build/librapidyaml.a build/libsimdjson.a -Wl,--end-group -lze_loader -lpthread
//     -o build/hc_down_verify_check
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <random>
#include <string>
#include <vector>
using namespace zero;

int main(int argc,char** argv) {
  test_require(argc>=3 && argc<=5,"check OLD.bin NEW.bin [ROUNDS [row-groups]]");
  constexpr size_t H=2048, K=4*H, N=260, RANK=256, M=8, W=8, LIST=64, GUARD=M*N+32, NORMS=M*4+32;
  const size_t rounds=argc>=4?std::stoul(argv[3]):100;
  const bool both_row_groups=argc==5 && std::string(argv[4])=="row-groups";
  auto ctx=test_value(ZeContext::create());
  auto& c=*ctx;
  auto load=[&](const std::string& file) {
    auto module=test_value(ZeModule::load(c,file));
    auto k=test_value(module.kernel("hc_down_verify"));
    return std::pair(std::move(module),std::move(k));
  };
  const auto older=load(argv[1]), fresh=load(argv[2]);
  auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); };
  auto put=[&](const ZeBuffer& b,const void* data,size_t bytes) { test_ok(c.copy(b.data<char>(),data,bytes)); };
  auto get=[&](const ZeBuffer& b,size_t floats) {
    std::vector<float> out(floats);
    test_ok(c.copy(out.data(),b.data<char>(),floats*4));
    return out;
  };
  const auto x=device(M*K*4), other=device(M*K*4), w=device(K*4), words=device(N*K), scales=device(N*256*2);
  const auto y_old=device(GUARD*4), y_new=device(GUARD*4), y_other=device(GUARD*4), n_old=device(NORMS*4),
      n_new=device(NORMS*4), n_other=device(NORMS*4);
  auto add=[&](ZeBatch& to,bool is_new,const ZeBuffer& in,const ZeBuffer& weights,const ZeBuffer& factors,
               const ZeBuffer& y,const ZeBuffer& norms,uint32_t rows,uint32_t m) {
    const uint32_t groups=is_new || both_row_groups?uint32_t(RANK/16+rows-RANK):uint32_t((rows+15)/16);
    return to.add("hc_down_verify",is_new?fresh.second:older.second,{groups,1,1},{128,1,1},{in,w,weights,factors,y,norms,
        ZeArg::u32(H),ZeArg::u32(rows),ZeArg::u32(RANK),ZeArg::f32(0.25f),ZeArg::f32(1e-6f),ZeArg::u32(m)});
  };

  std::mt19937 rng(11);
  std::normal_distribution<float> normal(0.f,1.f);
  size_t differ=0, norm_differ=0, past=0, runs=0;
  for (const uint32_t rows:{uint32_t(RANK),uint32_t(N)})
    for (uint32_t m=1;m<=M;++m) {
      auto batch=test_value(ZeBatch::create(c,3));
      test_ok(add(batch,false,x,words,scales,y_old,n_old,rows,m));
      test_ok(add(batch,false,other,words,scales,y_other,n_other,rows,m));
      test_ok(add(batch,true,x,words,scales,y_new,n_new,rows,m));
      test_ok(batch.prepare());
      for (size_t seed=0;seed<12;++seed,++runs) {
        // Magnitudes from far below one to far above, so that rows land on both sides of the SiLU's limits.
        const float size=std::ldexp(1.f,int(seed%8)*3-9);
        std::vector<float> xs(M*K), os(M*K), ws(K), guard(GUARD,7.f), nguard(NORMS,7.f);
        for (auto& v:xs) v=normal(rng)*size;
        for (auto& v:os) v=normal(rng)*size*3.f;
        for (auto& v:ws) v=0.2f+std::abs(normal(rng));
        std::vector<uint32_t> q(N*K/4);
        for (auto& v:q) v=rng();
        std::vector<uint16_t> s(N*256);
        for (auto& v:s) v=uint16_t(0x1000+rng()%0x1800);
        put(x,xs.data(),M*K*4); put(other,os.data(),M*K*4); put(w,ws.data(),K*4);
        put(words,q.data(),N*K); put(scales,s.data(),N*256*2);
        for (const auto* b:{&y_old,&y_new}) put(*b,guard.data(),GUARD*4);
        for (const auto* b:{&n_old,&n_new}) put(*b,nguard.data(),NORMS*4);
        test_ok(batch.run());
        const auto got=get(y_new,GUARD), want=get(y_old,GUARD), ng=get(n_new,NORMS), nw=get(n_old,NORMS);
        for (size_t i=0;i<size_t(m)*rows;++i)
          if (std::memcmp(&got[i],&want[i],4)!=0 && ++differ<=8)
            std::printf("rows %u m %u seed %zu at %zu: %.9g, old %.9g\n",rows,m,seed,i,got[i],want[i]);
        for (size_t i=size_t(m)*rows;i<GUARD;++i) past+=got[i]!=7.f;
        for (size_t i=0;i<size_t(m)*4;++i) norm_differ+=std::memcmp(&ng[i],&nw[i],4)!=0;
        for (size_t i=size_t(m)*4;i<NORMS;++i) past+=ng[i]!=7.f;
      }
    }
  std::printf("%zu runs: rows that differ %zu, norms that differ %zu, written past the end %zu\n",runs,differ,norm_differ,past);
  std::fflush(stdout);
  const int wrong=differ || norm_differ || past;
  // Wrong bits are timed all the same, for the probes; the exit code says so.
  if (!rounds) return wrong;

  std::vector<ZeBuffer> more_words, more_scales;
  for (size_t i=0;i<W;++i) {
    more_words.push_back(device(N*K)); more_scales.push_back(device(N*256*2));
    test_ok(c.copy(more_words.back().data<char>(),words.data<char>(),N*K));
    test_ok(c.copy(more_scales.back().data<char>(),scales.data<char>(),N*256*2));
  }
  for (const uint32_t rows:{uint32_t(N),uint32_t(RANK)})
    for (const uint32_t m:{1u,2u,4u,8u}) {
      std::vector<ZeBatch> lists;
      for (size_t kind=0;kind<3;++kind) {
        auto list=test_value(ZeBatch::create(c,LIST));
        for (size_t i=0;i<LIST;++i)
          test_ok(add(list,kind==1,x,more_words[i%W],more_scales[i%W],y_new,n_new,rows,m));
        test_ok(list.prepare());
        lists.push_back(std::move(list));
      }
      std::vector<double> times[3];
      for (size_t round=0;round<rounds;++round)
        for (size_t kind=0;kind<3;++kind) {
          const size_t which=(kind+round)%3;
          test_ok(lists[which].run(true));
          double sum=0;
          for (const double ms:test_value(lists[which].timings()).dispatch_ms) sum+=ms;
          times[which].push_back(sum*1e3/LIST);
        }
      for (auto& t:times) std::ranges::sort(t);
      std::printf("rows %u m %u: old %6.2f us, new %6.2f us, old again %6.2f us  (%.3fx)\n",rows,m,times[0][rounds/2],
                  times[1][rounds/2],times[2][rounds/2],times[0][rounds/2]/times[1][rounds/2]);
    }
  return wrong;
}
