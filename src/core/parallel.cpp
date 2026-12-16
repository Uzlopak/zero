#include "core/parallel.hpp"

#include <algorithm>
#include <atomic>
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
  const auto work=[&] {
    for (size_t p=next++;p<pieces;p=next++) {
      const size_t first=p*each+std::min(p,extra);
      results[p]=fn(first,first+each+(p<extra));
    }
  };
  {
    std::vector<std::jthread> threads;
    const size_t workers=std::min({most,pieces,max_workers?max_workers:most});
    threads.reserve(workers-1);
    for (size_t w=1;w<workers;++w) threads.emplace_back(work);
    work();
  }
  for (Status& result:results)
    if (!result) return std::move(result);
  return {};
}
}
