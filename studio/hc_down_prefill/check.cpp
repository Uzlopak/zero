// A new hc_down_prefill against an older one: `check OLD.bin NEW.bin [ROUNDS [one]]`. OLD takes the four gate rows in one
// group ((rows + 15) / 16 groups in x). NEW takes them a group each (16 + rows - 256), as variants/gate-row-groups does;
// with `one` it takes OLD's count, for two kernels of the same layout.
// - Bits: rows, tiles and gates on random inputs, 8 to 120 tokens and one count not a multiple of 8, with 256 and 260 rows, into
//   y and tiled, the whole of both buffers compared, so that a write anywhere else shows too. OLD runs on another input between
//   the two, so that partial sums left in local memory cannot pass for NEW's.
// - Time: a list of 16 dispatches of each in turn, eight weight matrices taking turns. A lone dispatch leaves the GPU idle and its
//   clock low.
// Build from the root:
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/hc_down_prefill/check.cpp -Wl,--start-group build/libqwen4_ze.a
//     build/libzero_ze.a build/libzero_core.a build/librapidyaml.a build/libsimdjson.a -Wl,--end-group -lze_loader -lpthread
//     -o build/hc_down_prefill_check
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
  test_require(argc>=3 && argc<=5,"check OLD.bin NEW.bin [ROUNDS [one]]");
  constexpr size_t H=2048, K=4*H, N=260, RANK=256, M=128, W=8, LIST=16, GUARD=M*N+32;
  const size_t rounds=argc>=4?std::stoul(argv[3]):50;
  const bool one_group=argc==5 && std::string(argv[4])=="one";
  auto ctx=test_value(ZeContext::create());
  auto& c=*ctx;
  auto load=[&](const std::string& file) {
    auto module=test_value(ZeModule::load(c,file));
    auto k=test_value(module.kernel("hc_down_prefill"));
    return std::pair(std::move(module),std::move(k));
  };
  const auto older=load(argv[1]), fresh=load(argv[2]);
  auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); };
  auto put=[&](const ZeBuffer& b,const void* data,size_t bytes) { test_ok(c.copy(b.data<char>(),data,bytes)); };
  auto get=[&](const ZeBuffer& b) {
    std::vector<uint32_t> out(GUARD);
    test_ok(c.copy(out.data(),b.data<char>(),GUARD*4));
    return out;
  };
  const auto x=device(M*K*4), other=device(M*K*4), w=device(K*4), words=device(N*K), scales=device(N*256*2), norms=device(M*16);
  const auto y_old=device(GUARD*4), y_new=device(GUARD*4), t_old=device(GUARD*4), t_new=device(GUARD*4),
      y_other=device(GUARD*4), t_other=device(GUARD*4);
  auto add=[&](ZeBatch& to,bool is_new,const ZeBuffer& in,const ZeBuffer& factors,const ZeBuffer& weights,
               const ZeBuffer& weight_scales,const ZeBuffer& y,const ZeBuffer& out,uint32_t rows,uint32_t count,bool tiled) {
    const uint32_t groups=is_new && !one_group?uint32_t(RANK/16+rows-RANK):uint32_t((rows+15)/16);
    return to.add("hc_down_prefill",is_new?fresh.second:older.second,{groups,(count+7)/8,1},{128,1,1},
        {in,factors,weights,weight_scales,y,ZeArg::u32(count),out,ZeArg::u32(tiled),w});
  };

  std::mt19937 rng(11);
  std::normal_distribution<float> normal(0.f,1.f);
  size_t differ=0, runs=0;
  for (const uint32_t rows:{uint32_t(RANK),uint32_t(N)})
    for (const uint32_t count:{8u,13u,16u,24u,40u,64u,120u})
      for (const bool tiled:{false,true}) {
        auto batch=test_value(ZeBatch::create(c,3));
        test_ok(add(batch,false,x,norms,words,scales,y_old,t_old,rows,count,tiled));
        test_ok(add(batch,false,other,norms,words,scales,y_other,t_other,rows,count,tiled));
        test_ok(add(batch,true,x,norms,words,scales,y_new,t_new,rows,count,tiled));
        test_ok(batch.prepare());
        for (size_t seed=0;seed<4;++seed,++runs) {
          // Magnitudes from far below one to far above, so that rows land on both sides of the SiLU's limits.
          const float size=std::ldexp(1.f,int((runs+seed*3)%8)*3-9);
          std::vector<float> xs(size_t(count)*K), os(size_t(count)*K), ws(K), ns(M*4), guard(GUARD,7.f);
          for (auto& v:xs) v=normal(rng)*size;
          for (auto& v:os) v=normal(rng)*size*3.f;
          for (auto& v:ws) v=0.2f+std::abs(normal(rng));
          for (auto& v:ns) v=0.3f+std::abs(normal(rng))/size;
          std::vector<uint32_t> q(N*K/4);
          for (auto& v:q) v=rng();
          std::vector<uint16_t> s(N*256);
          for (auto& v:s) v=uint16_t(0x1000+rng()%0x1800);
          put(x,xs.data(),xs.size()*4); put(other,os.data(),os.size()*4); put(w,ws.data(),K*4); put(norms,ns.data(),M*16);
          put(words,q.data(),N*K); put(scales,s.data(),N*256*2);
          for (const auto* b:{&y_old,&y_new,&t_old,&t_new}) put(*b,guard.data(),GUARD*4);
          test_ok(batch.run());
          for (const auto& [got_buffer,want_buffer,name]:{std::tuple(&y_new,&y_old,"y"),std::tuple(&t_new,&t_old,"tiles")}) {
            const auto got=get(*got_buffer), want=get(*want_buffer);
            for (size_t i=0;i<GUARD;++i)
              if (got[i]!=want[i] && ++differ<=8)
                std::printf("rows %u count %u tiled %d seed %zu %s at %zu: %08x, old %08x\n",rows,count,int(tiled),seed,name,i,
                            got[i],want[i]);
          }
        }
      }
  std::printf("%zu runs: values that differ %zu\n",runs,differ);
  std::fflush(stdout);
  if (differ || !rounds) return differ!=0;

  std::vector<ZeBuffer> more_words, more_scales;
  for (size_t i=0;i<W;++i) {
    more_words.push_back(device(N*K)); more_scales.push_back(device(N*256*2));
    test_ok(c.copy(more_words.back().data<char>(),words.data<char>(),N*K));
    test_ok(c.copy(more_scales.back().data<char>(),scales.data<char>(),N*256*2));
  }
  for (const uint32_t rows:{uint32_t(N),uint32_t(RANK)})
    for (uint32_t count=8;count<M;count+=8) {
      std::vector<ZeBatch> lists;
      for (size_t kind=0;kind<3;++kind) {
        auto list=test_value(ZeBatch::create(c,LIST));
        for (size_t i=0;i<LIST;++i)
          test_ok(add(list,kind==1,x,norms,more_words[i%W],more_scales[i%W],y_new,t_new,rows,count,true));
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
      std::printf("rows %u count %3u: old %7.2f us, new %7.2f us, old again %7.2f us  (%.3fx)\n",rows,count,times[0][rounds/2],
                  times[1][rounds/2],times[2][rounds/2],times[0][rounds/2]/times[1][rounds/2]);
      std::fflush(stdout);
    }
  return 0;
}
