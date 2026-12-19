#include "runner/kv_prefix.hpp"
#include "runner/checkpoint_budget.hpp"
#include "core/test_support.hpp"
#include <cstring>

namespace zero {
namespace {
void exercise() {
  std::shared_ptr<ZeContext> ctx=test_value(ZeContext::create());
  auto group=std::make_shared<int>();
  constexpr uint32_t positions=160,p=129,heads=2;
  constexpr size_t stride=heads*144;
  auto k=test_value(ZeBuffer::create(*ctx,stride*positions));
  auto v=test_value(ZeBuffer::create(*ctx,stride*positions));
  auto idx=test_value(ZeBuffer::create(*ctx,positions*4));
  std::vector<KvState> states{{"blk.0.keys",&k},{"blk.0.values",&v},{"blk.0.index_keys",&idx}};
  std::memset(k.mapped(),13,k.size());
  std::memset(v.mapped(),42,v.size());
  ZeCopyBatch copies;
  auto make=[&](uint32_t count) {return KvPrefix::capture(ctx,group,17,states,positions,heads,count,copies);};
  test_require(!make(0) && !make(positions+1),"reject invalid prefix bounds");
  auto prefix=test_value(make(p));
  test_require(prefix->matches({ctx.get(),group.get(),17}) && !prefix->matches({ctx.get(),group.get(),18}) &&
               !prefix->matches({ctx.get(),nullptr,17}),"check group and layout");
  test_require(prefix->bytes()==2*p*stride && !prefix->find("blk.0.index_keys"),"only publish exact append-only KV");
  std::memset(k.mapped(),0,k.size());
  std::memset(v.mapped(),0,v.size());
  for (const auto* name:{"blk.0.keys","blk.0.values"}) {
    const auto* buf=prefix->find(name);
    test_require(buf && buf->size()==p*stride,"missing prefix rows");
    std::vector<uint8_t> bytes(buf->size());
    test_ok(ctx->copy(bytes.data(),buf->mapped(),bytes.size()));
    test_require(bytes==std::vector<uint8_t>(bytes.size(),name==states[0].first?13:42),"parent overwrite changed KV");
  }
  auto segment=std::make_shared<Segment>();
  segment->device=prefix;
  segment->device_bytes=prefix->bytes();
  segment->to=p;
  segment->rows.resize(2);
  segment->rows.push_back(test_value(HostBytes::create(32)));
  auto entry=std::make_shared<Checkpoint>();
  entry->tokens.resize(p);
  entry->segments={segment};
  const auto size=prefix->bytes()+32;
  test_require(entry->bytes()==size && entry->materialized(),"incomplete mixed snapshot");
  CheckpointBudget tight(size-1);
  test_require(!tight.additional(*entry),"device rows exceed budget");
  CheckpointBudget budget(size);
  auto reservation=test_value(budget.reserve(size));
  test_ok(reservation.publish(0,entry));
  test_require(test_value(budget.additional(*entry))==0,"sibling double charged");
  {
    auto shorter=std::make_shared<Checkpoint>(*entry);
    auto clipped=std::make_shared<Segment>(*segment);
    clipped->to=p-2;
    clipped->rows.back()=test_value(segment->rows.back().slice(0,16));
    shorter->segments={clipped};
    shorter->tokens.resize(p-2);
    test_require(test_value(budget.additional(*shorter))==0,"a clipped root is still the same allocation");
    auto second=test_value(budget.reserve(0));
    test_ok(second.publish(1,shorter));
    CheckpointStore store;
    store.add(entry);
    store.add(shorter);
    test_require(store.bytes()==size,"shortening neither double counts nor undercharges shared backing");
  }
  budget.erase(0,entry.get());
  entry.reset();
  segment.reset();
  test_require(budget.usage().realized==prefix->bytes(),"eviction lost live device charge");
  group.reset();
  test_require(!prefix->matches({ctx.get(),nullptr,17}),"expired group");
  prefix.reset();
  test_require(!budget.usage().realized,"last device pin leaked");
}
}
}
int main() {zero::exercise();}
