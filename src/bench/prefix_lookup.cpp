#include "runner/checkpoints.hpp"
#include <algorithm>
#include <chrono>
#include <format>
#include <iostream>

namespace {
using namespace zero;
using Clock=std::chrono::steady_clock;
using Tokens=std::vector<uint32_t>;

Status compare(size_t length,size_t count) {
  std::vector<CheckpointRegistry::Entry> snapshots;
  std::vector<Tokens> queries;
  for (size_t i=0;i<count;++i) {
    auto entry=std::make_shared<Checkpoint>();
    entry->tokens.resize(length,7);
    entry->tokens.back()=uint32_t(i);
    auto segment=std::make_shared<Segment>();
    segment->to=uint32_t(length);
    ZERO_ASSIGN(row,HostBytes::create(1));
    segment->rows.push_back(std::move(row));
    entry->segments.push_back(std::move(segment));
    queries.push_back(entry->tokens);
    queries.back().push_back(10);
    snapshots.push_back(std::move(entry));
  }
  queries.emplace_back(length+1,7);
  queries.back()[length-1]=UINT32_MAX;
  queries.emplace_back(length+1,7);
  queries.back().front()=UINT32_MAX;
  CheckpointRegistry linear,tree;
  tree.index_layout(1);
  for (const auto& entry:snapshots) {
    linear.remember(1,entry);
    tree.remember(1,entry);
  }
  for (const auto& query:queries)
    if (linear.find(1,query,0)!=tree.find(1,query,0)) return failure("prefix lookup differs");
  const size_t iterations=std::max<size_t>(128,4'000'000/(length*count));
  for (size_t wave=0;wave<=5;++wave) for (size_t side=0;side<2;++side) {
    const bool indexed=(wave+side)%2;
    auto& registry=indexed?tree:linear;
    size_t hits=0;
    const auto start=Clock::now();
    for (size_t i=0;i<iterations;++i)
      for (const auto& query:queries) hits+=bool(registry.find(1,query,0));
    const auto ns=std::chrono::duration<double,std::nano>(Clock::now()-start).count();
    if (hits!=iterations*count) return failure("incorrect prefix hits");
    const auto begin=Clock::now();
    for (size_t i=0;i<64;++i) {
      CheckpointRegistry fresh;
      if (indexed) fresh.index_layout(1);
      for (const auto& entry:snapshots) fresh.remember(1,entry);
    }
    const auto publication=std::chrono::duration<double,std::nano>(Clock::now()-begin).count();
    if (wave) std::cout<<std::format("{},{},{},{},{:.1f},{:.1f}\n",length,count,wave,indexed?"tree":"linear",
                                    ns/double(iterations*queries.size()),publication/double(64*count));
  }
  return {};
}
}
int main() {
  std::cout<<"tokens,entries,wave,lookup,find_ns,build_ns_per_entry\n";
  for (const size_t length:{320u,4096u,30000u}) for (const size_t count:{1u,4u,24u}) {
    if (auto result=compare(length,count); !result) {
      std::cerr<<result.error().message<<'\n';
      return 1;
    }
  }
}
