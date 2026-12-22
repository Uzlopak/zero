// Segments shared between states, writes that never wait, and listing and removing what is stored.
#include "runner/disk_cache.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <ctime>
#include <iostream>
#include <sstream>
#include <filesystem>
#include <fstream>
#include <sys/stat.h>
#include <unistd.h>

namespace {
using namespace zero;
namespace fs=std::filesystem;
using Tokens=std::vector<uint32_t>;
constexpr uint64_t id=0xabc;
constexpr size_t row=1000;

struct Scratch {
  std::string path;
  Scratch() {
    char name[]="/tmp/zero-disk-chain-XXXXXX";
    test_require(mkdtemp(name)!=nullptr,"temporary directory");
    path=name;
  }
  ~Scratch() { std::error_code ec;fs::remove_all(path,ec); }
};
// A checkpoint of one more turn: the earlier segments and one of its own.
std::shared_ptr<Checkpoint> turn(const Checkpoint* earlier, Tokens more, uint8_t recurrent=1) {
  auto entry=std::make_shared<Checkpoint>();
  if (earlier) { entry->tokens=earlier->tokens; entry->segments=earlier->segments; }
  auto segment=std::make_shared<Segment>();
  segment->from=uint32_t(entry->tokens.size());
  entry->tokens.insert(entry->tokens.end(),more.begin(),more.end());
  segment->to=uint32_t(entry->tokens.size());
  segment->rows.push_back(test_value(HostBytes::create(more.size()*row)));
  std::ranges::fill(segment->rows[0].span(),uint8_t(more[0]));
  entry->segments.push_back(segment);
  entry->whole.push_back(test_value(HostBytes::create(256)));
  std::ranges::fill(entry->whole[0].span(),recurrent);
  return entry;
}
size_t count(const std::string& path, const char* extension) {
  size_t n=0;
  for (const auto& file:fs::directory_iterator(path)) n+=file.path().extension()==extension;
  return n;
}
uint64_t total(const std::string& path) {
  uint64_t n=0;
  for (const auto& file:fs::directory_iterator(path))
    if (file.path().extension()==".qzc" || file.path().extension()==".qzr") n+=fs::file_size(file.path());
  return n;
}
Tokens then(Tokens tokens) { tokens.push_back(999); return tokens; }

void shared_segments() {
  Scratch root;
  auto counters=std::make_shared<CheckpointMetrics>();
  auto cache=test_value(DiskCache::create(root.path,1u<<20,counters));
  const auto one=turn(nullptr,{1,2,3,4}), two=turn(one.get(),{5,6},2);
  test_value(cache->offer(id,*one));
  test_ok(cache->flush());
  const auto first=total(root.path);
  test_value(cache->offer(id,*two));
  test_ok(cache->flush());
  test_require(count(root.path,".qzc")==2 && count(root.path,".qzr")==2,"the shared segment is stored once");
  test_require(total(root.path)-first<first && counters->disk_written_bytes==total(root.path),"only new rows are written");
  const auto hit=test_value(cache->find(id,then(two->tokens),0));
  test_require(hit && hit->tokens==two->tokens && hit->segments.size()==2 && hit->segments[0]->rows[0].data()[0]==1 &&
               hit->segments[1]->rows[0].data()[0]==5 && hit->whole[0].data()[0]==2,"restored across two segments");
  // A continuation of what was loaded reuses its files, across a restart too.
  cache.reset();
  cache=test_value(DiskCache::create(root.path,1u<<20));
  const auto back=test_value(cache->find(id,then(two->tokens),0));
  test_require(bool(back),"after a restart");
  test_value(cache->offer(id,*turn(back.get(),{7,8},3)));
  test_ok(cache->flush());
  test_require(count(root.path,".qzr")==3,"loaded segments are not written again");

  // The write-through state two generations back goes; rows the others need stay.
  test_value(cache->offer(id,*turn(two.get(),{9},4),UINT64_MAX,one->tokens));
  test_ok(cache->flush());
  test_require(!cache->holds(id,one->tokens) && cache->holds(id,two->tokens),"superseded state removed");
  test_require(bool(test_value(cache->find(id,then(two->tokens),0))),"its rows are still there");
}

void damage_and_leftovers() {
  Scratch root;
  auto cache=test_value(DiskCache::create(root.path,1u<<20));
  const auto one=turn(nullptr,{1,2,3,4}), two=turn(one.get(),{5,6});
  test_value(cache->offer(id,*one));
  test_ok(cache->flush());
  test_value(cache->offer(id,*two));
  test_ok(cache->flush());
  for (const auto& file:fs::directory_iterator(root.path))
    if (file.path().extension()==".qzr" && fs::file_size(file.path())<3000) {
      std::fstream out(file.path(),std::ios::in|std::ios::out|std::ios::binary);
      out.seekp(-20,std::ios::end);
      out.put('\x5a');
    }
  const auto hit=test_value(cache->find(id,then(two->tokens),0));
  test_require(hit && hit->tokens==one->tokens && count(root.path,".qzr")==1 && count(root.path,".qzc")==1,
               "a damaged segment takes its states; the shorter one still works");
  cache.reset();
  for (const auto& file:fs::directory_iterator(root.path))
    if (file.path().extension()==".qzr") fs::remove(file.path());
  cache=test_value(DiskCache::create(root.path,1u<<20));
  test_require(!count(root.path,".qzc"),"a state without its segment is removed at startup");
  cache.reset();
  std::ofstream(root.path+"/zero-seg-0123456789abcdef.qzr")<<"orphan";
  test_require(!chmod((root.path+"/zero-seg-0123456789abcdef.qzr").c_str(),0600),"private");
  cache=test_value(DiskCache::create(root.path,1u<<20));
  test_require(!count(root.path,".qzr"),"a segment no state names is removed at startup");
}

void list_and_remove() {
  Scratch root;
  auto cache=test_value(DiskCache::create(root.path,1u<<20));
  const auto one=turn(nullptr,{1,2,3,4}), two=turn(one.get(),{5,6}), fork=turn(one.get(),{7}), other=turn(nullptr,{8,9});
  for (const auto& entry:{one,two,fork,other}) {
    test_value(cache->offer(id,*entry));
    test_ok(cache->flush());
  }
  auto rows=cache->rows();
  test_require(rows.size()==3 && cache->limit()==1u<<20 && cache->used()==total(root.path),"a row is a chain");
  uint64_t listed=0;
  for (const auto& r:rows) listed+=r.bytes;
  test_require(listed<cache->used(),"shared rows are not counted as freeable");
  const auto longest=std::ranges::find(rows,two->tokens,&DiskRow::tokens);
  test_require(longest!=rows.end(),"the longest state names the row");
  const auto before=cache->used(), freed=longest->bytes;
  uint64_t seen=0;
  test_require(cache->removed_since(seen).empty(),"nothing removed yet");
  test_ok(cache->remove(*longest));
  test_require(cache->used()==before-freed && cache->rows().size()==2 && !cache->holds(id,two->tokens) &&
               bool(test_value(cache->find(id,then(fork->tokens),0))),"its own files go, shared ones stay");
  const auto gone=cache->removed_since(seen);
  test_require(gone.size()==1 && gone[0].identity==id && gone[0].tokens==two->tokens && cache->removed_since(seen).empty(),
               "owners learn what was removed, once");
  // What held the removed rows in memory is not written back.
  test_value(cache->offer(id,*two));
  test_ok(cache->spill(id,*two));
  test_ok(cache->flush());
  test_require(!cache->holds(id,two->tokens),"a removed conversation is not written back");
}

// Unused for longer than the limit means gone: at startup, at a write and at a lookup. Use of the RAM copy counts.
void age_limit() {
  Scratch root;
  constexpr int64_t day=86400;
  int64_t later=0;
  DiskPolicy policy;
  policy.max_age=30*day;
  policy.now=[&] { return int64_t(std::time(nullptr))+later; };
  auto cache=test_value(DiskCache::create(root.path,1u<<20,{},policy));
  const auto old=turn(nullptr,{1,2,3,4}), used=turn(nullptr,{5,6,7,8});
  for (const auto& entry:{old,used}) {
    test_value(cache->offer(id,*entry));
    test_ok(cache->flush());
  }
  later=20*day;
  cache->touch(id,used->tokens);  // restored from RAM
  later=40*day;
  test_require(!test_value(cache->find(id,then(old->tokens),0)) && cache->rows().size()==1 &&
               count(root.path,".qzc")==1 && count(root.path,".qzr")==1,"only what was used within the limit stays");
  cache.reset();
  policy.now=[&] { return int64_t(std::time(nullptr))+100*day; };
  cache=test_value(DiskCache::create(root.path,1u<<20,{},policy));
  test_require(!count(root.path,".qzc") && !count(root.path,".qzr") && !cache->used(),"expired at startup");
}

// A write that would leave the filesystem with less than the reserve is skipped, said once, and deletes nothing.
void free_space() {
  Scratch root;
  uint64_t available=1u<<20;
  DiskPolicy policy;
  policy.keep_free=100000;
  policy.free_bytes=[&] { return available; };
  auto cache=test_value(DiskCache::create(root.path,1u<<20,{},policy));
  const auto one=turn(nullptr,{1,2,3,4});
  test_value(cache->offer(id,*one));
  test_ok(cache->flush());
  available=101000;  // the reserve and 1000 bytes: less than the next write
  std::ostringstream log;
  auto* previous=std::cerr.rdbuf(log.rdbuf());
  for (const auto& entry:{turn(one.get(),{5,6}),turn(one.get(),{7,8})}) {
    test_value(cache->offer(id,*entry));
    test_ok(cache->flush());
  }
  std::cerr.rdbuf(previous);
  const auto text=log.str();
  test_require(count(root.path,".qzc")==1 && count(root.path,".qzr")==1 && cache->holds(id,one->tokens),
               "nothing written, nothing deleted");
  test_require(std::ranges::count(text,'\n')==1 && text.contains("free"),"said once: "+text);
  available=1u<<20;
  test_value(cache->offer(id,*turn(one.get(),{5,6})));
  test_ok(cache->flush());
  test_require(count(root.path,".qzc")==2,"written again once there is room");
}

// A conversation shorter than the minimum is faster to read again than worth a state file.
void minimum_size() {
  Scratch root;
  DiskPolicy policy;
  policy.min_tokens=4;
  auto cache=test_value(DiskCache::create(root.path,1u<<20,{},policy));
  const auto small=turn(nullptr,{1,2,3}), enough=turn(nullptr,{5,6,7,8});
  test_require(cache->min_tokens()==4 && !test_value(cache->offer(id,*small)),"too short to queue");
  test_ok(cache->spill(id,*small));
  test_ok(cache->flush());
  test_require(!count(root.path,".qzc") && !count(root.path,".qzr"),"nothing written");
  test_require(test_value(cache->offer(id,*enough)),"long enough");
  test_ok(cache->flush());
  test_require(count(root.path,".qzc")==1,"written");
}
}

int main() {
  minimum_size();
  age_limit();
  free_space();
  shared_segments();
  damage_and_leftovers();
  list_and_remove();
}
