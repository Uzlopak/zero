// parallel_ranges: every index once, short ranges on the caller, the first failure returned.
#include "core/parallel.hpp"
#include "core/test_support.hpp"
#include <atomic>
#include <set>
#include <sys/resource.h>
#include <sys/wait.h>
#include <thread>
#include <unistd.h>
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
  // Limiting I/O concurrency must preserve the partitioning of the work.
  std::vector<size_t> ends(256);
  test_ok(parallel_ranges(ends.size(),1,[&](size_t first,size_t last)->Status {
    ends[first]=last;
    return {};
  }));
  for (size_t limit:{1u,2u}) {
    std::vector<std::thread::id> owners(ends.size());
    test_ok(parallel_ranges(ends.size(),1,[&](size_t first,size_t last)->Status {
      if (first>=ends.size() || last!=ends[first]) return failure("worker limit changed the ranges");
      for (size_t i=first;i<last;++i) owners[i]=std::this_thread::get_id();
      return {};
    },limit));
    const std::set<std::thread::id> workers(owners.begin(),owners.end());
    test_require(!workers.contains(std::thread::id{}) && workers.size()<=limit,"worker limit or coverage");
    if (limit==1) test_require(workers.contains(caller),"a single worker left the caller");
  }
  test_ok(parallel_ranges(9,10,[&](size_t,size_t)->Status {
    return std::this_thread::get_id()==caller?Status{}:failure("a short range left the caller");
  }));
  const Status failed=parallel_ranges(1000,1,[](size_t first,size_t)->Status {
    return first==0?failure("first range"):Status{};
  });
  test_require(!failed && failed.error().message=="first range","a failure was lost");
  // With no thread to be had, the caller does all the work.
  const pid_t child=fork();
  test_require(child>=0,"fork");
  if (!child) {
    const rlimit one{1,1};
    setrlimit(RLIMIT_NPROC,&one);
    std::atomic<size_t> visited{0};
    const Status all=parallel_ranges(1000,1,[&](size_t first,size_t last)->Status { visited+=last-first; return {}; });
    _exit(all && visited==1000 ? 0 : 1);
  }
  int status=0;
  test_require(waitpid(child,&status,0)==child && WIFEXITED(status) && !WEXITSTATUS(status),"no new thread");
  return 0;
}
