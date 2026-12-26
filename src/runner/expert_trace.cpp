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
}

Result<ExpertRule> ExpertRule::create(uint32_t layers,uint32_t experts,uint32_t slots,ExpertPolicy policy) {
  const size_t keys=size_t(layers)*experts,pools=policy.pools?policy.pools:layers;
  if (!slots || !keys || pools>layers) return failure("unsupported expert cache to replay");
  ExpertRule rule;
  rule.experts_=experts;
  rule.slots_=slots;
  rule.policy_=policy;
  rule.decay_=policy.half_life?std::exp2(-1.0f/float(policy.half_life)):0.0f;
  rule.caches_.resize(pools);
  for (size_t layer=0;layer<layers;++layer) {
    auto& cache=rule.caches_[layer%pools];
    cache.owner.resize(cache.owner.size()+slots,-1);
    cache.stamp.resize(cache.owner.size());
  }
  rule.where_.assign(keys,-1);
  rule.score_.assign(keys,0.0f);
  rule.held_.assign(layers,0);
  return rule;
}

// Every call of a layer decays its scores, which halve in half_life calls, and a use adds its weight: 1 for a
// decoded step and the share of the rows that picked the expert for a prompt piece.
uint32_t ExpertRule::step(uint32_t layer,std::span<const uint16_t> counts,bool decode,uint32_t rows) {
  const size_t base=size_t(layer)*experts_;
  const auto* count=counts.data();
  auto& cache=caches_[layer%caches_.size()];
  ++clock_;
  misses_.clear();
  for (uint32_t e=0;e<experts_;++e) if (count[e] && where_[base+e]<0) misses_.push_back(e);
  if (!misses_.empty()) {
    std::ranges::stable_sort(misses_,[count](uint32_t a,uint32_t b){return count[a]>count[b];});
    victims_.clear();
    for (uint32_t s=0;s<cache.owner.size();++s) {
      const auto k=cache.owner[s];
      if (k<0) victims_.emplace_back(0.0,s);
      else if (size_t(k)/experts_!=layer || !count[size_t(k)%experts_])
        victims_.emplace_back(policy_.half_life?double(score_[size_t(k)]):double(cache.stamp[s]),s);
    }
    // A pool has thousands of slots and a call few misses, so the victims leave a heap one at a time.
    std::ranges::make_heap(victims_,std::greater<>{});
    const bool keep_shares=policy_.keep_shares && !decode;
    for (size_t placed=0;placed<misses_.size() && !victims_.empty();) {
      std::ranges::pop_heap(victims_,std::greater<>{});
      const auto s=victims_.back().second;
      victims_.pop_back();
      if (const auto k=cache.owner[s];k>=0) {
        const size_t other=size_t(k)/experts_;
        if (keep_shares && other!=layer && (held_[layer]>=slots_ || held_[other]<=slots_)) continue;
        where_[size_t(k)]=-1;
        --held_[other];
      }
      const auto e=misses_[placed++];
      cache.owner[s]=int64_t(base+e);
      where_[base+e]=s;
      ++held_[layer];
    }
  }
  for (uint32_t e=0;e<experts_;++e) {
    if (count[e] && where_[base+e]>=0) cache.stamp[size_t(where_[base+e])]=clock_;
    const float weight=!count[e]?0.0f:decode || policy_.whole_prompts?1.0f:std::min(1.0f,float(count[e])/float(rows));
    score_[base+e]=score_[base+e]*decay_+weight;
  }
  return uint32_t(misses_.size());
}

Result<ExpertReplay> replay_experts(const ExpertTrace& trace,uint32_t slots,ExpertPolicy policy) {
  const size_t keys=size_t(trace.layers)*trace.experts;
  ZERO_ASSIGN(rule,ExpertRule::create(trace.layers,trace.experts,slots,policy));
  if (std::ranges::any_of(trace.calls,[keys](const auto& call){return call.counts.size()!=keys;}))
    return failure("expert trace calls differ in size",ErrorCode::validation);
  ExpertReplay reads;
  for (const auto& call:trace.calls) for (uint32_t layer=0;layer<trace.layers;++layer) {
    const auto counts=std::span(call.counts).subspan(size_t(layer)*trace.experts,trace.experts);
    (call.decode?reads.decode:reads.prompt)+=rule.step(layer,counts,call.decode,call.rows);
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
