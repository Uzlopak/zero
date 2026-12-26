// Runs opcodes_timing and its variant wide with one thread (latency) and with every thread of the GPU (throughput an EU),
// several times, and prints the median run of each instruction in EU clocks.
// usage: ze_opcodes_timing [--kernels DIR] [--runs N] [--raw]    (DIR: build/studio/_opcodes; --raw: every loop)
#include "timing.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <charconv>
#include <cstdio>
#include <iostream>
#include <string_view>
#include <vector>

namespace zero::opcodes {
namespace {
// Arc 140T: 8 Xe cores of 16 EUs of 8 threads. A group of 128 threads fills one core, so the barrier before every loop
// has all threads of an EU on the same instruction.
constexpr uint32_t kGroupThreads=128, kGroups=8, kThreadsPerEu=8;

struct Shape {
  const char* name;
  uint32_t groups, threads, sharing;
};

struct Run {
  std::vector<uint32_t> ticks;
  double ms=0;
};

Result<Run> run(ZeContext& ze, const ZeKernel& kernel, const Shape& shape, const ZeBuffer& a, const ZeBuffer& b,
                const ZeBuffer& c, ZeBuffer& back) {
  const size_t words=size_t(shape.groups)*shape.threads*kThreadWords;
  std::vector<uint32_t> zero(c.size()/4,0);
  ZERO_CHECK(ze.copy(c.mapped(),zero.data(),c.size()));
  ZERO_ASSIGN(batch,ZeBatch::create(ze,1));
  ZERO_CHECK(batch.add("timing",kernel,{shape.groups,1,1},{shape.threads*8,1,1},{a,b,c}));
  ZERO_CHECK(batch.prepare());
  ZERO_CHECK(batch.run(true));
  ZERO_ASSIGN(times,batch.timings());
  ZERO_CHECK(ze.copy(back.mapped(),c.mapped(),c.size()));
  const uint32_t* out=back.data<uint32_t>();
  Run result{std::vector<uint32_t>(out,out+words),times.total_ms};
  // Every slot takes clocks, so a zero is a thread that did not write where expected.
  for (size_t at=0;at<words;at+=kThreadWords)
    for (size_t slot=0;slot<kSlots;++slot)
      if (!result.ticks[at+slot]) return failure("thread "+std::to_string(at/kThreadWords)+" left slot "+std::to_string(slot)+" empty");
  return result;
}

struct Spread { double median=0, low=0, high=0; };
Spread spread(std::vector<double> values) {
  std::sort(values.begin(),values.end());
  return {values[values.size()/2],values.front(),values.back()};
}

Status timing(int argc, char** argv) {
  std::string root="build/studio/_opcodes";
  uint32_t runs=5;
  bool raw=false;
  for (int i=1;i<argc;i+=2) {
    if (std::string_view(argv[i])=="--raw") { raw=true; --i; continue; }
    const std::string_view name=argv[i];
    if (i+1==argc) return failure("missing value of "+std::string(name));
    const std::string_view value=argv[i+1];
    if (name=="--kernels") root=value;
    else if (name=="--runs") {
      const auto [end,error]=std::from_chars(value.data(),value.data()+value.size(),runs);
      if (error!=std::errc{} || end!=value.data()+value.size() || !runs) return failure("--runs is a positive number");
    } else return failure("unknown option "+std::string(name));
  }
  ZERO_ASSIGN(ze,ZeContext::create());
  ZERO_ASSIGN(narrow,Qwen4ZeKernel::load(*ze,root+"/timing/base","opcodes_timing"));
  ZERO_ASSIGN(wide,Qwen4ZeKernel::load(*ze,root+"/timing/wide","opcodes_timing"));
  const size_t bytes=size_t(kGroups)*kGroupThreads*kThreadWords*4;
  ZERO_ASSIGN(a,ZeBuffer::create(*ze,128,ZeMemory::device));
  ZERO_ASSIGN(b,ZeBuffer::create(*ze,128,ZeMemory::device));
  ZERO_ASSIGN(c,ZeBuffer::create(*ze,bytes,ZeMemory::device));
  ZERO_ASSIGN(back,ZeBuffer::create(*ze,bytes));

  const Shape shapes[]={{"one thread",1,1,1},{"all threads",kGroups,kGroupThreads,kThreadsPerEu}};
  // clocks[shape][slot][run]
  std::vector<std::vector<std::vector<double>>> all(2,std::vector<std::vector<double>>(kSlots));
  for (uint32_t r=0;r<runs;++r)
    for (size_t s=0;s<2;++s) {
      ZERO_ASSIGN(one,run(*ze,narrow.kernel,shapes[s],a,b,c,back));
      ZERO_ASSIGN(twice,run(*ze,wide.kernel,shapes[s],a,b,c,back));
      if (raw && r+1==runs) {
        std::printf("\n%s: clocks a turn of the median thread (lowest - highest thread), 8 and 16 instructions\n",shapes[s].name);
        for (size_t slot=0;slot<kSlots;++slot) {
          std::printf("slot %2zu",slot);
          for (const Run* each:{&one,&twice}) {
            std::vector<double> turns;
            for (size_t at=0;at<each->ticks.size();at+=kThreadWords) turns.push_back(double(each->ticks[at+slot])/kIterations);
            const Spread found=spread(turns);
            std::printf("   %8.2f (%8.2f - %8.2f)",found.median,found.low,found.high);
          }
          std::printf("\n");
        }
      }
      for (size_t slot=1;slot<kSlots;++slot) {
        ZERO_ASSIGN(value,clocks(one.ticks,twice.ticks,slot,shapes[s].sharing));
        all[s][slot].push_back(value);
      }
      // One thread runs the loops one after another, so their clocks over the GPU time is the clock of tm0.
      if (s==0) {
        double ticks=0;
        for (size_t slot=0;slot<kSlots;++slot) ticks+=one.ticks[slot];
        std::printf("run %u: one thread %.0f MHz of tm0 over %.1f ms",r,ticks/one.ms/1e3,one.ms);
      } else {
        // Were all threads running at once, the dispatch would take about as long as one thread's loops together.
        std::vector<double> sums, empty;
        for (size_t at=0;at<one.ticks.size();at+=kThreadWords) {
          double sum=0;
          for (size_t slot=0;slot<kSlots;++slot) sum+=one.ticks[at+slot];
          sums.push_back(sum);
          empty.push_back(double(one.ticks[at])/kIterations);
        }
        std::printf("; all threads %.1f ms, a thread's loops %.1f Mclk, its empty loop %.1f clk a turn\n",one.ms,
                    spread(sums).median/1e6,spread(empty).median);
      }
    }

  std::printf("\nclocks an instruction of 8 lanes, median of %u runs (lowest - highest)\n",runs);
  std::printf("%-15s %24s %24s %24s\n","instruction","latency, one thread","apart, one thread","apart, per EU, at most");
  const auto names=timed_ops();
  for (size_t op=0;op<kTimedOps;++op) {
    const Spread cells[]={spread(all[0][1+kTimedOps+op]),spread(all[0][1+op]),spread(all[1][1+op])};
    std::printf("%-15.*s",int(names[op].size()),names[op].data());
    for (const Spread& cell:cells) std::printf(" %7.2f (%6.2f - %6.2f)",cell.median,cell.low,cell.high);
    std::printf("\n");
  }
  return {};
}
}
}

int main(int argc, char** argv) {
  if (const auto status=zero::opcodes::timing(argc,argv); !status) {
    std::cerr<<"ze_opcodes_timing: "<<status.error().message<<'\n';
    return 1;
  }
  return 0;
}
