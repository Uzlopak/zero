// Alternate full fork paths from the same resident parent state. The seed
// is a fixture outside the measured cache, shared by all three arms.
#include "bench/agent_inspect.hpp"
#include "runner/ze.hpp"
#include <chrono>
#include <cstring>
#include <format>
#include <iostream>
#include <unistd.h>

namespace zero {
namespace {
using Clock=std::chrono::steady_clock;
double elapsed(Clock::time_point start) {
  return std::chrono::duration<double,std::micro>(Clock::now()-start).count();
}
Status compare(Qwen4Ze& runner,std::vector<float>& expected) {
  ZERO_ASSIGN(logits,runner.logits());
  if (logits.empty()) return failure("missing fork logits");
  if (expected.empty()) expected.assign(logits.begin(),logits.end());
  if (expected.size()!=logits.size() || std::memcmp(logits.data(),expected.data(),logits.size_bytes()))
    return failure("fork logits differ from contiguous restore");
  return {};
}
struct TempState {
  std::string directory,path;
  ~TempState() { unlink(path.c_str());rmdir(directory.c_str()); }
};
}

Status CacheInspection::benchmark_shared_copy(uint32_t tokens,uint32_t repetitions) const {
  if (runners.size()<2 || !tokens || !repetitions || tokens+10>runners.front()->positions())
    return failure("need multiple slots and ten tokens of append space");
  auto& parent=*runners.front();
  auto& child=*runners[1];
  std::vector<uint32_t> input(tokens);
  for (uint32_t i=0;i<tokens;++i) input[i]=100+i*7%2000;
  ZERO_CHECK(parent.prefill_only(input,1));
  ZERO_ASSIGN(seed,parent.capture(false));
  ZERO_CHECK(parent.materialize(*seed));
  if (!seed->materialized() || seed->tokens!=input || !parent.pool_) return failure("invalid parent fixture");
  ZERO_CHECK(resident());
  std::vector<std::vector<float>> first(runners.size()),last(runners.size());
  const char* names[]={"host","device","shared"};
  for (uint32_t rep=0;rep<=repetitions;++rep) for (uint32_t arm=0;arm<3;++arm) {
    const auto path=(arm+rep)%3;
    const bool share=path==2;
    for (auto* runner:runners) {
      runner->reset();
      if (runner->failed_) return failure("failed to reset branch");
      runner->combined_={};
      runner->options_.share_kv=share?KvSharing::always:KvSharing::disabled;
      runner->device_kv_copy_=path==1;
      for (auto& item:runner->weights_->paged_) ZERO_CHECK(item.memory->trim(1));
    }
    while (parent.pool_->evict()) {}
    if (parent.pool_->usage().realized) return failure("previous wave still owns checkpoint storage");
    ZERO_CHECK(parent.apply(*seed));
    parent.live_.clear();
    const auto start=Clock::now();
    ZERO_CHECK(parent.checkpoint(false,{.fork=true}));
    const auto capture=elapsed(start);
    if (parent.checkpoints_.entries().empty()) return failure("parent publication dropped");
    auto saved=parent.checkpoints_.entries().back();
    const auto published=saved->segments.front()->device_bytes;
    if (share!=bool(published) || share!=bool(parent.bound_prefix_) || saved->tokens!=input)
      return failure("unexpected parent publication layout");
    size_t copied=0,direct=0;
    for (size_t i=1;i<runners.size();++i) {
      auto& branch=*runners[i];
      size_t bytes=0,d2d=0;
      ZERO_CHECK(branch.apply(*saved,&bytes,&d2d));
      if (branch.position()!=tokens || branch.bound_prefix_!=parent.bound_prefix_ ||
          bytes+published!=saved->bytes() || bool(d2d)!=(path==1))
        return failure("incorrect KV attachment or transfer size");
      copied+=bytes;
      direct+=d2d;
    }
    const auto runnable=elapsed(start);
    for (size_t i=0;i<runners.size();++i) ZERO_CHECK(runners[i]->forward(3000+uint32_t(i)));
    const auto appended=elapsed(start);
    size_t pages=0;
    for (size_t i=0;i<runners.size();++i) {
      ZERO_CHECK(compare(*runners[i],first[i]));
      for (const auto& item:runners[i]->weights_->paged_) pages+=item.memory->committed();
    }
    const auto decode=Clock::now();
    for (uint32_t n=0;n<8;++n)
      for (size_t i=0;i<runners.size();++i) ZERO_CHECK(runners[i]->forward(4000+8*uint32_t(i)+n));
    const auto per_token=elapsed(decode)/double(8*runners.size());
    for (size_t i=0;i<runners.size();++i) ZERO_CHECK(compare(*runners[i],last[i]));
    const auto snapshot=saved->bytes();
    saved.reset();
    const auto cleanup=Clock::now();
    while (parent.pool_->evict()) {}
    parent.reset();
    const auto release=elapsed(cleanup);
    if (share && !rep) {
      // The child's graph and its nested snapshot must survive the loss
      // of the producer and of every registry membership.
      ZERO_CHECK(child.checkpoint(false,{.fork=true}));
      if (child.checkpoints_.entries().empty()) return failure("nested checkpoint dropped");
      const auto nested=child.checkpoints_.entries().back();
      if (nested->segments.size()!=2 || nested->segments.front()!=child.bound_prefix_)
        return failure("nested fork must reuse root and save private tail");
      char directory[]="/tmp/zero-kv-fork-XXXXXX";
      if (!mkdtemp(directory)) return failure("cannot create checkpoint directory");
      TempState file{directory,std::string(directory)+"/slot"};
      ZERO_CHECK(child.save_state(file.path));
      auto continuation=child.tokens_;
      continuation.push_back(5000);
      ZERO_CHECK(child.forward(5000));
      std::vector<float> expected;
      ZERO_CHECK(compare(child,expected));
      ZERO_CHECK(parent.apply(*nested));
      ZERO_CHECK(parent.forward(5000));
      ZERO_CHECK(compare(parent,expected));
      parent.reset();
      ZERO_ASSIGN(n,parent.load_state(file.path,continuation));
      if (n+1!=continuation.size() || parent.bound_prefix_) return failure("wrong named restore boundary");
      ZERO_CHECK(parent.forward(5000));
      ZERO_CHECK(compare(parent,expected));
    }
    const auto reset=Clock::now();
    for (size_t i=1;i<runners.size();++i) runners[i]->reset();
    const auto reset_us=release+elapsed(reset);
    ZERO_CHECK(resident());
    std::cout<<std::format(R"({{"sample":{},"path":"{}","capture_us":{},"runnable_us":{},"appended_us":{},"decode_us_per_token":{},"cleanup_us":{},"publication_kv_bytes":{},"child_bytes":{},"child_device_bytes":{},"snapshot_bytes":{},"paged_state_bytes":{}}})",
        rep,names[path],capture,runnable,appended,per_token,reset_us,published,copied,direct,snapshot,pages)<<std::endl;
  }
  std::cout<<R"({"verified":true,"parent_continued":true,"nested_fork":true,"named_restore":true})"<<std::endl;
  return {};
}
}
