#include "runner/expert_trace.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <cstdio>
#include <string>
#include <unistd.h>

using namespace zero;
namespace {
// One call of one layer: the experts it used, one row each unless a count is given.
ExpertCall call(uint32_t experts,std::initializer_list<std::pair<uint32_t,uint32_t>> used,bool decode=true) {
  ExpertCall out{.decode=decode,.rows=1,.counts=std::vector<uint16_t>(experts)};
  for (const auto& [e,count]:used) {
    out.counts[e]=uint16_t(count);
    out.rows=std::max(out.rows,count);
  }
  return out;
}
ExpertTrace one_layer(std::initializer_list<uint32_t> ids) {
  ExpertTrace trace{.layers=1,.experts=4};
  for (auto e:ids) trace.calls.push_back(call(4,{{e,1}}));
  return trace;
}
uint64_t decode_reads(const ExpertTrace& trace,uint32_t slots,ExpertPolicy policy={}) {
  return test_value(replay_experts(trace,slots,policy)).decode;
}
}
int main() {
  // Least recently used: 1 goes for 2, 0 for 1, 2 for 0.
  test_require(decode_reads(one_layer({0,1,0,2,1,0}),2)==5,"LRU victims");
  // A favourite survives two cold experts with a score and not with LRU.
  const auto burst=one_layer({0,0,0,1,2,0});
  test_require(decode_reads(burst,2)==4,"LRU drops the favourite");
  test_require(decode_reads(burst,2,{.half_life=16})==3,"the score keeps the favourite");

  // More misses than slots: the experts most rows picked get them, the rest stay out.
  ExpertTrace overflow{.layers=1,.experts=4};
  overflow.calls={call(4,{{0,1},{1,3},{2,2}},false),call(4,{{1,1},{2,1}}),call(4,{{0,1}})};
  const auto reads=test_value(replay_experts(overflow,2,{}));
  test_require(reads.prompt==3 && reads.decode==1,"ranking of the misses in one call");

  // Two layers with one slot each. Layer 0 uses two experts in turn and layer 1 none.
  ExpertTrace uneven{.layers=2,.experts=4};
  for (auto e:{0u,1u,0u,1u}) {
    auto both=call(4,{{e,1}});
    both.counts.resize(8);
    uneven.calls.push_back(both);
  }
  test_require(decode_reads(uneven,1)==4,"a cache per layer cannot lend slots");
  test_require(decode_reads(uneven,1,{.pools=1})==2,"one pool lends the idle layer's slot");
  test_require(decode_reads(uneven,1,{.pools=2})==4,"odd and even layers are separate pools");

  // One pool of two slots. Decoding fills both with layer 0; layer 1's prompt gets one back, and layer 0's next
  // prompt replaces its own expert although layer 1's is older.
  ExpertTrace shares{.layers=2,.experts=4};
  const auto in_layer=[&shares](uint32_t layer,uint32_t e,bool decode) {
    auto both=call(4,{{e,1}},decode);
    both.counts.insert(layer?both.counts.begin():both.counts.end(),4,0);
    shares.calls.push_back(both);
  };
  in_layer(0,0,true);
  in_layer(0,1,true);
  in_layer(1,0,false);
  in_layer(0,1,true);
  in_layer(0,2,false);
  in_layer(1,0,true);
  test_require(decode_reads(shares,1,{.pools=1})==3,"a prompt takes the oldest slot of the pool");
  test_require(decode_reads(shares,1,{.pools=1,.keep_shares=true})==2,"a prompt leaves every layer its share");

  test_require(!replay_experts(overflow,0,{}) && !replay_experts(overflow,2,{.pools=3}),"refuse a bad cache");

  // A trace survives its file.
  overflow.slots=64;
  overflow.prompt_reads=7;
  overflow.decode_reads=9;
  const std::string path="/tmp/zero-expert-trace-"+std::to_string(::getpid());
  test_ok(write_expert_trace(path,overflow));
  const auto back=test_value(read_expert_trace(path));
  test_require(back.layers==1 && back.experts==4 && back.slots==64 && back.prompt_reads==7 &&
               back.decode_reads==9 && back.calls.size()==3,"trace header");
  for (size_t i=0;i<back.calls.size();++i)
    test_require(back.calls[i].decode==overflow.calls[i].decode && back.calls[i].rows==overflow.calls[i].rows &&
                 back.calls[i].counts==overflow.calls[i].counts,"trace calls");
  test_require(::truncate(path.c_str(),30)==0 && !read_expert_trace(path),"refuse a cut file");
  std::remove(path.c_str());
}
