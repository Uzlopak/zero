// check MERGED_DIR OLD_DIR ROUNDS [BASE_DIR]: hc_up_mix_32 against the kernels before it,
// hc_up_mix_batch16 and hc_up_mix_short (now hc_up_mix_16) with
// packed = 0, hc_up_mix_gdn with packed = 1; 2048 channels and 256 rank rows.
// Every byte of the outputs is compared, then each pair is timed over 40 layers that each have their own weights
// (ROUNDS 0: bits only). BASE_DIR: an earlier build of hc_up_mix_32, compared and timed like the three.
// A kernel with a twelfth argument gets the live count through it. FLEX=1 runs as the engine's one recording for
// any count does: `m` says 1,024 and the group counts follow the live count. The old kernels then give the bits to
// match at the live count rounded up to eight, and only rows below that are compared. SWAP=1: probes/grid-swap.
// SPLIT=1: variants/split-streams*. FLIP=1: `packed` inverted, must fail. Timing only: ONLY=<pair> and SIZE=<tokens>
// pick one, WARM=1 gives every layer the same weights, Z=2 doubles the groups, BLOCKS=<n> runs n channel blocks.
// Build from the root:
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/hc_up_mix_32/check.cpp -Wl,--start-group build/libqwen4_ze.a
//     build/libzero_ze.a build/libzero_core.a build/librapidyaml.a build/libsimdjson.a -Wl,--end-group -lze_loader -lpthread
//     -o build/unify/hc_up_mix_32_check
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <random>
#include <string>
#include <vector>
using namespace zero;

namespace {
constexpr uint32_t kWidth=2048, kRank=256, kStreams=4, kRow=212, kLayers=40, kMost=1024;
ZeBuffer device(ZeContext& c,size_t bytes) { return test_value(ZeBuffer::create(c,bytes,ZeMemory::device)); }
void upload(ZeContext& c,const ZeBuffer& b,const void* data,size_t bytes) { test_ok(c.copy(b.data<char>(),data,bytes)); }
std::vector<uint8_t> read(ZeContext& c,const ZeBuffer& b) {
  std::vector<uint8_t> v(b.size());
  test_ok(c.copy(v.data(),b.data<char>(),v.size()));
  return v;
}
enum class Kind { merged, batch16, brief, gdn, before };
}

int main(int argc,char** argv) {
  test_require(argc==4 || argc==5,"check MERGED_DIR OLD_DIR ROUNDS [BASE_DIR]");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const int rounds=std::atoi(argv[3]);
  const bool flex=std::getenv("FLEX")!=nullptr, swap=std::getenv("SWAP")!=nullptr, flip=std::getenv("FLIP")!=nullptr;
  const auto merged=test_value(Qwen4ZeKernel::load(c,argv[1],"hc_up_mix_32"));
  const auto batch16=test_value(Qwen4ZeKernel::load(c,argv[2],"hc_up_mix_batch16"));
  const auto brief=test_value(Qwen4ZeKernel::load(c,argv[2],"hc_up_mix_short"));
  const auto gdn=test_value(Qwen4ZeKernel::load(c,argv[2],"hc_up_mix_gdn"));
  // An earlier hc_up_mix_32, to measure a change against; else the merged one again.
  const auto before=test_value(Qwen4ZeKernel::load(c,argc==5?argv[4]:argv[1],"hc_up_mix_32"));
  std::mt19937 rng(5);
  const auto unit=[&]{ return float(int(rng()%2001)-1000)/1000.f; };
  const auto u=[](uint32_t v){ return ZeArg::u32(v); };
  const size_t weight_bytes=size_t(kStreams)*kWidth*kRow, norm_bytes=size_t(kStreams)*kWidth*4,
               output_bytes=size_t(kMost+8)*kWidth*4;
  const auto x=device(c,size_t(kMost+8)*kRank*4+1024), weights=device(c,kLayers*weight_bytes),
       residual=device(c,size_t(kMost+8)*kStreams*kWidth*4), w=device(c,kLayers*norm_bytes),
       norms=device(c,size_t(kMost+8)*16), out=device(c,output_bytes), low=device(c,output_bytes),
       count=device(c,1<<16);
  { std::vector<uint16_t> v(weights.size()/2);
    for (auto& h:v) h=uint16_t(0x2000+rng()%0x1800);
    upload(c,weights,v.data(),weights.size()); }
  const auto floats=[&](const ZeBuffer& b,float scale) {
    std::vector<float> v(b.size()/4);
    for (auto& f:v) f=unit()*scale;
    upload(c,b,v.data(),b.size());
  };
  floats(x,.05f); floats(residual,1.f); floats(w,1.f); floats(norms,1.f);

  // `live` rows in a recording that says `m`; the group counts follow `live`.
  const auto add=[&](ZeBatch& b,Kind kind,bool packed,uint32_t live,uint32_t m,uint32_t l) {
    if (std::getenv("WARM")) l=0;  // Every dispatch reads one layer's weights, which then stay cached.
    const ZeArg weight(weights,l*weight_bytes), norm(w,l*norm_bytes);
    if (kind==Kind::brief)
      return b.add("short",brief.kernel,{(live+15)/16,kWidth/32,1},{128,1,1},
          {x,weight,residual,norm,norms,out,u(m),u(kWidth),u(kRank)});
    if (kind==Kind::batch16)
      return b.add("batch16",batch16.kernel,{(live+31)/32,kWidth/64,1},{64,1,1},
          {x,weight,residual,norm,norms,out,u(m),u(kWidth),u(kRank)});
    if (kind==Kind::gdn)
      return b.add("gdn",gdn.kernel,{(live+31)/32,kWidth/64,1},{64,1,1},
          {x,weight,residual,norm,norms,out,low,u(m),u(kWidth),u(kRank)});
    const auto& kernel=kind==Kind::before?before.kernel:merged.kernel;
    const bool swapped=swap && kind==Kind::merged;
    // Z=2 runs every group twice: the same output, twice the threads and twice the work.
    const uint32_t twice=std::getenv("Z") && kind==Kind::merged?2:1;
    // SPLIT=1: the merged kernel takes 32 channels a group (variants/split-streams).
    const uint32_t channels=std::getenv("SPLIT") && kind==Kind::merged?32:64;
    // BLOCKS=<n>: only the first n channel blocks, for timing a few groups on an idle machine.
    const uint32_t blocks=std::getenv("BLOCKS") && kind==Kind::merged?uint32_t(std::atoi(std::getenv("BLOCKS"))):kWidth/channels;
    const std::array<uint32_t,3> grid{swapped?kWidth/64:(live+31)/32,swapped?(live+31)/32:blocks,twice};
    const auto p=u(uint32_t(packed) ^ uint32_t(flip && kind==Kind::merged));
    if (kernel.info().argument_count==12)
      return b.add("merged",kernel,grid,{64,1,1},
          {x,weight,residual,norm,norms,out,low,u(m),u(kWidth),u(kRank),p,count});
    return b.add("merged",kernel,grid,{64,1,1},{x,weight,residual,norm,norms,out,low,u(m),u(kWidth),u(kRank),p});
  };
  const auto set_count=[&](uint32_t live) { upload(c,count,&live,sizeof live); };
  const auto run=[&](Kind kind,bool packed,uint32_t live,uint32_t m) {
    const std::vector<uint8_t> clear(output_bytes,0x5a);
    upload(c,out,clear.data(),clear.size()); upload(c,low,clear.data(),clear.size());
    set_count(live);
    auto batch=test_value(ZeBatch::create(c,1));
    test_ok(add(batch,kind,packed,live,m,3));
    test_ok(batch.prepare()); test_ok(batch.run());
    auto bytes=read(c,out);
    const auto rest=read(c,low);
    bytes.insert(bytes.end(),rest.begin(),rest.end());
    return bytes;
  };

  struct Pair { Kind old; bool packed; const char* name; };
  const Pair pairs[]={{Kind::batch16,false,"batch16"},{Kind::brief,false,"short"},{Kind::gdn,true,"gdn"},
                      {Kind::before,false,"before"},{Kind::before,true,"before-p"}};
  const char* size=std::getenv("SIZE");  // SIZE=16: time that piece length only, no bit cases.
  size_t failures=0, cases=0;
  for (const Pair& pair:pairs) {
    if (size || (flex && pair.old==Kind::before)) continue;  // Reused, `before` writes whole groups of 32.
    for (const uint32_t live:{1u,8u,9u,13u,16u,17u,24u,31u,32u,33u,40u,48u,49u,56u,63u,64u,65u,80u,128u,1000u,1008u,1016u,1024u}) {
      const uint32_t due=flex?(live+7)&~7u:live;
      const auto want=run(pair.old,pair.packed,due,due), got=run(Kind::merged,pair.packed,live,flex?kMost:live);
      // Reused, whole groups of 32 rows are written; rows past the due ones are scratch. Unpacked, `low` stays clear.
      const size_t rows_due=flex?size_t(due)*kWidth*(pair.packed?2:4):output_bytes;
      size_t wrong=0, written=0;
      for (size_t i=0;i<want.size();++i) {
        const bool counts=i<output_bytes?i<rows_due:!pair.packed || i-output_bytes<rows_due;
        if (!counts) continue;
        wrong+=got[i]!=want[i]; written+=want[i]!=0x5a;
      }
      ++cases;
      if (wrong || !written) {
        ++failures;
        std::printf("%s live %u WRONG (%zu bytes differ, %zu written)\n",pair.name,live,wrong,written);
      }
    }
  }
  std::printf("%zu cases, %zu failed\n",cases,failures);
  std::fflush(stdout);
  if (failures || !rounds) return failures!=0;

  for (const Pair& pair:pairs)
    for (const uint32_t live:{16u,24u,32u,40u,48u,64u,72u,80u,96u,112u,128u,208u,256u,512u,1008u,1024u}) {
      if (std::getenv("ONLY") && std::strcmp(std::getenv("ONLY"),pair.name)) break;
      if (size && uint32_t(std::atoi(size))!=live) continue;
      set_count(live);
      auto old_batch=test_value(ZeBatch::create(c,kLayers)), new_batch=test_value(ZeBatch::create(c,kLayers));
      for (uint32_t l=0;l<kLayers;++l) {
        test_ok(add(old_batch,pair.old,pair.packed,live,flex?kMost:live,l));
        test_ok(add(new_batch,Kind::merged,pair.packed,live,flex?kMost:live,l));
      }
      test_ok(old_batch.prepare()); test_ok(new_batch.prepare());
      // STAMPS=1: probes/thread-stamps wrote {start, end, sr0, group y} per thread behind the live count, the
      // last dispatch of the list on top. One line a thread, in timestamp ticks after the first start.
      if (std::getenv("STAMPS")) {
        for (int r=0;r<rounds;++r) test_ok(new_batch.run());
        const uint32_t blocks=std::getenv("BLOCKS")?uint32_t(std::atoi(std::getenv("BLOCKS"))):kWidth/64;
        const auto bytes=read(c,count);
        std::vector<uint32_t> v(bytes.size()/4);
        std::memcpy(v.data(),bytes.data(),v.size()*4);
        const uint32_t threads=blocks*8;
        uint32_t first=v[16];
        for (uint32_t t=0;t<threads;++t) if (int32_t(v[16+4*t]-first)<0) first=v[16+4*t];
        for (uint32_t t=0;t<threads;++t)
          std::printf("stamp %u start %u end %u sr0 %08x group %u\n",t,v[16+4*t]-first,v[17+4*t]-first,v[18+4*t],v[19+4*t]);
        continue;
      }
      std::vector<double> a,b;
      for (int r=0;r<rounds+3;++r)
        for (int q=0;q<2;++q) {
          const int j=(q+r)&1;
          ZeBatch& batch=j?new_batch:old_batch;
          test_ok(batch.run(true));
          const auto t=test_value(batch.timings());
          if (r>=3) (j?b:a).push_back(t.total_ms*1000/kLayers);
        }
      std::ranges::sort(a); std::ranges::sort(b);
      std::printf("%-8s m %4u: us a layer: old %7.2f, merged %7.2f, speed %.3f\n",pair.name,live,a[a.size()/2],
                  b[b.size()/2],a[a.size()/2]/b[b.size()/2]);
      std::fflush(stdout);
    }
  return 0;
}
