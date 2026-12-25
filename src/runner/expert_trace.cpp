#include "runner/expert_trace.hpp"
#include <algorithm>
#include <cmath>
#include <filesystem>
#include <fstream>

namespace zero {
namespace {
struct Header {
  uint32_t magic,layers,experts,slots;
  uint64_t prompt_reads,decode_reads,calls;
};
constexpr uint32_t trace_magic=0x32525458;  // "XTR2"

struct Pool {
  std::vector<int64_t> owner;   // layer*experts+expert by slot, -1 empty
  std::vector<uint64_t> stamp;  // the planner call that last used the slot
};
}

Result<ExpertReplay> replay_experts(const ExpertTrace& trace,uint32_t slots,ExpertPolicy policy) {
  const size_t layers=trace.layers,experts=trace.experts,keys=layers*experts;
  const size_t pools=policy.pools?policy.pools:layers;
  if (!slots || !keys || pools>layers) return failure("unsupported expert cache to replay");
  if (std::ranges::any_of(trace.calls,[keys](const auto& call){return call.counts.size()!=keys;}))
    return failure("expert trace calls differ in size",ErrorCode::validation);
  std::vector<Pool> caches(pools);
  for (size_t layer=0;layer<layers;++layer) {
    auto& cache=caches[layer%pools];
    cache.owner.resize(cache.owner.size()+slots,-1);
    cache.stamp.resize(cache.owner.size());
  }
  std::vector<int64_t> where(keys,-1);
  // Every call of a layer decays its scores, which halve in half_life calls, and a use adds its weight: 1 for
  // a decoded step and the share of the rows that picked the expert for a prompt piece.
  std::vector<float> score(keys);
  const float decay=policy.half_life?std::exp2(-1.0f/float(policy.half_life)):0.0f;
  ExpertReplay reads;
  std::vector<uint32_t> misses;
  std::vector<std::pair<double,uint32_t>> victims;
  std::vector<uint32_t> held(layers);  // slots a layer's experts occupy
  uint64_t clock=0;
  for (const auto& call:trace.calls) for (size_t layer=0;layer<layers;++layer) {
    const size_t base=layer*experts;
    const auto* count=call.counts.data()+base;
    auto& cache=caches[layer%pools];
    ++clock;
    misses.clear();
    for (uint32_t e=0;e<experts;++e) if (count[e] && where[base+e]<0) misses.push_back(e);
    (call.decode?reads.decode:reads.prompt)+=misses.size();
    if (!misses.empty()) {
      std::ranges::stable_sort(misses,[count](uint32_t a,uint32_t b){return count[a]>count[b];});
      victims.clear();
      for (uint32_t s=0;s<cache.owner.size();++s) {
        const auto k=cache.owner[s];
        if (k<0) victims.emplace_back(0.0,s);
        else if (size_t(k)/experts!=layer || !count[size_t(k)%experts])
          victims.emplace_back(policy.half_life?double(score[size_t(k)]):double(cache.stamp[s]),s);
      }
      // A pool has thousands of slots and a call few misses, so the victims leave a heap one at a time.
      std::ranges::make_heap(victims,std::greater<>{});
      const bool keep_shares=policy.keep_shares && !call.decode;
      for (size_t placed=0;placed<misses.size() && !victims.empty();) {
        std::ranges::pop_heap(victims,std::greater<>{});
        const auto s=victims.back().second;
        victims.pop_back();
        if (const auto k=cache.owner[s];k>=0) {
          const size_t other=size_t(k)/experts;
          if (keep_shares && other!=layer && (held[layer]>=slots || held[other]<=slots)) continue;
          where[size_t(k)]=-1;
          --held[other];
        }
        const auto e=misses[placed++];
        cache.owner[s]=int64_t(base+e);
        where[base+e]=s;
        ++held[layer];
      }
    }
    for (uint32_t e=0;e<experts;++e) {
      if (count[e] && where[base+e]>=0) cache.stamp[size_t(where[base+e])]=clock;
      const float weight=!count[e]?0.0f:call.decode || policy.whole_prompts?1.0f:std::min(1.0f,float(count[e])/float(call.rows));
      score[base+e]=score[base+e]*decay+weight;
    }
  }
  return reads;
}

Status write_expert_trace(const std::string& path,const ExpertTrace& trace) {
  const size_t keys=size_t(trace.layers)*trace.experts;
  std::ofstream out(path,std::ios::binary);
  const Header header{trace_magic,trace.layers,trace.experts,trace.slots,
                      trace.prompt_reads,trace.decode_reads,trace.calls.size()};
  out.write(reinterpret_cast<const char*>(&header),sizeof header);
  for (const auto& call:trace.calls) {
    if (call.counts.size()!=keys) return failure("expert trace calls differ in size",ErrorCode::validation);
    const uint32_t head[2]={call.decode,call.rows};
    out.write(reinterpret_cast<const char*>(head),sizeof head);
    out.write(reinterpret_cast<const char*>(call.counts.data()),std::streamsize(keys*2));
  }
  out.close();
  return out?Status{}:Status(failure("cannot write "+path,ErrorCode::io));
}

Result<ExpertTrace> read_expert_trace(const std::string& path) {
  std::error_code error;
  const auto size=std::filesystem::file_size(path,error);
  std::ifstream in(path,std::ios::binary);
  Header header{};
  if (error || !in.read(reinterpret_cast<char*>(&header),sizeof header))
    return failure("cannot read "+path,ErrorCode::io);
  const size_t keys=size_t(header.layers)*header.experts;
  if (header.magic!=trace_magic || !keys || header.layers>1024 || header.experts>256 ||
      (size-sizeof header)/(8+keys*2)!=header.calls || (size-sizeof header)%(8+keys*2))
    return failure("not a complete expert trace: "+path,ErrorCode::validation);
  ExpertTrace trace{header.layers,header.experts,header.slots,header.prompt_reads,header.decode_reads,{}};
  trace.calls.resize(header.calls);
  for (auto& call:trace.calls) {
    uint32_t head[2];
    call.counts.resize(keys);
    if (!in.read(reinterpret_cast<char*>(head),sizeof head) ||
        !in.read(reinterpret_cast<char*>(call.counts.data()),std::streamsize(keys*2)))
      return failure("cannot read "+path,ErrorCode::io);
    call.decode=head[0]!=0;
    call.rows=head[1];
  }
  return trace;
}
}
