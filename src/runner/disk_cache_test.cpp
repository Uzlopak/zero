#include "runner/disk_cache.hpp"
#include "runner/checkpoint_stream.hpp"
#include "core/test_support.hpp"
#include "runner/cache_trace.hpp"

#include <algorithm>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <sstream>
#include <semaphore>
#include <thread>
#include <sys/stat.h>
#include <unistd.h>

namespace {
std::binary_semaphore publishing(0),resume_writer(0);
std::atomic<bool> pause_publish=false,fail_publish=false;
}
extern "C" int __real_renameat2(int,const char*,int,const char*,unsigned);
extern "C" int __wrap_renameat2(int a,const char* from,int b,const char* to,unsigned flags) {
  if (pause_publish.exchange(false)) {
    publishing.release();
    resume_writer.acquire();
  }
  if (fail_publish.exchange(false)) { errno=ENOSPC; return -1; }
  return __real_renameat2(a,from,b,to,flags);
}

namespace {
using namespace zero;
namespace fs=std::filesystem;
using Tokens=std::vector<uint32_t>;
constexpr uint64_t id=0x456789abcdef01;
struct Scratch {
  std::string path;
  Scratch() {
    char name[]="/tmp/zero-disk-cache-XXXXXX";
    test_require(mkdtemp(name)!=nullptr,"temporary directory");
    path=name;
  }
  ~Scratch() { std::error_code ec;fs::remove_all(path,ec); }
};
std::shared_ptr<Checkpoint> sample(uint32_t token) {
  auto entry=std::make_shared<Checkpoint>();
  entry->tokens={1,token,3};
  auto segment=std::make_shared<Segment>();
  segment->to=3;
  segment->rows.push_back(test_value(HostBytes::create(32)));
  std::ranges::fill(segment->rows[0].span(),7);
  entry->segments.push_back(segment);
  entry->whole.push_back(test_value(HostBytes::create(256)));
  std::ranges::fill(entry->whole[0].span(),uint8_t(token));
  return entry;
}
std::vector<fs::path> files(const std::string& path) {
  std::vector<fs::path> result;
  for (const auto& entry:fs::directory_iterator(path))
    if (entry.path().extension()==".qzc") result.push_back(entry.path());
  return result;
}
// What the directory's limit counts: states and segments.
uint64_t total(const std::string& path) {
  uint64_t bytes=0;
  for (const auto& entry:fs::directory_iterator(path))
    if (entry.path().extension()==".qzc" || entry.path().extension()==".qzr") bytes+=fs::file_size(entry.path());
  return bytes;
}
void private_directory() {
  Scratch root;
  const auto path=root.path+"/disk";
  test_require(!DiskCache::create(path,0),"zero cap");
  auto cache=test_value(DiskCache::create(path,10000));
  test_require(!DiskCache::create(path,10000),"a shared directory cannot have two writers");
  struct stat st{};
  test_require(!stat(path.c_str(),&st) && (st.st_mode&0777)==0700,"private directory");
  cache.reset();
  const auto staged=path+"/.zero-stage-fQ1z3B.tmp.23Jj4Q";
  std::ofstream(staged)<<"interrupted";
  chmod(staged.c_str(),0600);
  fs::create_symlink(staged,path+"/zero-0000000000000000-Q89jPP.qzc");
  cache=test_value(DiskCache::create(path,10000));
  test_require(!fs::exists(staged) && fs::is_symlink(path+"/zero-0000000000000000-Q89jPP.qzc"),
               "interrupted private stage removed without following symlinks");
  cache.reset();
  fs::create_directory_symlink(path,root.path+"/link");
  test_require(!DiskCache::create(root.path+"/link",10000),"symlink is rejected");
  test_require(!chmod(path.c_str(),0755) && !DiskCache::create(path,10000),"shared permissions rejected");
}
void transfer() {
  Scratch root;
  auto cache=test_value(DiskCache::create(root.path,10000));
  auto a=sample(2);
  const Tokens input{1,2,3,4};
  CacheTrace trace;
  CacheTrace::current=&trace;
  test_ok(cache->spill(id,*a));
  CacheTrace::current=nullptr;
  test_require(trace.disk_staging_bytes==a->bytes(),"one independent heap copy for the disk writer");
  a->whole[0].data()[0]=99;
  a->segments[0]->rows[0].data()[0]=100;
  a.reset();
  test_require(!test_value(cache->find(id,Tokens{1,2,3},0)),"proper prefix only");
  test_require(!test_value(cache->find(id,input,3)),"skip past usable live state");
  test_require(!test_value(cache->find(id+1,input,0)),"other layout excluded");
  auto hit=test_value(cache->find(id,input,0));
  test_require(hit && hit->whole[0].data()[0]==2 && hit->segments[0]->rows[0].data()[0]==7,
               "the writer has independent rows and recurrent state");
  cache.reset();
  const auto saved=files(root.path);
  struct stat st{};
  test_require(saved.size()==1 && !stat(saved[0].c_str(),&st) && (st.st_mode&0777)==0600,"private file on shutdown");
  cache=test_value(DiskCache::create(root.path,10000));
  unsigned allocations=0;
  const HostAlloc reject=[&](size_t)->Result<std::shared_ptr<uint8_t>> {
    ++allocations;
    return failure("out of memory",ErrorCode::internal);
  };
  test_require(!test_value(cache->find(id,Tokens{1,8,3,4},0,reject)) && !allocations,"edited prompt reads no payload");
  test_require(!test_value(cache->find(id+1,input,0,reject)) && !allocations,"identity rejected before allocations");
  test_require(!cache->find(id,input,0,reject) && allocations==1,"failed allocation is recoverable");
  test_require(bool(test_value(cache->find(id,input,0))),"restart and retry");
  { std::fstream f(saved[0],std::ios::in|std::ios::out|std::ios::binary);f.seekp(-27,std::ios::end);f.put(char(0xaa)); }
  test_require(!test_value(cache->find(id,input,0)),"same-length corruption must miss");
  test_ok(cache->spill(id,*sample(2)));
  test_ok(cache->flush());
  test_require(bool(test_value(cache->find(id,input,0))),"can replace invalidated data");
  fs::resize_file(files(root.path).front(),20);
  cache.reset();
  cache=test_value(DiskCache::create(root.path,10000));
  test_require(!test_value(cache->find(id,input,0)),"truncated file ignored after restart");
}
void eviction() {
  Scratch root;
  const auto path=root.path;
  std::ofstream(path+"/unrelated")<<"keep";
  auto cache=test_value(DiskCache::create(path,10000));
  test_ok(cache->spill(id,*sample(2)));
  test_ok(cache->flush());
  const auto bytes=total(path);
  cache.reset();
  auto counters=std::make_shared<CheckpointMetrics>();
  cache=test_value(DiskCache::create(path,2*bytes,counters));
  test_ok(cache->spill(id,*sample(3)));
  test_ok(cache->flush());
  test_require(bool(test_value(cache->find(id,Tokens{1,2,3,4},0))),"touch oldest");
  test_ok(cache->spill(id,*sample(4)));
  test_ok(cache->flush());
  test_require(files(path).size()==2 && !test_value(cache->find(id,Tokens{1,3,3,4},0)),"LRU eviction");
  test_require(bool(test_value(cache->find(id,Tokens{1,2,3,4},0))),"touched entry survived");
  test_require(counters->disk_read_bytes==2*bytes && counters->disk_written_bytes==2*bytes &&
               counters->disk_evictions==1,"disk bytes and evictions count successful operations");
  test_require(fs::exists(path+"/unrelated"),"unrelated file preserved");
  cache.reset();
  cache=test_value(DiskCache::create(path,bytes-1));
  test_ok(cache->spill(id,*sample(5)));
  test_ok(cache->flush());
  test_require(files(path).empty(),"oversized singletons skipped and smaller cap honored on restart");
  auto pending=sample(1);
  pending->segments[0]->rows.clear();
  test_require(!cache->spill(id,*pending),"worker may never fetch GPU rows");
}

void in_flight() {
  Scratch root;
  const Tokens input{1,2,3,4};
  auto counters=std::make_shared<CheckpointMetrics>();
  auto cache=test_value(DiskCache::create(root.path,10000,counters));
  pause_publish=true;
  test_ok(cache->spill(id,*sample(2)));
  publishing.acquire();
  // Publication is blocked inside the filesystem. Neither an aborted
  // reader nor a duplicate sibling eviction should have to wait for it.
  bool pending=false;
  auto hit=test_value(cache->find(id,input,0,{},UINT64_MAX,&pending));
  test_require(hit && pending && !test_value(cache->find(id+1,input,0)),"pending read is layout scoped");
  hit.reset();
  test_ok(cache->spill(id,*sample(2)));
  resume_writer.release();
  test_ok(cache->flush());
  const auto saved=files(root.path);
  test_require(saved.size()==1 && counters->disk_written_bytes==total(root.path),
               "one publication for both siblings");

  const HostAlloc read=[&](size_t n)->Result<std::shared_ptr<uint8_t>> {
    test_require(!test_value(cache->find(id+1,input,0)),"no cache mutex during payload reads");
    return std::shared_ptr<uint8_t>(new uint8_t[n],std::default_delete<uint8_t[]>());
  };
  test_require(bool(test_value(cache->find(id,input,0,read))),"file remains readable after an abandoned restore");
  const auto capacity=total(root.path);
  cache.reset();
  cache=test_value(DiskCache::create(root.path,capacity));
  fail_publish=true;
  test_ok(cache->spill(id,*sample(3)));
  auto failed=cache->flush();
  test_require(!failed && failed.error().native_code==ENOSPC && files(root.path).size()==1 &&
               bool(test_value(cache->find(id,input,0))),
               "report failed publication and preserve existing entries");
  pause_publish=true;
  test_ok(cache->spill(id,*sample(3)));
  publishing.acquire();
  // The pending job is for another prefix. A duplicate of an already
  // published file must not wait behind it or requeue after eviction.
  test_ok(cache->spill(id,*sample(2)));
  std::jthread unload([owner=std::move(cache)]() mutable { owner.reset(); });
  resume_writer.release();
  unload.join();
  auto reopened=test_value(DiskCache::create(root.path,10000));
  test_require(bool(test_value(reopened->find(id,Tokens{1,3,3,4},0))) && files(root.path).size()==1,
               "unload drains a retried spill within the one-file limit");
  reopened.reset();
  cache=test_value(DiskCache::create(root.path,capacity));
  bool replaced=false;
  const HostAlloc replace=[&](size_t n)->Result<std::shared_ptr<uint8_t>> {
    if (!std::exchange(replaced,true)) {
      test_ok(cache->spill(id,*sample(4)));
      test_ok(cache->flush());
    }
    return std::shared_ptr<uint8_t>(new uint8_t[n],std::default_delete<uint8_t[]>());
  };
  const Tokens original{1,3,3,4};
  auto live=test_value(cache->find(id,original,0,replace));
  test_require(replaced && live && live->whole[0].data()[0]==3 &&
               !test_value(cache->find(id,original,0)) && test_value(cache->find(id,Tokens{1,4,3,4},0)),
               "an open reader survives eviction without resurrecting its index entry");
}

// The start cache is a second DiskCache in its own directory: anchors are written once and survive a restart.
void start_cache() {
  Scratch root;
  auto counters=std::make_shared<CheckpointMetrics>();
  auto cache=test_value(DiskCache::create(root.path,10000,counters));
  const auto anchor=sample(2);
  test_require(!cache->holds(id,anchor->tokens),"nothing written yet");
  test_ok(cache->spill(id,*anchor));
  test_require(cache->holds(id,anchor->tokens) && !cache->holds(id+1,anchor->tokens) &&
               !cache->holds(id,sample(3)->tokens),"pending write is held for its identity and tokens only");
  test_ok(cache->flush());
  const auto written=counters->disk_written_bytes.load();
  test_ok(cache->spill(id,*sample(2)));
  test_ok(cache->flush());
  test_require(counters->disk_written_bytes==written && files(root.path).size()==1,"same tokens are not rewritten");
  cache.reset();
  cache=test_value(DiskCache::create(root.path,10000));
  test_require(cache->holds(id,anchor->tokens),"held after reopening");
  test_require(bool(test_value(cache->find(id,Tokens{1,2,3,4},0))),"hit after reopening");
  test_require(!test_value(cache->find(id+1,Tokens{1,2,3,4},0)),"wrong identity is a miss");
  test_require(!test_value(cache->find(id,Tokens{1,9,3,4},0)),"other tokens are a miss");
  // An anchor larger than the whole limit is not written and displaces nothing.
  const auto bytes=total(root.path);
  cache.reset();
  cache=test_value(DiskCache::create(root.path,bytes));
  auto large=sample(7);
  large->whole[0]=test_value(HostBytes::create(4096));
  test_ok(cache->spill(id,*large));
  test_ok(cache->flush());
  test_require(files(root.path).size()==1 && !cache->holds(id,large->tokens) && cache->holds(id,anchor->tokens),
               "an oversized anchor is skipped and the stored one kept");
  // A damaged file is deleted and reported once; later lookups are quiet misses.
  test_ok(cache->spill(id,*anchor));
  test_ok(cache->flush());
  const auto damaged=files(root.path).front();
  {
    std::fstream file(damaged,std::ios::in|std::ios::out|std::ios::binary);
    file.seekp(-20,std::ios::end);
    file.put('\x55');
  }
  std::ostringstream log;
  auto* previous=std::cerr.rdbuf(log.rdbuf());
  const auto first=cache->find(id,Tokens{1,2,3,4},0);
  const auto second=cache->find(id,Tokens{1,2,3,4},0);
  std::cerr.rdbuf(previous);
  test_require(first && !*first && second && !*second && !fs::exists(damaged),"a damaged file is a miss and is deleted");
  const auto text=log.str();
  test_require(std::ranges::count(text,'\n')==1 && text.find(damaged.string())!=std::string::npos,
               "the damaged file is named once");
  test_ok(cache->spill(id,*anchor));
  test_ok(cache->flush());
  // A file removed after it was indexed is a miss, not an error.
  fs::remove(files(root.path).front());
  const auto gone=cache->find(id,Tokens{1,2,3,4},0);
  test_require(gone && !*gone,"a removed file is a miss");
  test_require(!cache->holds(id,anchor->tokens),"a removed file is forgotten, so the anchor is written again");
}
// Anchors are streamed from their buffers on the calling thread: no whole copy, and any failure leaves no file.
StreamCheckpoint streamed(const Checkpoint& entry, bool* broken=nullptr) {
  StreamCheckpoint out{entry.tokens,entry.draft_position,entry.end,{},{}};
  for (const auto& segment:entry.segments) {
    StreamSegment part{segment->from,segment->to,{}};
    for (const auto& rows:segment->rows) {
      const auto source=rows.span();
      part.rows.push_back({source.size(),{},[=](size_t offset,std::span<uint8_t> chunk)->Status {
        if (broken && *broken) return failure("injected copy failure");
        std::memcpy(chunk.data(),source.data()+offset,chunk.size());
        return {};
      }});
    }
    out.segments.push_back(std::move(part));
  }
  for (const auto& buffer:entry.whole) out.whole.push_back({buffer.size(),buffer.span(),{}});
  return out;
}
size_t staged(const std::string& path) {
  size_t count=0;
  for (const auto& entry:fs::directory_iterator(path)) count+=entry.path().filename().string().starts_with(".zero-stage");
  return count;
}
void streamed_store() {
  Scratch root;
  auto cache=test_value(DiskCache::create(root.path,10000));
  const auto stages=staged(root.path);
  bool broken=true;
  const auto anchor=sample(2);
  test_require(!cache->store(id,streamed(*anchor,&broken)) && files(root.path).empty() && staged(root.path)<=stages &&
               !cache->holds(id,anchor->tokens),"a failed copy stores nothing and leaves no stage behind");
  broken=false;
  test_ok(cache->store(id,streamed(*anchor,&broken)));
  test_require(files(root.path).size()==1 && cache->holds(id,anchor->tokens) && staged(root.path)<=stages,"stored once");
  const auto bytes=total(root.path);
  test_ok(cache->store(id,streamed(*anchor)));
  test_require(files(root.path).size()==1,"the same tokens are not stored again");
  const auto hit=test_value(cache->find(id,Tokens{1,2,3,4},0));
  test_require(hit && std::ranges::equal(hit->whole[0].span(),anchor->whole[0].span()) &&
               std::ranges::equal(hit->segments[0]->rows[0].span(),anchor->segments[0]->rows[0].span()),"read back exactly");
  cache.reset();
  cache=test_value(DiskCache::create(root.path,bytes));
  auto large=sample(7);
  large->whole[0]=test_value(HostBytes::create(4096));
  test_ok(cache->store(id,streamed(*large)));
  test_require(files(root.path).size()==1 && !cache->holds(id,large->tokens),"an oversized anchor is skipped");
  test_ok(cache->spill(id,*sample(3)));
  test_ok(cache->flush());
  test_require(files(root.path).size()==1 && cache->holds(id,sample(3)->tokens),"store and spill share the directory limit");
}
void disk_only() {
  Scratch root;
  CheckpointStore no_ram({0,0});
  auto cache=test_value(DiskCache::create(root.path,16u<<20));
  auto prefix=sample(2);
  no_ram.add(prefix);
  test_ok(cache->spill(id,*prefix));
  prefix.reset();
  test_ok(cache->flush());
  const Tokens input{1,2,3,4,5};
  test_require(!no_ram.find(input) && bool(test_value(cache->find(id,input,0))),"disk-only lookup");
  auto longer=sample(2);
  longer->tokens.push_back(4);
  longer->segments[0]->to=4;
  longer->whole[0]=test_value(HostBytes::create(5u<<20));
  std::ranges::fill(longer->whole[0].span(),7);
  test_ok(cache->spill(id,*longer));
  test_ok(cache->flush());
  auto hit=test_value(cache->find(id,input,0));
  test_require(hit && hit->tokens==longer->tokens,"longest matching state");
  test_require(!test_value(cache->find(id,input,3)),"one token cannot pay for a five MiB restore");
  test_require(!test_value(cache->find(id,input,0,{},1)),"no headroom for a restore");
  for (const auto& file:files(root.path))
    if (fs::file_size(file)>(5u<<20)) fs::resize_file(file,50);
  hit=test_value(cache->find(id,input,0));
  test_require(hit && hit->tokens.size()==3,"corrupt long entry falls back to intact boundary");
  cache.reset();
  cache=test_value(DiskCache::create(root.path,16u<<20));
  hit=test_value(cache->find(id,Tokens{1,2,3,9,10},0));
  test_require(hit && hit->tokens.size()==3,"edited tool reply can reuse a prior checkpoint");
}
}
int main() {
  in_flight();
  private_directory();
  transfer();
  eviction();
  disk_only();
  start_cache();
  streamed_store();
  return 0;
}
