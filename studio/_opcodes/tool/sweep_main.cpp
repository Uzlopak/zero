// Every FP32 bit pattern through the math instructions, scored against double precision: the second operand of the
// two-operand forms is random bits, and a pass of special values in both follows.
// usage: ze_opcodes_sweep [--kernels DIR] [--variant NAME] [--step N]    (every N-th pattern; DIR: build/studio/_opcodes)
#include "sweep.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <cfloat>
#include <charconv>
#include <cstdio>
#include <iostream>
#include <limits>
#include <string_view>
#include <thread>

namespace zero::opcodes {
namespace {
constexpr size_t kChunk=size_t(1)<<22, kOut=kChunk/8*kSweepSlots*8;

uint32_t scramble(uint64_t v) {
  v=(v+0x9e3779b97f4a7c15ull)*0xbf58476d1ce4e5b9ull;
  v=(v^(v>>27))*0x94d049bb133111ebull;
  return uint32_t(v>>32);
}

struct Sweep {
  std::vector<float> x=std::vector<float>(kChunk), y=std::vector<float>(kChunk);
  ZeContext* ze=nullptr;
  ZeBuffer* a=nullptr;
  ZeBuffer* b=nullptr;
  ZeBuffer* c=nullptr;
  ZeBuffer* back=nullptr;
  ZeBatch* batch=nullptr;

  // Runs the kernel on x and y and scores the first `count` of them into the threads' scores.
  Status chunk(size_t count, std::vector<Score>& scores) {
    ZERO_CHECK(ze->copy(a->mapped(),x.data(),a->size()));
    ZERO_CHECK(ze->copy(b->mapped(),y.data(),b->size()));
    ZERO_CHECK(batch->run());
    ZERO_CHECK(ze->copy(back->mapped(),c->mapped(),back->size()));
    const std::span<const float> out(back->data<float>(),kOut);
    const size_t groups=(count+7)/8, share=(groups+scores.size()-1)/scores.size();
    std::vector<std::jthread> threads;
    for (size_t t=0;t<scores.size();++t) {
      const size_t from=std::min(t*share*8,count), to=std::min((t+1)*share*8,count);
      threads.emplace_back([&,t,from,to,out] { scores[t].add(x,y,out,from,to); });
    }
    return {};
  }
};

void print(const char* title, const Score& score, bool binary_only) {
  std::printf("\n%s\n%-11s %-13s %13s %11s %11s %11s %10s %s\n",title,"function","inputs","count","rounded %","not rounded","> 1 ulp",
              "max ulp","worst input; wrong kind (count, example)");
  const auto all=score.scored;
  for (size_t c=0;c<all.size();++c) {
    if (binary_only && !all[c].binary) continue;
    for (size_t k=0;k<kKinds;++k) {
      const Tally& t=score.tallies[c][k];
      if (!t.count) continue;
      std::printf("%-11s %-13s %13llu %11.6f %11llu %11llu %10.4g",all[c].name,kind_name(all[c],k),
                  static_cast<unsigned long long>(t.count),100.0*double(t.rounded)/double(t.count),
                  static_cast<unsigned long long>(t.count-t.rounded),
                  static_cast<unsigned long long>(t.over_one),t.worst);
      if (all[c].twin>=0) std::printf(" unlike slot %d: %llu;",all[c].twin,static_cast<unsigned long long>(t.differs));
      if (t.worst>0) { std::printf(" x=%08x",t.worst_x); if (all[c].binary) std::printf(" y=%08x",t.worst_y); std::printf(" got=%08x",t.worst_got); }
      if (all[c].periodic && t.off>0) std::printf("; off by %.3g at x=%08x",t.off,t.off_x);
      if (t.wrong) {
        std::printf("; %llu, x=%08x",static_cast<unsigned long long>(t.wrong),t.wrong_x);
        if (all[c].binary) std::printf(" y=%08x",t.wrong_y);
      }
      std::printf("\n");
    }
  }
  std::printf("invm(x,y) flagged %llu lanes, in %llu of them it wrote y/x\n",
              static_cast<unsigned long long>(score.flags),static_cast<unsigned long long>(score.flags_y_over_x));
}

Status run(int argc, char** argv) {
  std::string root="build/studio/_opcodes", variant="base";
  uint64_t step=1;
  for (int i=1;i<argc;i+=2) {
    const std::string_view name=argv[i];
    if (i+1==argc) return failure("missing value of "+std::string(name));
    const std::string_view value=argv[i+1];
    if (name=="--kernels") root=value;
    else if (name=="--variant") variant=value;
    else if (name=="--step") {
      const auto [end,error]=std::from_chars(value.data(),value.data()+value.size(),step);
      if (error!=std::errc{} || end!=value.data()+value.size() || !step) return failure("--step is a positive number");
    } else return failure("unknown option "+std::string(name));
  }
  ZERO_ASSIGN(ze,ZeContext::create());
  ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(*ze,root+"/math_sweep/"+variant,"opcodes_math_sweep"));
  ZERO_ASSIGN(a,ZeBuffer::create(*ze,kChunk*4,ZeMemory::device));
  ZERO_ASSIGN(b,ZeBuffer::create(*ze,kChunk*4,ZeMemory::device));
  ZERO_ASSIGN(c,ZeBuffer::create(*ze,kOut*4,ZeMemory::device));
  ZERO_ASSIGN(back,ZeBuffer::create(*ze,kOut*4));
  ZERO_ASSIGN(batch,ZeBatch::create(*ze,1));
  ZERO_CHECK(batch.add("sweep",kernel.kernel,{uint32_t(kChunk/8),1,1},{8,1,1},{a,b,c}));
  ZERO_CHECK(batch.prepare());
  Sweep sweep;
  sweep.ze=&*ze; sweep.a=&a; sweep.b=&b; sweep.c=&c; sweep.back=&back; sweep.batch=&batch;
  const size_t workers=std::max(1u,std::thread::hardware_concurrency());
  const auto scored=variant=="codes"?code_columns():columns();
  std::vector<Score> scores(workers,Score(scored));

  constexpr uint64_t kAll=uint64_t(1)<<32;
  uint64_t done=0;
  for (uint64_t base=0;base<kAll;base+=kChunk*step) {
    const size_t count=size_t(std::min<uint64_t>(kChunk,(kAll-base+step-1)/step));
    for (size_t i=0;i<kChunk;++i) {
      const uint64_t at=base+std::min(i,count-1)*step;
      sweep.x[i]=std::bit_cast<float>(uint32_t(at));
      sweep.y[i]=std::bit_cast<float>(scramble(at));
    }
    ZERO_CHECK(sweep.chunk(count,scores));
    done+=count;
    if (done%(kChunk*128)==0) std::fprintf(stderr,"%llu M\n",static_cast<unsigned long long>(done>>20));
  }
  Score total(scored);
  for (const auto& score:scores) total.merge(score);
  print("Every x (y random)",total,false);

  constexpr float inf=std::numeric_limits<float>::infinity(), nan=std::numeric_limits<float>::quiet_NaN();
  const std::array<float,22> specials={0.f,-0.f,inf,-inf,nan,FLT_MIN,-FLT_MIN,std::numeric_limits<float>::denorm_min(),
      -std::numeric_limits<float>::denorm_min(),1e-40f,FLT_MAX,-FLT_MAX,1.f,-1.f,2.f,-3.f,.5f,1e-30f,1e30f,7.f,1e-20f,1e20f};
  const size_t pairs=specials.size()*specials.size();
  for (size_t i=0;i<kChunk;++i) {
    sweep.x[i]=specials[i%pairs/specials.size()];
    sweep.y[i]=specials[i%specials.size()];
  }
  std::vector<Score> grid(workers,Score(scored));
  ZERO_CHECK(sweep.chunk(pairs,grid));
  Score special(scored);
  for (const auto& score:grid) special.merge(score);
  print("Special values in x and y",special,true);
  return {};
}
}
}

int main(int argc, char** argv) {
  const auto status=zero::opcodes::run(argc,argv);
  if (status) return 0;
  std::cerr<<"ze_opcodes_sweep: "<<status.error().message<<'\n';
  return 1;
}
