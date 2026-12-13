// parallel_ranges: every index once, short ranges on the caller, the first failure returned.
#include "core/parallel.hpp"
#include "core/test_support.hpp"
#include <atomic>
#include <thread>
#include <vector>

int main() {
  using namespace zero;
  for (const size_t count:{size_t(0),size_t(1),size_t(7),size_t(1000)})
    for (const size_t grain:{size_t(0),size_t(1),size_t(3),size_t(5000)}) {
      std::vector<std::atomic<int>> seen(count);
      test_ok(parallel_ranges(count,grain,[&](size_t first,size_t last)->Status {
        if (first>=last || last>seen.size()) return failure("bad range");
        for (size_t i=first;i<last;++i) ++seen[i];
        return {};
      }));
      for (const auto& n:seen) test_require(n==1,"an index was not visited exactly once");
    }
  const auto caller=std::this_thread::get_id();
  test_ok(parallel_ranges(9,10,[&](size_t,size_t)->Status {
    return std::this_thread::get_id()==caller?Status{}:failure("a short range left the caller");
  }));
  const Status failed=parallel_ranges(1000,1,[](size_t first,size_t)->Status {
    return first==0?failure("first range"):Status{};
  });
  test_require(!failed && failed.error().message=="first range","a failure was lost");
  return 0;
}
