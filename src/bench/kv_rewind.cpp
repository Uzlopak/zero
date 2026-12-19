#include "bench/agent_inspect.hpp"
#include "runner/ze.hpp"
#include <chrono>
#include <cstring>
#include <format>
#include <iostream>

namespace zero {
namespace {
using Clock=std::chrono::steady_clock;
double elapsed(Clock::time_point start) {
  return std::chrono::duration<double,std::micro>(Clock::now()-start).count();
}
Status check(Qwen4Ze& runner,std::vector<float>& reference) {
  ZERO_ASSIGN(logits,runner.logits());
  if (logits.empty()) return failure("missing rewind logits");
  if (reference.empty()) reference.assign(logits.begin(),logits.end());
  if (reference.size()!=logits.size() || std::memcmp(reference.data(),logits.data(),logits.size_bytes()))
    return failure("rewind changed logits");
  return {};
}
}

Status CacheInspection::benchmark_rewind(uint32_t tokens,uint32_t repetitions) const {
  if (runners.size()!=3 || !tokens || !repetitions || tokens+16>runners[0]->positions())
    return failure("rewind needs two children and 16 spare positions");
  auto& a=*runners[0];
  auto& b=*runners[1];
  auto& c=*runners[2];
  force_shared_kv();
  std::vector<uint32_t> common(tokens);
  for (uint32_t i=0;i<tokens;++i) common[i]=100+i*7%2000;
  // C supplies independent cold logits and two exact recurrent checkpoints.
  ZERO_CHECK(c.prefill_only(common,1));
  ZERO_ASSIGN(base,c.capture(false));
  ZERO_CHECK(c.materialize(*base));
  std::vector<float> first,continued,last,peer;
  ZERO_CHECK(c.forward(4100));
  ZERO_CHECK(check(c,first));
  c.live_.clear();
  ZERO_ASSIGN(edited,c.capture(false));
  ZERO_CHECK(c.materialize(*edited));
  if (!base->materialized() || !edited->materialized()) return failure("incomplete rewind fixture");
  ZERO_CHECK(c.forward(4101));
  ZERO_CHECK(check(c,continued));
  ZERO_CHECK(c.forward(4102));
  ZERO_ASSIGN(expected,c.selected());
  ZERO_CHECK(c.forward(4103));
  ZERO_CHECK(check(c,last));
  c.reset();

  ZERO_CHECK(b.prefill_only(common,1));
  const uint32_t extra[]{4200,4201,4202,4203,4204,4205,4206,4207};
  ZERO_CHECK(b.prefill_only(extra,1));
  ZERO_ASSIGN(original,b.capture(false));
  ZERO_CHECK(b.materialize(*original));
  if (!original->materialized()) return failure("incomplete sibling fixture");
  ZERO_CHECK(b.forward(4208));
  ZERO_CHECK(check(b,peer));
  ZERO_CHECK(b.forward(4209));
  ZERO_ASSIGN(peer_pick,b.selected());
  ZERO_CHECK(b.apply(*original));
  b.live_.clear();
  original.reset();
  ZERO_CHECK(b.checkpoint(false,{.fork=true}));
  if (!b.bound_prefix_ || b.checkpoints_.entries().empty()) return failure("missing shared publication");
  auto root=b.checkpoints_.entries().back();
  std::weak_ptr<const KvPrefix> lifetime=b.bound_prefix_->device;
  const auto stride=b.bound_prefix_->device_bytes/(tokens+8);
  ZERO_CHECK(b.forward(4208));
  ZERO_CHECK(check(b,peer));
  for (uint32_t rep=0;rep<=repetitions;++rep) for (bool reuse:{bool(rep%2),!bool(rep%2)}) {
    a.reset();
    if (a.failed_) return failure("failed to reset benchmark slot");
    a.combined_={};
    a.options_.share_kv=KvSharing::always;
    ZERO_CHECK(a.apply(*root));
    if (a.bound_prefix_!=b.bound_prefix_) return failure("missing initial fork");
    a.options_.share_kv=reuse?KvSharing::always:KvSharing::disabled;
    size_t copied=0;
    const auto start=Clock::now();
    ZERO_CHECK(a.apply(*base,&copied));
    const auto restore=elapsed(start);
    if (bool(a.bound_prefix_)!=reuse || (reuse && (a.bound_prefix_->to!=tokens ||
        a.bound_prefix_->device!=b.bound_prefix_->device)) || b.bound_prefix_->to!=tokens+8 ||
        copied+(reuse?stride*tokens:0)!=base->bytes()) return failure("incorrect rewind copy or binding");
    ZERO_CHECK(a.forward(4100));
    const auto appended=elapsed(start);
    ZERO_CHECK(check(a,first));
    size_t pages=0;
    for (const auto& item:a.weights_->paged_) pages+=item.memory->committed();
    const auto decode=Clock::now();
    for (uint32_t n=1;n<=8;++n) ZERO_CHECK(a.forward(4100+n));
    const auto per_token=elapsed(decode)/8;
    ZERO_CHECK(resident());
    std::cout<<std::format(R"({{"sample":{},"retained":{},"restore_us":{},"first_append_us":{},"decode_us":{},"copy_bytes":{},"paged_bytes":{},"root_bytes":{}}})",
                          rep,reuse,restore,appended,per_token,copied,pages,b.bound_prefix_->device_bytes)<<std::endl;
  }

  // Restore one divergent valid KV row after the shorter common range.
  a.options_.share_kv=KvSharing::always;
  ZERO_CHECK(a.apply(*root));
  size_t copied=0;
  ZERO_CHECK(a.apply(*edited,&copied));
  if (!a.bound_prefix_ || a.bound_prefix_->to!=tokens || copied+stride*tokens!=edited->bytes())
    return failure("incorrect divergent restore span");
  ZERO_CHECK(a.forward(4101));
  ZERO_CHECK(check(a,continued));
  ZERO_CHECK(a.checkpoint(false,{.fork=true}));
  if (a.checkpoints_.entries().empty()) return failure("missing nested checkpoint");
  auto nested=a.checkpoints_.entries().back();
  if (nested->segments.size()!=2 || nested->segments.front()!=a.bound_prefix_) return failure("invalid nested fork");
  ZERO_CHECK(c.apply(*nested));
  root.reset();
  nested.reset();
  while (a.pool_->evict()) {}
  base.reset();
  edited.reset();
  const Qwen4Ze::BatchStep joint[]{{&a,4102,0},{&b,4209,0}};
  ZERO_ASSIGN(result,Qwen4Ze::speculate_batch(joint));
  if (!result.shared || result.tokens!=std::vector<std::vector<uint32_t>>{{uint32_t(expected)},{uint32_t(peer_pick)}})
    return failure("mixed-boundary joint picks differ from cold runs");
  b.reset();
  ZERO_CHECK(a.forward(4103));
  ZERO_CHECK(check(a,last));
  a.reset();
  ZERO_CHECK(c.forward(4102));
  ZERO_CHECK(c.forward(4103));
  ZERO_CHECK(check(c,last));
  c.reset();
  if (!lifetime.expired() || a.pool_->usage().realized) return failure("leaked publication after eviction and reset");
  ZERO_CHECK(resident());
  std::cout<<R"({"verified":true,"nested_resume":true,"joint":true,"released":true})"<<std::endl;
  return {};
}
}
