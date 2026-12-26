#include "runner/cache_trace.hpp"
#include "runner/disk_cache_files.hpp"
#include <atomic>
#include <format>
#include <iostream>
#include <semaphore>
#include <unistd.h>

// In this executable only, hold the writer before its first payload
// write so a fast filesystem cannot turn the pending lookup into a hit
// on a published file. All write and drain timings exclude the hold.
namespace {
std::binary_semaphore ready(0);
std::atomic<bool> hold=false;
}
extern "C" int __real_mkostemp(char*,int);
extern "C" int __wrap_mkostemp(char* path,int flags) {
  if (hold.exchange(false)) ready.acquire();
  return __real_mkostemp(path,flags);
}

namespace zero {
namespace {
using Clock=CacheTrace::Clock;
struct Release {
  bool active=true;
  void start() { if (std::exchange(active,false)) ready.release(); }
  ~Release() { start(); }
};

[[nodiscard]] Status measure(const std::string& path,uint64_t identity,const Checkpoint& a,const Checkpoint& b) {
  auto counters=std::make_shared<CheckpointMetrics>();
  ZERO_ASSIGN(cache,DiskCache::create(path,1ull<<30,counters));
  auto input=a.tokens;
  input.push_back(1);
  Release release;
  hold=true;
  auto start=Clock::now();
  ZERO_CHECK(cache->spill(identity,a));
  const auto stage=CacheTrace::elapsed(start);
  bool pending=false;
  start=Clock::now();
  ZERO_ASSIGN(hit,cache->find(identity,input,0,{},UINT64_MAX,&pending));
  const auto lookup=CacheTrace::elapsed(start);
  if (!hit || !pending || hit->tokens!=a.tokens) return failure("expected pending restore");
  hit.reset();
  start=Clock::now();
  ZERO_CHECK(cache->spill(identity,a));
  const auto duplicate=CacheTrace::elapsed(start);
  CacheTrace trace;
  CacheTrace::current=&trace;
  start=Clock::now();
  release.start();
  auto second=cache->spill(identity,b);
  CacheTrace::current=nullptr;
  ZERO_CHECK(second);
  const auto queued=CacheTrace::elapsed(start);
  start=Clock::now();
  ZERO_CHECK(cache->flush());
  const auto drain=CacheTrace::elapsed(start);
  if (!counters->disk_written_bytes || trace.disk_staging_bytes!=b.bytes())
    return failure("expected second publication");
  std::cout<<std::format(R"({{"kind":"spill","stage_ms":{},"pending_lookup_ms":{},"duplicate_ms":{},"queue_wait_ms":{},"second_spill_ms":{},"drain_ms":{},"staged_bytes":{},"written_bytes":{}}})",
      stage,lookup,duplicate,trace.disk_wait_ms,queued,drain,trace.disk_staging_bytes,counters->disk_written_bytes.load())<<'\n';
  return {};
}
[[nodiscard]] Status run(const std::string& source,std::string destination) {
  DiskFiles input;
  ZERO_CHECK(input.open(source,UINT64_MAX));
  if (input.entries.size()<2) return failure("need two GPU checkpoints");
  const auto a=input.entries[0],b=input.entries[1];
  if (a.identity!=b.identity || a.tokens==b.tokens) return failure("expected separate branches of one model");
  ZERO_ASSIGN(first,input.load(a,{}));
  ZERO_ASSIGN(second,input.load(b,{}));
  if (!first || !second) return failure("invalid spill input");
  destination+="/writer.XXXXXXXX";
  if (!mkdtemp(destination.data())) return failure("need writable benchmark directory",ErrorCode::io,errno);
  return measure(destination,a.identity,*first,*second);
}
}
}
int main(int argc,char** argv) {
  if (argc!=3) return 2;
  const auto status=zero::run(argv[1],argv[2]);
  if (!status) { std::cerr<<status.error().message<<'\n'; return 1; }
  return 0;
}
