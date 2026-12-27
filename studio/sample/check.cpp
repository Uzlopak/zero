// Bit comparison of two `sample` kernels: the whole sampler runs with each, and state, partial and result are compared word
// for word. SHIPPED_DIR is the old kernel, build/studio/sample/shipped-waited-gathers (not build/ze, which holds the new
// one once it ships). Not part of the build (README.md).
// Usage: check SHIPPED_DIR VARIANT_DIR FIRST_SEED CASES [MAX_VOCAB]   random cases on inputs that noise does not reach:
//            ties, NaN, infinities, denormals, huge and tiny scores, every parameter edge, one to eight rows; compared
//            after every dispatch.
//        check SHIPPED_DIR VARIANT_DIR edges   inputs that hit exact equality: cutoff == cumulative mass, target == running
//            sum, residual == amount (tied and sparse logits, draws k/8, dyadic top-p, 1 to 61 chunks), all dispatches
//            in one batch.
// Run both: the random cases pass a kernel whose (lt) is (le).
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <iterator>
#include <string_view>
using namespace zero;
namespace {
constexpr uint32_t kChunk=4096, kBins=64;
float bits(uint32_t word) { return std::bit_cast<float>(word); }
uint32_t pick(std::mt19937& rng,std::initializer_list<uint32_t> values) { return values.begin()[rng()%values.size()]; }
float uniform(std::mt19937& rng) { return float(rng()>>8)*0x1p-24f; }

std::vector<float> scores(std::mt19937& rng,uint32_t kind,size_t count) {
  std::vector<float> v(count);
  const float base=float(int(rng()%41)-20);
  for (size_t i=0;i<count;++i) {
    const float noise=float(int(rng()%2001)-1000)/1000.f;
    switch (kind) {
      case 0: v[i]=10*noise; break;
      case 1: v[i]=base; break;                                            // all tied
      case 2: v[i]=float(int(rng()%5))*.5f; break;                          // many ties at every level
      case 3: v[i]=rng()%7==0 ? bits(pick(rng,{0x7fc00000u,0xffc00000u,0x7f800001u})) : 4*noise; break;   // NaN
      case 4: v[i]=rng()%9==0 ? bits(pick(rng,{0x7f800000u,0xff800000u})) : 4*noise; break;               // infinities
      case 5: v[i]=bits(0xff800000u); break;                                                              // all -inf
      case 6: v[i]=rng()%2 ? 3e38f*noise : 1.7e38f*noise; break;            // huge
      case 7: v[i]=bits((rng()%2000u) | (rng()%2 ? 0x80000000u : 0u)); break;                             // denormals
      case 8: v[i]=1e-7f*noise; break;                                     // |peak| under 2^-20
      case 9: v[i]=rng()%3==0 ? 0.f : rng()%2 ? -0.f : -1e-3f*std::abs(noise); break;                     // zeros
      case 10: v[i]=bits(uint32_t(rng())); break;                           // any bit pattern
      case 11: v[i]=base+noise*1e-4f; break;                                // close together
      case 12: v[i]=base-std::abs(noise)*200.f; break;                      // masses that run into denormals
      case 13: v[i]=bits((uint32_t(rng())&0x807fffffu) | ((rng()%255u)<<23)); break;                      // any exponent
      case 14: v[i]=base*1e6f+noise*3e6f; break;
      default: v[i]=rng()%64==0 ? base+8.f : base-std::abs(noise)*16.f; break;                            // a few peaks
    }
  }
  return v;
}
// The argmax as greedy would give it: the first largest, NaN never wins, -1 if all are NaN.
int32_t argmax(const float* x,uint32_t vocab) {
  int32_t best=-1;
  float peak=0;
  for (uint32_t i=0;i<vocab;++i)
    if (x[i]==x[i] && (best<0 || x[i]>peak)) { best=int32_t(i); peak=x[i]; }
  return best;
}

struct Side {
  ZeBuffer state, partial, result;
};
struct Totals {
  uint32_t cases=0, failed=0;
  uint64_t differing_words=0, dispatches=0, picks=0, nonzero_bins=0;
};
// One case with both kernels. `one_batch`: every dispatch in one recording, as the engine does it, compared at the end.
void run_case(ZeContext& c,const ZeKernel& shipped,const ZeKernel& variant,const std::vector<float>& logits,
    const std::vector<uint32_t>& params,const std::vector<uint32_t>& state,const std::vector<uint32_t>& fill,uint32_t vocab,
    uint32_t rows,bool one_batch,const std::string& label,Totals& totals) {
  const uint32_t chunks=(vocab-1)/kChunk+1;
  const auto x=qwen4_test_upload(c,logits);
  const auto p=qwen4_test_upload(c,params);
  Side side[2]{{qwen4_test_upload(c,state),qwen4_test_upload(c,fill),qwen4_test_upload(c,std::vector<uint32_t>(rows*4,0xabcdef01u))},
               {qwen4_test_upload(c,state),qwen4_test_upload(c,fill),qwen4_test_upload(c,std::vector<uint32_t>(rows*4,0xabcdef01u))}};
  std::vector<std::pair<uint32_t,uint32_t>> steps{{0,1}};
  for (int round=0;round<6;++round) { steps.push_back({1,chunks}); steps.push_back({2,1}); }
  steps.push_back({3,chunks}); steps.push_back({4,1}); steps.push_back({5,1});
  bool bad=false;
  const auto compare=[&](size_t at,const char* name,const ZeBuffer& a,const ZeBuffer& b) {
    const auto want=qwen4_test_read(c,a), got=qwen4_test_read(c,b);
    for (size_t i=0;i<want.size();++i) {
      if (want[i]==got[i]) continue;
      ++totals.differing_words;
      if (std::getenv("SAMPLE_CHECK_ALL"))
        std::printf("  %s[%zu] row %zu chunk %zu bin %zu: %g / %g\n",name,i,i/(chunks*kBins),(i/kBins)%chunks,i%kBins,
                    bits(want[i]),bits(got[i]));
      if (!bad && totals.failed<8)
        std::printf("%s vocab %u rows %u dispatch %zu: %s[%zu] shipped %08x variant %08x\n",label.c_str(),vocab,rows,at,
                    name,i,unsigned(want[i]),unsigned(got[i]));
      bad=true;
    }
  };
  const auto compare_all=[&](size_t at) {
    compare(at,"state",side[0].state,side[1].state);
    compare(at,"partial",side[0].partial,side[1].partial);
    compare(at,"result",side[0].result,side[1].result);
  };
  const auto record=[&](ZeBatch& batch,int k,uint32_t mode,uint32_t groups) {
    Side& s=side[k];
    test_ok(batch.add("sample",k ? variant : shipped,{groups,rows,1},{128,1,1},
        {x,s.state,s.partial,p,s.result,ZeArg::u32(vocab),ZeArg::u32(mode)}));
  };
  if (one_batch) {
    for (int k=0;k<2;++k) {
      auto batch=test_value(ZeBatch::create(c,16));
      for (const auto [mode,groups]:steps) record(batch,k,mode,groups);
      test_ok(batch.prepare());
      test_ok(batch.run());
    }
    totals.dispatches+=steps.size();
    compare_all(steps.size()-1);
  } else {
    for (size_t at=0;at<steps.size() && !bad;++at) {
      const auto [mode,groups]=steps[at];
      for (int k=0;k<2;++k) {
        auto batch=test_value(ZeBatch::create(c,1));
        record(batch,k,mode,groups);
        test_ok(batch.prepare());
        test_ok(batch.run());
      }
      ++totals.dispatches;
      compare_all(at);
      if (mode==1)
        for (uint32_t word:qwen4_test_read(c,side[0].partial)) totals.nonzero_bins+=word!=0;
    }
  }
  totals.picks+=rows;
  ++totals.cases;
  totals.failed+=bad;
}

void random_cases(ZeContext& c,const ZeKernel& shipped,const ZeKernel& variant,uint32_t first,uint32_t cases,
    uint32_t largest,Totals& totals) {
  for (uint32_t seed=first;seed<first+cases;++seed) {
    std::mt19937 rng(seed);
    uint32_t vocab=pick(rng,{1u,2u,7u,37u,127u,128u,129u,255u,1001u,4095u,4096u,4097u,8197u,10001u});
    if (seed%16==0) vocab=pick(rng,{248320u,248319u,65536u,40961u});
    vocab=std::min(vocab,largest);
    const uint32_t rows=1+rng()%8, chunks=(vocab-1)/kChunk+1;
    const uint32_t kind=seed%3==0 ? 0 : rng()%16;
    const auto logits=scores(rng,kind,size_t(rows)*vocab);
    std::vector<uint32_t> params(rows*4), state(rows*16);
    for (uint32_t r=0;r<rows;++r) {
      // inverse_fraction, top_p, draw, inverse_exponent
      float fraction=.5f+.5f*uniform(rng), top_p=rng()%4==0 ? 1.f : uniform(rng), draw=uniform(rng);
      int exponent=int(rng()%9)-3;
      switch (rng()%12) {
        case 0: exponent=int(rng()%2098)-1023; break;
        case 1: exponent=int(pick(rng,{uint32_t(-65),uint32_t(-64),100u,101u,127u,128u,uint32_t(-126),uint32_t(-150),
                                       uint32_t(-1023),1074u,30u,60u})); break;
        case 2: fraction=bits(pick(rng,{0x3f000000u,0x3f800000u,0x3e800000u,0x3fc00000u,0x3f7fffffu})); break;
        default: break;
      }
      if (rng()%8==0) top_p=bits(pick(rng,{0u,0x3f800000u,0x3f7fffffu,0x33800000u}));
      if (rng()%8==0) draw=bits(pick(rng,{0u,0x3f7fffffu}));
      params[r*4]=std::bit_cast<uint32_t>(fraction); params[r*4+1]=std::bit_cast<uint32_t>(top_p);
      params[r*4+2]=std::bit_cast<uint32_t>(draw); params[r*4+3]=uint32_t(exponent);
      // Sometimes any id or none instead of the argmax.
      int32_t best=argmax(&logits[size_t(r)*vocab],vocab);
      if (rng()%10==0) best=int32_t(rng()%vocab);
      if (rng()%40==0) best=-1;
      for (uint32_t i=0;i<16;++i) state[r*16+i]=uint32_t(rng());
      state[r*16]=uint32_t(best);
    }
    std::vector<uint32_t> fill(size_t(rows)*chunks*kBins);
    for (auto& word:fill) word=uint32_t(rng());
    char label[64];
    std::snprintf(label,sizeof label,"seed %u kind %u",seed,kind);
    run_case(c,shipped,variant,logits,params,state,fill,vocab,rows,false,label,totals);
  }
}

// Masses that are equal or whole multiples, so that the running sums meet the cutoff, the target and the residual exactly.
void edge_cases(ZeContext& c,const ZeKernel& shipped,const ZeKernel& variant,Totals& totals) {
  const float draws[]={0.f,.125f,.25f,.375f,.5f,.625f,.75f,.875f,0x1.fffffep-1f};
  const float tops[]={1.f,.5f,.25f,.125f,.75f};
  constexpr uint32_t combos=9*5;
  for (uint32_t vocab:{1u,8u,16u,129u,1024u,4096u,4097u,8192u,16384u,40960u,131072u,135168u,248320u})
  for (uint32_t pattern=0;pattern<6;++pattern)
  for (uint32_t first=0;first<combos;first+=8) {
    // 32 chunks and more: the first three patterns, sixteen draw and top-p pairs.
    if (vocab>40960u && !(pattern<3 && first<16)) continue;
    const uint32_t rows=8, chunks=(vocab-1)/kChunk+1;
    std::vector<float> logits(size_t(rows)*vocab);
    for (size_t i=0;i<logits.size();++i) {
      const uint32_t id=uint32_t(i%vocab);
      float v=0;
      switch (pattern) {
        case 0: v=3.f; break;                                        // all tied at the peak
        case 1: v=id%977==0 ? 3.f : -INFINITY; break;                 // sparse ties
        case 2: v=id>=vocab/2 ? 3.f : 1.f; break;                     // two levels
        case 3: v=id%2 ? 3.f : -1000.f; break;                        // half the ids have mass 0
        case 4: v=id+1==vocab ? 3.f : -INFINITY; break;               // only the last id
        default: v=id<vocab/2 ? 1.f : 3.f-float((id/64)%3); break;
      }
      logits[i]=v;
    }
    std::vector<uint32_t> params(rows*4), state(rows*16,0x5a5a5a5au);
    for (uint32_t r=0;r<rows;++r) {
      const uint32_t at=(first+r)%combos;
      params[r*4]=std::bit_cast<uint32_t>(1.f); params[r*4+1]=std::bit_cast<uint32_t>(tops[at%5]);
      params[r*4+2]=std::bit_cast<uint32_t>(draws[at%9]); params[r*4+3]=0;
      state[r*16]=uint32_t(argmax(&logits[size_t(r)*vocab],vocab));
    }
    const std::vector<uint32_t> fill(size_t(rows)*chunks*kBins,0x7fc00000u);
    char label[64];
    std::snprintf(label,sizeof label,"pattern %u first %u",pattern,first);
    run_case(c,shipped,variant,logits,params,state,fill,vocab,rows,true,label,totals);
  }
}

std::string file_bytes(const std::string& path) {
  std::ifstream in(path,std::ios::binary);
  test_require(bool(in),"cannot read "+path);
  return std::string(std::istreambuf_iterator<char>(in),std::istreambuf_iterator<char>());
}
}

int main(int argc,char** argv) {
  const bool edges=argc==4 && std::string_view(argv[3])=="edges";
  test_require(edges || argc==5 || argc==6,"usage: check SHIPPED_DIR VARIANT_DIR (edges | FIRST_SEED CASES [MAX_VOCAB])");
  test_require(file_bytes(std::string(argv[1])+"/sample.bin")!=file_bytes(std::string(argv[2])+"/sample.bin"),
      "both folders hold the same sample.bin: the kernel would be compared with itself");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const auto shipped=test_value(Qwen4ZeKernel::load(c,argv[1],"sample")), variant=test_value(Qwen4ZeKernel::load(c,argv[2],"sample"));
  Totals totals;
  if (edges) edge_cases(c,shipped.kernel,variant.kernel,totals);
  else
    random_cases(c,shipped.kernel,variant.kernel,uint32_t(std::strtoul(argv[3],nullptr,10)),
        uint32_t(std::strtoul(argv[4],nullptr,10)),argc==6 ? uint32_t(std::strtoul(argv[5],nullptr,10)) : 248320u,totals);
  std::printf("%u of %u cases differ (%llu words), %llu dispatches compared, %llu picks\n",totals.failed,totals.cases,
      static_cast<unsigned long long>(totals.differing_words),static_cast<unsigned long long>(totals.dispatches),
      static_cast<unsigned long long>(totals.picks));
  return totals.failed ? 1 : 0;
}
