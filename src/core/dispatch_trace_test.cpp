#include "core/dispatch_trace.hpp"
#include "core/test_support.hpp"

#include <array>
#include <thread>

namespace {
using namespace zero;

size_t at(const std::string& graph, std::string_view text) {
  const size_t found=graph.find(text);
  test_require(found!=std::string::npos,std::string(text));
  return found;
}

void graph() {
  DispatchTrace trace;
  test_require(DispatchTrace::current()==&trace,"the newest recorder");
  // Two dispatches run side by side (the first is not waited for), then one waits for both.
  const std::array<DispatchInfo,4> dispatches{{{"embed_q5k","embed",true},{"moe_top","layer 0",false},
      {"moe_sum","layer 0",true},{"norm \"x\"","head",true}}};
  const std::array<uint64_t,4> weights{4'000'000,0,0,0};
  const std::array<double,4> first{1.0,2.0,3.0,94.0}, second{3.0,2.0,3.0,92.0};
  int batch=0;
  trace.add(&batch,dispatches,first,weights);
  trace.add(&batch,dispatches,second,weights);
  const auto text=trace.mermaid("decode",5,0.5);
  const auto costs=trace.costs();
  test_require(costs.size()==4 && costs.at("embed_q5k").ms==4 &&
      costs.at("embed_q5k").weight_bytes==8'000'000,"dispatch totals across replays");
  at(trace.mermaid("asr",42,0.5,"frames"),"asr: 42 frames, 0.500 s wall, 0.200 s GPU");
  test_require(text.starts_with("flowchart TD\n"),"a flowchart");
  // The legend gives the rule the tags follow.
  at(text,"70% of that or more (all counted traffic where there are counters, else weight_bw)");
  at(text,"else COMPUTE-BOUND: compute or xmx of 70% or more");
  at(text,"else LATENCY/LAUNCH-BOUND: gap no shorter than the run");
  at(text,"decode: 5 tokens, 0.500 s wall, 0.200 s GPU");
  at(text,"subgraph b0[\"batch 0: 2 submissions\"]");
  at(text,"subgraph b0s1[\"layer 0\"]");
  // Times are per run; the share is of all GPU time.
  at(text,"b0d0[\"embed_q5k<br/>2.000 ms x 2 (2.0%, 4.0 MB)<br/>min/max=1.000/3.000 ms<br/>weight_bw=3%\"]:::hot");
  at(text,"b0d1[\"moe_top<br/>2.000 ms x 2 (2.0%)\"]:::hot");
  at(text,"norm #quot;x#quot;");
  at(text,"b0d0 --> b0d1\n");
  at(text,"b0d0 --> b0d2\n");
  at(text,"b0d1 --> b0d3\n");
  at(text,"b0d2 --> b0d3\n");
  test_require(text.find("b0d1 --> b0d2")==std::string::npos,"side by side dispatches are not chained");
}

// A launch configuration adds the shape and resource lines; what is unknown reads N/A.
void launches() {
  DispatchTrace trace;
  const DispatchLaunch known{{1024,1,1},{256,1,1},16384,128,16,75.0,false};
  const DispatchLaunch indirect{{4,1,1},{16,1,1},1536,0,0,-1,true};
  const DispatchLaunch small{{2,3,4},{8,1,1},512,256,8,0.4,false};
  const std::array<DispatchInfo,4> dispatches{{{"a","",true,known},{"b","",true,indirect},{"c","",true,small},
      {"host","",true}}};
  const std::array<uint64_t,4> weights{17'300'000,0,0,0};
  const std::array<double,4> ms{1.0,1.0,1.0,0.0};
  int batch=0;
  trace.add(&batch,dispatches,ms,weights);
  const auto text=trace.mermaid("decode",1,0.1);
  at(text,"b0d0[\"a<br/>1.000 ms x 1 (33.3%, 17.3 MB)<br/>weight_bw=25%<br/>grid=(1024,1,1) block=(256,1,1) threads=16384<br/>"
     "smem=16KB | regs=128 | sg=16 | occ=75%\"]:::hot");
  at(text,"b0d1[\"b<br/>1.000 ms x 1 (33.3%)<br/>grid=N/A block=(16,1,1)<br/>smem=1.5KB | regs=N/A | sg=N/A | occ=N/A\"]");
  at(text,"grid=(2,3,4) block=(8,1,1) threads=24<br/>smem=512B | regs=256 | sg=8 | occ=<1%");
  at(text,"b0d3[\"host<br/>skipped\"]\n");
}

void occupancy() {
  const DeviceThreads device{8,64,65536};
  const auto of=[&](std::array<uint32_t,3> grid, uint32_t block, uint32_t slm, uint32_t registers, uint32_t subgroup) {
    return occupancy_percent({grid,{block,1,1},slm,registers,subgroup},device);
  };
  test_require(of({512,1,1},16,0,128,16)==100.0,"one thread a group fills all 512 threads");
  test_require(of({256,1,1},16,0,128,16)==50.0,"half the threads");
  test_require(of({512,1,1},16,0,256,16)==100.0 && of({128,1,1},16,0,256,16)==50.0,"256 registers halve the threads");
  test_require(of({1,1,1},256,0,128,16)==3.125,"one group of 16 threads out of 512");
  test_require(of({4096,1,1},256,32768,128,16)==50.0,"two groups' shared memory fills a core: 2 x 16 of 64 threads");
  test_require(of({4096,1,1},16,1024,256,16)==100.0,"with 256 registers the threads end before the memory");
  test_require(of({1,1,1},16,131072,128,16)<0,"a group with more shared memory than a core is not estimated");
  test_require(of({1,1,1},2048,0,128,16)<0,"a group larger than a core is not estimated");
  test_require(of({1,1,1},16,0,0,16)<0 && of({1,1,1},16,0,128,0)<0 && of({1,1,1},0,0,128,16)<0,"unknown inputs");
  test_require(occupancy_percent({{1,1,1},{16,1,1},0,128,16},{})<0,"unknown device");
}

// Idle gaps from the start times, the weight bandwidth, and the tags they support.
void bottlenecks() {
  DispatchTrace trace;
  // c and d run side by side; e was skipped.
  const std::array<DispatchInfo,5> dispatches{{{"a","",true},{"b","",true},{"c","",false},{"d","",true},{"e","",true}}};
  const std::array<uint64_t,5> weights{62'550'000,0,0,200'000'000,0};
  const std::array<double,5> ms{1.0,1.0,1.0,1.0,0.0}, starts{0.0,3.0,4.25,4.25,0.0};
  int batch=0;
  trace.add(&batch,dispatches,ms,weights,starts);
  const auto text=trace.mermaid("decode",1,0.1);
  at(text,"b0d0[\"a<br/>[MEM-BOUND]<br/>1.000 ms x 1 (25.0%, 62.5 MB)<br/>weight_bw=90%\"]");
  at(text,"b0d1[\"b<br/>[LATENCY/LAUNCH-BOUND]<br/>1.000 ms x 1 (25.0%)<br/>gap=2.000 ms\"]");
  at(text,"b0d2[\"c<br/>1.000 ms x 1 (25.0%)<br/>gap=0.250 ms\"]");
  // More bytes than the memory can move: they were not all read, so no bandwidth is claimed.
  at(text,"b0d3[\"d<br/>1.000 ms x 1 (25.0%, 200.0 MB)<br/>gap=0.000 ms\"]");
  at(text,"b0d4[\"e<br/>skipped\"]");
}

// Hardware counters: means weighted by the counted time, the measured traffic, and the tags they give.
void counters() {
  DispatchTrace trace;
  const DispatchLaunch plain{{1,1,1},{16,1,1},0,128,16,3.0,false};
  DispatchLaunch spills=plain, beside=plain;
  spills.spill_bytes=2048;
  beside.beside=true;
  const std::array<DispatchInfo,4> dispatches{{{"mem","",true,plain},{"alu","",true,spills},{"idle","",true,plain},
      {"side","",true,beside}}};
  const std::array<uint64_t,4> weights{62'550'000,0,0,0};
  const std::array<double,4> ms{1.0,1.0,1.0,1.0};
  std::array<DispatchCounters,4> counted{};
  counted[0]={.ns=1e6,.active=10,.stall=80,.occupancy=90,.fpu=2,.xmx=0,.send=1,.ipc=1.0,.mhz=1000,.read_bytes=60e6,.write_bytes=2.55e6};
  counted[1]={.ns=1e6,.active=80,.stall=10,.occupancy=50,.fpu=70,.xmx=5,.send=3,.ipc=1.5,.mhz=2000,.read_bytes=1e6,.write_bytes=0};
  int batch=0;
  trace.add(&batch,dispatches,ms,weights,{},counted);
  counted[1]={.ns=3e6,.active=88,.stall=2,.occupancy=54,.fpu=74,.xmx=9,.send=3,.ipc=1.5,.mhz=2000,.read_bytes=3e6,.write_bytes=0};
  trace.add(&batch,dispatches,ms,weights,{},counted);
  trace.note("counters: test \"note\"");
  const auto text=trace.mermaid("decode",1,0.1);
  at(text,"b0d0[\"mem<br/>[MEM-BOUND]<br/>");
  at(text,"compute=10% | stall=80% | achieved_occ=90%<br/>fpu=2% | xmx=0% | send=1% | ipc=1.00 | 1000MHz<br/>"
     "bw=62.5GB/s (90%) rd=60.0MB wr=2.5MB");
  at(text,"b0d1[\"alu<br/>[COMPUTE-BOUND]<br/>");
  at(text,"occ=3% | spill=2KB<br/>compute=86% | stall=4% | achieved_occ=53%");
  at(text,"bw=1.0GB/s (1%) rd=2.0MB wr=0.0MB");
  at(text,"occ=3%\"]");
  at(text,"occ=3%<br/>no counters: runs beside others\"]");
  at(text,"counters: test #quot;note#quot;");
}

void nothing() {
  test_require(!DispatchTrace::current(),"no recorder outside a traced phase");
}
void worker_scope() {
  DispatchTrace trace;
  const std::array<DispatchInfo,1> dispatches{{{"kernel","layer 0",true}}};
  const std::array<double,1> ms{2};const std::array<uint64_t,1> bytes{100};int batch=0;
  const auto record=[&] {
    test_require(!DispatchTrace::current(),"workers start without a recorder");
    {
      DispatchTrace::Scope scope(trace,"slots 0+1");
      test_require(DispatchTrace::current()==&trace,"bind a serialized worker to its recorder");
      trace.add(&batch,dispatches,ms,bytes);
      {
        DispatchTrace::Scope nested(trace,"nested stage");
        test_require(trace.context()=="nested stage","nested stage labels are visible");
      }
      test_require(trace.context()=="slots 0+1","nested stage restores its caller label");
      {
        DispatchTrace nested;
        test_require(DispatchTrace::current()==&nested,"nested recorders restore the worker scope");
      }
      test_require(DispatchTrace::current()==&trace,"nested recorder released");
    }
    test_require(!DispatchTrace::current(),"worker scope does not leak");
  };
  std::thread first(record);first.join();std::thread second(record);second.join();
  test_require(DispatchTrace::current()==&trace,"worker binding leaves the main thread alone");
  const auto graph=trace.mermaid("decode",2,.1);
  at(graph,"batch 0: 2 submissions | slots 0+1");
  test_require(trace.kernel_ms()==4,"kernel totals include both serialized workers");
}
}

int main() {
  nothing();
  graph();
  launches();
  occupancy();
  bottlenecks();
  counters();
  worker_scope();
  nothing();
}
