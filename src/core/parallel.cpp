#include "core/parallel.hpp"

#include <algorithm>
#include <atomic>
#include <pthread.h>
#include <thread>
#include <vector>

namespace zero {
Status parallel_ranges(size_t count, size_t grain, const std::function<Status(size_t,size_t)>& fn,
                       size_t max_workers) {
  if (!count) return {};
  const size_t most=std::max(1u,std::thread::hardware_concurrency());
  // More pieces than threads, taken as threads finish: the cores differ in speed.
  const size_t pieces=std::clamp(count/std::max(grain,size_t(1)),size_t(1),8*most);
  if (pieces==1) return fn(0,count);
  const size_t each=count/pieces, extra=count%pieces;
  std::vector<Status> results(pieces);
  std::atomic<size_t> next{0};
  auto work=[&] {
    for (size_t p=next++;p<pieces;p=next++) {
      const size_t first=p*each+std::min(p,extra);
      results[p]=fn(first,first+each+(p<extra));
    }
  };
  using Work=decltype(work);
  const size_t workers=std::min({most,pieces,max_workers?max_workers:most});
  std::vector<pthread_t> threads;
  threads.reserve(workers-1);
  // std::thread ends the process without exceptions when no thread can be had; here the others do its share.
  for (size_t w=1;w<workers;++w) {
    pthread_t thread{};
    if (pthread_create(&thread,nullptr,[](void* shared)->void* { (*static_cast<Work*>(shared))(); return nullptr; },&work))
      break;
    threads.push_back(thread);
  }
  work();
  for (const pthread_t thread:threads) pthread_join(thread,nullptr);
  for (Status& result:results)
    if (!result) return std::move(result);
  return {};
}
}
