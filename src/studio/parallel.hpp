#pragma once
#include <algorithm>
#include <cstddef>
#include <thread>
#include <vector>

namespace zero {
// Calls work(i) for every i below n on up to eight threads. For references whose rows do not depend on each other.
template<typename Work>
void studio_parallel(size_t n, const Work& work) {
  const size_t workers=std::clamp<size_t>(std::thread::hardware_concurrency()/2,1,8), share=(n+workers-1)/workers;
  std::vector<std::jthread> threads;
  for (size_t begin=0;begin<n;begin+=share)
    threads.emplace_back([&work,begin,end=std::min(n,begin+share)] { for (size_t i=begin;i<end;++i) work(i); });
}
}
