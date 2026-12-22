#include "runner/checkpoint_pool.hpp"
#include "runner/checkpoints.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <array>
#include <filesystem>
#include <fstream>

namespace {
using namespace zero;
using Tokens=std::vector<uint32_t>;

HostBytes bytes(size_t count, uint8_t value) {
  auto out=test_value(HostBytes::create(count));
  std::ranges::fill(out.span(),value);
  return out;
}
std::shared_ptr<Segment> segment(uint32_t from, uint32_t to, size_t size) {
  auto out=std::make_shared<Segment>();
  out->from=from;
  out->to=to;
  out->rows.push_back(bytes(size,uint8_t(to)));
  return out;
}
std::shared_ptr<const Checkpoint> checkpoint(Tokens tokens, std::vector<std::shared_ptr<Segment>> segments={},
                                             size_t whole=100, bool end=false) {
  auto out=std::make_shared<Checkpoint>();
  out->tokens=std::move(tokens);
  out->segments=std::move(segments);
  out->whole.push_back(bytes(whole,7));
  out->end=end;
  return out;
}
Tokens run(uint32_t count, uint32_t first=0) {
  Tokens out(count);
  for (uint32_t i=0;i<count;++i) out[i]=first+i;
  return out;
}

void retention() {
  const auto make=[](uint32_t n,CheckpointRetention policy={},uint32_t first=0){
    auto entry=std::make_shared<Checkpoint>();
    entry->tokens=run(n,first);
    entry->segments={segment(0,n,10)};
    entry->retention=policy;
    return entry;
  };
  CheckpointStore a({8,20}),b({8,20});
  CheckpointPool pool(20);
  pool.measure_peak();
  const auto left=pool.attach(a),right=pool.attach(b);
  test_require(pool.add(left,make(4)) && pool.add(right,make(8,{.optional=true},1)) &&
               pool.add(left,make(6)) && b.entries().empty() && a.entries().size()==2,
               "the optional tail goes before an older required checkpoint across slots");
  test_require(!pool.add(right,make(7,{.optional=true},2)) && a.entries().size()==2,
               "optional snapshots cannot evict useful entries");
  pool.detach(left);
  pool.detach(right);
  test_require(pool.peak_bytes()==20 && !pool.usage().realized,"peak counts retained allocations before release");
  CheckpointStore single({2,20});
  single.add(make(4));
  single.add(make(8,{.optional=true}));
  single.add(make(9));
  test_require(single.entries().front()->tokens.size()==4 && single.entries().back()->tokens.size()==9,
               "single-slot count pressure evicts an optional entry first");

  for (const bool grouped:{false,true}) {
    CheckpointStore path({32,500});
    CheckpointPool group(500);
    auto slot=group.attach(path);
    auto add=[&](uint32_t n,CheckpointRetention policy={},uint32_t first=0) {
      auto entry=make(n,policy,first);
      if (grouped) test_require(group.add(slot,std::move(entry)),"pooled admission");
      else path.add(std::move(entry));
    };
    add(8);
    add(9,{.fork=true});
    add(10);
    add(11,{},1);
    add(12);
    auto reader=path.entries().back();
    add(13,{.interval=8});
    const auto has=[&](size_t n) {
      return std::ranges::any_of(path.entries(),[&](const auto& e){return e->tokens.size()==n;});
    };
    test_require(has(8) && has(9) && !has(10) && has(11) && has(12) && has(13),
                 "keep root, known fork, unrelated path, reader and newest boundary");
    reader.reset();
    add(17,{.cap=3});
    test_require(has(8) && has(9) && has(11) && !has(12) && !has(13) && has(17),
                 "soft cap removes old intermediates only on the active path");
    group.detach(slot);
  }
}

void anchors() {
  const auto make=[](uint32_t n,CheckpointRetention policy={}){
    auto entry=std::make_shared<Checkpoint>();
    entry->tokens=run(n);
    entry->segments={segment(0,n,10)};
    entry->retention=policy;
    return entry;
  };
  const auto sizes=[](const CheckpointStore& store){
    std::vector<size_t> out;
    for (const auto& e:store.entries()) out.push_back(e->tokens.size());
    return out;
  };
  // Count pressure: optional, then the least recently used non-anchor, anchors last.
  CheckpointStore store({3,1000});
  store.add(make(4,{.anchor=true}));
  store.add(make(5));
  store.add(make(6,{.optional=true}));
  store.add(make(7));
  test_require(sizes(store)==std::vector<size_t>({4,5,7}),"optional entry evicted before the anchor");
  store.add(make(8));
  test_require(sizes(store)==std::vector<size_t>({4,7,8}),"the oldest non-anchor goes before the older anchor");
  CheckpointStore only({2,1000});
  only.add(make(4,{.anchor=true}));
  only.add(make(5,{.anchor=true}));
  only.add(make(6,{.anchor=true}));
  test_require(sizes(only)==std::vector<size_t>({5,6}),"an all-anchor store still evicts, oldest first");
  // Only the most recently used anchor is protected; an older one is an ordinary entry.
  CheckpointStore two({2,1000});
  two.add(make(4,{.anchor=true}));
  two.add(make(5));
  two.add(make(6,{.anchor=true}));
  test_require(sizes(two)==std::vector<size_t>({5,6}),"an older anchor goes before an ordinary entry");
  // Under memory pressure an anchor is taken as an ordinary checkpoint: not protected, not written.
  test_require(anchor_fits(100,200,50) && anchor_fits(100,150,50),"room for the anchor and the reserve");
  test_require(!anchor_fits(100,149,50) && !anchor_fits(100,0,0) && !anchor_fits(UINT64_MAX,UINT64_MAX,1),
               "no anchor under pressure, with unknown memory, or on overflow");
  CheckpointStore bytes({8,25});
  bytes.add(make(4,{.anchor=true}));
  bytes.add(make(5));
  bytes.add(make(6));
  test_require(sizes(bytes)==std::vector<size_t>({4,6}),"byte pressure also keeps the anchor");
  // A path rule never prunes an anchor in the middle of the path.
  CheckpointStore path({16,1000});
  path.add(make(8));
  path.add(make(9,{.anchor=true}));
  path.add(make(10));
  path.add(make(17,{.cap=2}));
  const auto has=[&](size_t n){return std::ranges::contains(sizes(path),n);};
  test_require(has(8) && has(9) && !has(10) && has(17),"redundant() holds the anchor");
  path.add(make(20,{.interval=8}));
  test_require(has(9) && !has(17) && has(20),"an interval boundary prunes around the anchor, never it");
}

void surviving_kv() {
  CheckpointRegistry index;
  CheckpointPool pool(130);
  pool.rank(serve::EvictionPolicy::recurrent_rebuild,1);
  CheckpointStore a,b;
  const auto left=pool.attach(a),right=pool.attach(b);
  auto kv=segment(0,4,20);
  auto state=checkpoint(run(4),{kv});
  test_require(pool.add(left,state) && pool.add(right,state),"shared state before eviction");
  index.remember(27,state);
  state.reset();
  test_require(pool.evict() && pool.usage().realized==20 && !index.find(27,run(5),0) &&
               !pool.find(left,run(5),0) && !pool.find(right,run(5),0),
               "live KV rows alone are never a recurrent restore boundary");
  kv.reset();
  test_require(!pool.usage().realized,"last active KV reader releases the remaining storage");
  pool.detach(left);
  pool.detach(right);
}

// One anchor restored by two slots (--parallel): charged once and kept while both slots add checkpoints.
void shared_anchor() {
  CheckpointStore a({4,1000}),b({4,1000});
  CheckpointPool pool(360);
  const auto left=pool.attach(a), right=pool.attach(b);
  auto made=std::make_shared<Checkpoint>(*checkpoint({1},{segment(0,1,20)}));
  made->retention.anchor=true;
  const std::shared_ptr<const Checkpoint> anchor=made;
  test_require(pool.add(left,anchor),"the anchor is kept");
  {
    auto entry=pool.find(left,Tokens{1,5},0);
    test_require(entry==anchor && pool.add(right,entry) && pool.usage().realized==120,"a sibling restore shares the anchor");
  }
  for (uint32_t t=2;t<8;++t)
    test_require(pool.add(t%2?left:right,checkpoint({t},{segment(0,1,20)})),"ordinary checkpoints are kept");
  test_require(std::ranges::contains(a.entries(),anchor) && std::ranges::contains(b.entries(),anchor) &&
               pool.usage().realized==360,"both slots keep the anchor under pressure");
  pool.detach(right);
  pool.detach(left);
}

void pooled() {
  auto metrics=std::make_shared<CheckpointMetrics>();
  CheckpointStore a({3,240},{},metrics),b({1,240},{},metrics);
  CheckpointPool pool(240);
  Tokens spills;
  const auto left=pool.attach(a);
  const auto right=pool.attach(b,[&](const Checkpoint& e){spills.push_back(e.tokens.front());});
  auto make=[](uint32_t t){return checkpoint({t},{segment(0,1,20)});};
  test_require(pool.add(left,make(1)) && pool.add(left,make(2)) && pool.usage().realized==240,
               "a busy slot can borrow the full group budget");
  {
    auto entry=pool.find(left,Tokens{1,7},0);
    test_require(entry && pool.add(right,entry) && pool.add(right,entry) &&
                 pool.usage().realized==240 && b.entries().size()==1,"duplicate sibling restore charged once");
  }
  test_require(pool.add(left,make(3)) && !pool.find(left,Tokens{2,7},0) && metrics->ram_evictions==1,
               "a local hit refreshed the global LRU");
  test_require(pool.add(right,a.entries().back()) && b.entries().size()==1 && spills==Tokens{1} &&
               pool.usage().realized==240,"per-slot eviction leaves the sibling owner charged");
  test_require(pool.add(left,make(4)) && b.entries().front()->tokens==Tokens{3},"oldest membership across slots");
  test_require(pool.add(left,make(5)) && b.entries().empty() && spills==Tokens{1,3} &&
               pool.usage().realized==240,"evict across slots and spill through the owner");
  test_require(!pool.add(left,checkpoint({7},{segment(0,1,20)},221)) && a.entries().size()==2,
               "oversize admission cannot purge the cache");
  pool.detach(right);
  pool.detach(left);
  test_require(!pool.usage().realized,"detach releases all store references");

  auto shared=segment(0,1,20);
  test_require(pool.attach(a)==left,"slot can be reused after detach");
  test_require(pool.add(left,checkpoint({1},{shared},100,true)) &&
               pool.add(left,checkpoint({1,2},{shared,segment(1,2,10)},100,true)) &&
               a.entries().size()==1 && pool.usage().realized==130,"replace shorter ends before charging");
  test_require(pool.add(left,checkpoint({1,3},{shared,segment(1,2,10)})) &&
               pool.usage().realized==240,"common segment charged once");
  pool.detach(left);
  test_require(pool.usage().realized==20,"live rows charged until their last owner leaves");
  shared.reset();
  auto part=segment(0,1,100);
  part->rows.front()=test_value(part->rows.front().slice(5,2));
  CheckpointStore single;
  const auto id=pool.attach(single);
  test_require(pool.add(id,checkpoint({1},{part})) && pool.usage().realized==200,
               "a two-byte slice retains its entire allocation");
  pool.detach(id);
  // A visual backup can't be evicted to make room for a text capture.
  CheckpointPool mixed(240);
  CheckpointStore text({1,240});
  auto index=mixed.attach(text);
  auto visual=test_value(mixed.reserve_visual(120));
  test_require(mixed.add(index,make(6)) && !mixed.add(index,checkpoint({7},{segment(0,1,21)})) &&
               text.entries().size()==1 && text.entries().front()->tokens==Tokens{6},
               "reject before evicting when a visual reservation makes a candidate impossible");
  visual.cancel();
  auto overlap=segment(0,1,110);
  overlap->rows.push_back(test_value(overlap->rows.front().slice(10,100)));
  test_require(mixed.add(index,checkpoint({9},{overlap})) && mixed.usage().realized==210,
               "overlapping slices fit when their unique backing fits");
  mixed.detach(index);
  CheckpointPool off(0);
  test_require(!off.add(off.attach(a),make(1)) && a.entries().empty(),"zero RAM keeps no entries");
}

void registry(bool tree) {
  CheckpointRegistry ram;
  if (tree) ram.index_layout(27);
  auto metrics=std::make_shared<CheckpointMetrics>();
  CheckpointStore owner({2,300},{},metrics);
  const auto input=run(9);
  auto short_entry=checkpoint(run(4),{segment(0,4,30)});
  auto longer=checkpoint(run(8),{segment(0,8,50)});
  auto lazy=segment(0,8,50);
  lazy->rows.clear();
  auto pending=checkpoint(run(8),{lazy});
  ram.remember(27,pending);
  test_require(!ram.find(27,input,0),"never share live GPU rows");
  auto compacted=checkpoint(run(8),{segment(1,8,50)});
  auto truncated=checkpoint(run(8),{segment(0,7,50)});
  ram.remember(27,compacted);
  ram.remember(27,truncated);
  test_require(!ram.find(27,input,0),"a registry ignores missing initial or final KV rows");
  for (const auto& entry:{short_entry,longer}) {
    owner.add(entry);
    ram.remember(27,entry);
  }
  test_require(ram.find(27,input,0)==longer && ram.find(27,run(8),0)==short_entry,
               "longest proper immutable prefix");
  test_require(!ram.find(27,input,8) && !ram.find(28,input,0) && !ram.find(27,run(9,1),0),
               "respect live state, layout and token identity");
  auto collision=run(9); collision[7]^=1;
  test_require(ram.find(27,collision,0)==short_entry, "same first token and divergent span cannot alias");
  ram.remember(28,longer);
  test_require(ram.find(28,input,0)==longer,"unindexed layouts still use their own snapshots");
  {
    const auto unrelated=run(9,1);
    SharedCheckpointProbe miss(unrelated);
    const auto owners=longer.use_count();
    test_require(ram.probe(27,miss)==0 && longer.use_count()==owners,"an unrelated prompt pins no snapshots");
    SharedCheckpointProbe view(input),shorter{std::span(input).first(8)};
    test_require(ram.probe(27,view)==8 && ram.probe(27,shorter)==4,"proper shared prefix for each admission");
    test_require(ram.probe(29,view)==0,"shared admission isolates layouts");
    CheckpointRegistry other;
    test_require(other.probe(27,shorter)==0,"different registries cannot reuse a probe");
  }
  short_entry.reset();longer.reset();
  test_require(owner.bytes()==280 && owner.evict() && owner.evict() && !ram.find(27,input,0),
               "the registry never pins evicted bytes");
  SharedCheckpointProbe after(input);
  test_require(ram.probe(27,after)==0,"next admission cannot see evicted or lazy checkpoints");
  test_require(!owner.evict() && metrics->ram_evictions==2,"only successful RAM evictions count");
}

// One allocation serves several buffers; it goes back to where it came from when the last of them does.
void blocks() {
  uint32_t made=0, freed=0;
  const HostAlloc counting=[&](size_t size) -> Result<std::shared_ptr<uint8_t>> {
    ++made;
    return std::shared_ptr<uint8_t>(new uint8_t[size],[&](uint8_t* data) { ++freed; delete[] data; });
  };
  {
    const std::array<size_t,3> sizes{5,0,7};
    auto block=test_value(host_block(sizes,counting));
    test_require(made==1 && block.size()==3 && block[0].size()==5 && block[1].size()==0 && block[2].size()==7,"one allocation, sliced");
    test_require(block[2].data()==block[0].data()+5,"back to back");
    const HostBytes last=std::move(block[2]);
    block.clear();
    test_require(freed==0 && last.size()==7,"held while a slice lives");
  }
  test_require(freed==1,"freed with the last slice");
  const HostAlloc refusing=[](size_t) -> Result<std::shared_ptr<uint8_t>> { return failure("full",ErrorCode::internal); };
  test_require(!host_block(std::array<size_t,1>{4},refusing),"an allocator's failure is returned");
  test_require(test_value(host_block(std::array<size_t,1>{4},{}))[0].size()==4,"no allocator: the heap");
  CheckpointStore store({8,1000},counting);
  test_require(bool(store.memory()),"a store names where its checkpoints' bytes come from");
}

void finding() {
  CheckpointStore store;
  store.add(checkpoint(run(4)));
  store.add(checkpoint(run(8)));
  store.add(checkpoint(run(8,1)));
  test_require(store.find(run(10))->tokens.size()==8,"the longest prefix");
  test_require(store.find(run(8))->tokens.size()==4,"a proper prefix: one token must stay to process");
  test_require(!store.find(run(4)),"nothing before the first");
  test_require(!store.find(run(10),8),"none past what is already held");
  test_require(store.find(run(10),4)->tokens.size()==8,"one past what is already held");
  test_require(!store.find(run(10,2)),"another sequence");
}
void same_tokens_and_ends() {
  CheckpointStore store;
  store.add(checkpoint(run(4)));
  store.add(checkpoint(run(4)));
  test_require(store.entries().size()==1,"the same tokens are kept once");
  store.add(checkpoint(run(6),{},100,true));
  store.add(checkpoint(run(3,9),{},100,true));
  store.add(checkpoint(run(9),{},100,true));
  test_require(store.entries().size()==3 && !store.find(run(7),4),"a longer end replaces the shorter end it extends");
  test_require(store.find(run(5))->tokens.size()==4 && store.find(run(4,9),0)->tokens.size()==3,
               "a boundary and another sequence's end stay");
}
void limits_and_sharing() {
  const auto first=segment(0,4,1000);
  CheckpointStore store({8,4000});
  store.add(checkpoint(run(4),{first}));
  store.add(checkpoint(run(8),{first,segment(3,8,1000)}));
  test_require(store.bytes()==2200,"a shared segment is counted once");
  store.add(checkpoint(run(5,50),{segment(0,5,1500)}));
  test_require(store.entries().size()==3 && store.bytes()==3800,"all three fit");
  test_require(bool(store.find(run(6))),"the first conversation is used again");
  store.add(checkpoint(run(5,70),{segment(0,5,1000)}));
  test_require(store.find(run(9))->tokens.size()==4 && store.find(run(6,50)),"the least recently used goes first");
  test_require(store.bytes()<=4000,"within the bytes");
  CheckpointStore two({2,1u<<20});
  two.add(checkpoint(run(1)));
  two.add(checkpoint(run(2)));
  two.add(checkpoint(run(3)));
  test_require(two.entries().size()==2 && two.entries().front()->tokens.size()==2,"within the count");
  CheckpointStore small({8,500});
  small.add(checkpoint(run(2)));
  small.add(checkpoint(run(3),{},600));
  test_require(small.entries().size()==1,"one that alone exceeds the bytes is not kept, and evicts nothing");
  CheckpointStore none({32,0});
  none.add(checkpoint(run(2),{},0));
  test_require(none.entries().empty(),"no bytes: nothing is kept");
  test_require(two.evict() && two.evict() && !two.evict(),"evict until empty");
  // Rows still only in the GPU state take no host memory: they count once they are copied out.
  CheckpointStore lazy({8,1000});
  const auto held=std::make_shared<Segment>();
  held->to=4;
  held->pending=600;
  const auto early=std::make_shared<Checkpoint>(), later=std::make_shared<Checkpoint>(), other=std::make_shared<Checkpoint>();
  early->tokens={1,2,3,4};
  early->segments={held};
  early->whole.push_back(bytes(100,1));
  later->tokens={1,2,3,4,5};
  later->segments={held};
  later->whole.push_back(bytes(100,1));
  other->tokens={9};
  other->whole.push_back(bytes(350,1));
  lazy.add(other);  // the least recently used
  lazy.add(early);
  lazy.add(later);
  test_require(early->bytes()==700 && lazy.bytes()==550 && lazy.entries().size()==3,"pending rows take nothing yet");
  // Before the rows are copied out, the least recently used make room for them.
  test_require(lazy.make_room(*held) && lazy.entries().size()==2 && lazy.bytes()==200,"room is made");
  held->rows.push_back(bytes(600,2));
  test_require(lazy.bytes()==800,"copied rows count, once");
  lazy.drop(held.get());
  test_require(lazy.entries().empty() && lazy.bytes()==0,"dropped with every checkpoint that shares them");
  // Rows that could never fit evict nothing; nor are rows copied that no kept checkpoint shares.
  const auto huge=std::make_shared<Segment>();
  huge->to=4;
  huge->pending=950;
  early->segments={huge};
  lazy.add(other);
  lazy.add(early);
  test_require(!lazy.make_room(*huge) && lazy.entries().size()==2,"too large to copy: nothing else goes");
  test_require(!lazy.make_room(*held),"nothing shares them");
}
void file() {
  const auto directory=std::filesystem::temp_directory_path()/"zero_checkpoints_test";
  std::filesystem::create_directories(directory);
  const auto path=(directory/"cache").string();
  const auto shared=segment(0,4,100000);
  CheckpointStore store;
  store.add(checkpoint(run(4),{shared}));
  auto longer=std::make_shared<Checkpoint>();
  longer->tokens=run(8);
  longer->segments={shared,segment(3,8,50)};
  longer->whole.push_back(bytes(10,3));
  longer->whole.push_back(bytes(5,4));
  longer->draft_position=7;
  longer->end=true;
  store.add(longer);
  CheckpointPool group(200000);
  CheckpointStore sibling;
  const auto here=group.attach(store),there=group.attach(sibling);
  test_require(here!=there && group.add(there,checkpoint({9},{segment(0,1,25)})),
               "a sibling has its own entries during a named save");
  test_ok(write_checkpoints(path,42,store.entries()));
  test_require(std::filesystem::file_size(path)<150000,"a shared segment is written once");
  CheckpointStore back;
  test_ok(read_checkpoints(path,42,back));
  test_require(back.entries().size()==2,"both come back, in order");
  const auto& a=*back.entries()[0];
  const auto& b=*back.entries()[1];
  test_require(a.tokens==run(4) && b.tokens==run(8) && b.draft_position==7 && b.end && !a.end,"their fields");
  test_require(a.segments[0]==b.segments[0] && b.segments.size()==2 && b.segments[1]->from==3 && b.segments[1]->to==8,
               "segments stay shared");
  test_require(std::ranges::equal(b.segments[0]->rows[0].span(),shared->rows[0].span()) && b.whole.size()==2 &&
               std::ranges::equal(b.whole[1].span(),longer->whole[1].span()),"their bytes");
  CheckpointStore other;
  test_ok(read_checkpoints(path,43,other));
  test_require(other.entries().empty(),"another identity adds nothing");
  test_ok(read_checkpoints((directory/"missing").string(),42,other));
  const auto only_short=[](const Checkpoint& c, const void*) { return c.tokens.size()<8; };
  test_ok(read_checkpoints(path,42,other,only_short));
  test_require(other.entries().size()==1,"one the reader rejects is left out");
  std::filesystem::resize_file(path,std::filesystem::file_size(path)-1);
  CheckpointStore truncated;
  test_ok(read_checkpoints(path,42,truncated));
  test_require(truncated.entries().empty(),"an incomplete file adds nothing");
  std::filesystem::remove_all(directory);
}
}
int main() {
  surviving_kv();
  anchors();
  retention();
  pooled();
  shared_anchor();
  registry(false);
  registry(true);
  blocks();
  finding();
  same_tokens_and_ends();
  limits_and_sharing();
  file();
  return 0;
}
