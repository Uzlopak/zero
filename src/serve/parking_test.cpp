#include "serve/sequences.hpp"
#include "serve/session_trace.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <barrier>
#include <thread>

namespace {
using namespace zero;
using namespace zero::serve;

constexpr std::string_view a="98765432-10fe-4dcb-a987-0123456789ab";
constexpr std::string_view b="98765432-10fe-4dcb-a987-0123456789ac";
using Tokens=std::vector<uint32_t>;
struct Registry {
  std::vector<Tokens> saved;
  bool fail=false;
};
struct Runner final: ServeModel {
  Registry& registry;
  Tokens state;
  uint64_t seed=0;
  size_t prior=0;
  bool optional=false;
  std::function<Status(const std::string&,const Tokens&)> save;
  Status save_state(const std::string& path) override { return save?save(path,state):Status{}; }
  std::optional<size_t> local_checkpoint(std::span<const uint32_t>) const override {return prior;}
  Status checkpoint_at(bool end,CheckpointRetention policy) override {
    optional=policy.optional;
    return checkpoint(end);
  }
  explicit Runner(Registry& r):registry(r) {}
  Status configure(const SamplingParams& p) override {seed=p.seed;return {};}
  Status feed(std::span<const uint32_t> input,size_t) override {
    state.insert(state.end(),input.begin(),input.end());
    return {};
  }
  Result<int32_t> select(std::span<const uint32_t> input) override {
    ZERO_CHECK(feed(input,0));
    return int32_t(input.back()+1);
  }
  Status rewind(uint32_t n) override {
    if(n && n!=state.size()) return failure("recurrent state cannot rewind");
    state.resize(n);
    return {};
  }
  Status checkpoint(bool end) override {
    test_require(!end,"parking must preserve earlier prompt checkpoints");
    if (registry.fail) return failure("capture failed",ErrorCode::level_zero);
    registry.saved.push_back(state);
    return {};
  }
  Result<size_t> restore_checkpoint(std::span<const uint32_t> input,size_t beyond) override {
    size_t best=0;
    for(const auto& item:registry.saved)
      if(item.size()>std::max(best,beyond) && item.size()<input.size() &&
         std::ranges::equal(item,input.first(item.size()))) {
        state=item;best=item.size();
      }
    return best;
  }
};
Generation run(Session& session,const Tokens& prompt,uint64_t seed=42) {
  SamplingParams params;
  params.max_tokens=2;
  params.seed=seed;
  return test_value(session.run(prompt,params,[](int32_t)->Result<bool>{return true;}));
}
void rotation(TurnParking policy) {
  SessionTrace trace;
  SessionTrace::Scope scope(&trace);
  Registry registry;
  Runner first(registry);
  std::vector<std::unique_ptr<ServeModel>> peers;
  peers.push_back(std::make_unique<Runner>(registry));
  PromptCache options;
  options.parking=policy;
  SequenceSlots slots(first,peers,64,[](int32_t){return false;},options,{});
  {
    auto owner=slots.control(0);
    auto& session=owner->session();
    const auto turn=run(session,{1,2});
    test_ok(session.complete_turn(a,turn));
    test_require(registry.saved.size()==size_t(policy==TurnParking::eager),"eager capture only at completion");
  }
  auto owner=slots.control(0);
  test_require(owner.has_value(),"tool wait released the execution slot");
  auto& session=owner->session();
  test_require(run(session,{1,2,3,4,5}).cached_tokens==3,"live continuation");
  test_require(registry.saved.size()==size_t(policy==TurnParking::eager),"live hit avoids deferred capture");
  const auto next=run(session,{10,11});
  test_ok(session.complete_turn(b,next));
  run(session,{7,8});
  const auto parked=policy!=TurnParking::off;
  test_require(trace.park_attempts==(parked?1u+size_t(policy==TurnParking::eager):0u),
               "trace counts each attempted capture exactly once");
  test_require(!parked ? registry.saved.empty() : registry.saved.back()==Tokens{10,11,12},
               "only committed rows survive displacement, excluding the pending selection");
  auto returning=slots.control(1);
  auto& other=returning->session();
  const auto result=run(other,{10,11,12,13,14},71);
  test_require(result.cached_tokens==(parked?3u:0u) && static_cast<Runner*>(peers[0].get())->seed==71,
               "a different slot restores exact state and configures the new request");
  test_require(first.state==Tokens{7,8,9},"private sibling state survives the return");
  test_require(!run(other,{10,25,26}).cached_tokens,"edited history cannot consume stale state");
}
void spare() {
  Registry registry;
  Runner model(registry);
  PromptCache options;
  options.parking=TurnParking::spare;
  Session s(model,512,[](int32_t){return false;},options);
  test_ok(s.complete_turn(a,run(s,Tokens(80,1))));
  model.prior=74;
  test_ok(s.complete_turn(b,run(s,Tokens(80,2))));
  test_require(registry.saved.empty(),"nearby reusable state avoids another recurrent copy");
  model.prior=0;
  run(s,Tokens(8,3));
  test_require(model.optional && registry.saved.size()==1 && registry.saved.front().size()==81,
               "a displaced turn with no fallback uses only spare checkpoint capacity");
}
void explicit_files() {
  Registry registry;
  registry.saved.push_back({1,2});
  Runner first(registry);
  std::vector<std::unique_ptr<ServeModel>> peers;
  for (int i=0;i<2;++i) peers.push_back(std::make_unique<Runner>(registry));
  SequenceSlots slots(first,peers,64,[](int32_t){return false;},{"prompt.bin",false},{});
  const Tokens prompts[]={{1,2,3},{1,2,8},{7,8,9}};
  std::vector<std::string> paths;
  for (size_t i=0;i<3;++i) {
    auto owner=slots.control(i);
    test_require(owner && run(owner->session(),prompts[i]).cached_tokens==(i==2?0u:2u),
                 "two siblings share the parent and the unrelated slot starts cold");
    auto& runner=i?static_cast<Runner&>(*peers[i-1]):first;
    runner.save=[&,i](const std::string& path,const Tokens& state)->Status {
      test_require(state.size()>=3 && std::ranges::equal(prompts[i],std::span(state).first(3)),
                   "only this slot's continuation is saved");
      test_require(slots.queue_json()=="[]" && !slots.control(i),"no admission lock or conflicting control during save");
      paths.push_back(path);
      if (registry.fail) return failure("injected save failure");
      return {};
    };
  }
  registry.fail=true;
  test_require(!slots.save() && slots.control(2).has_value(),"failed prompt file releases all slots");
  registry.fail=false;
  paths.clear();
  test_ok(slots.save());
  test_require(paths==std::vector<std::string>{"prompt.bin","prompt.bin.slot1","prompt.bin.slot2"},
               "explicit prompt files stay separate across siblings");
  auto lease=slots.control(1);
  test_require(lease && test_value(lease->session().save_slot("branch.bin"))==4 && paths.back()=="branch.bin",
               "named control saves the selected branch");
  test_value(lease->session().erase_slot());
  test_require(first.state==Tokens{1,2,3,4} && registry.saved.size()==1,"erasing the branch preserves its sibling and parent");
}

void concurrent_returns() {
  Registry registry;
  registry.saved.push_back({1,2,3});
  Runner first(registry);
  std::vector<std::unique_ptr<ServeModel>> peers;
  peers.push_back(std::make_unique<Runner>(registry));
  PromptCache options;
  options.parking=TurnParking::spare;
  SequenceSlots slots(first,peers,64,[](int32_t){return false;},options,{});
  std::barrier both(2);
  const auto branch=[&](uint32_t token) {
    const Tokens prompt{1,2,3,token};
    auto lease=test_value(slots.acquire(prompt,std::to_string(token),[](size_t){},nullptr,a));
    const auto turn=run(lease.session(),prompt);
    test_require(turn.cached_tokens==3,"concurrent returns pin the same validated parent");
    both.arrive_and_wait();
    test_ok(lease.session().complete_turn(a,turn));
    run(lease.session(),{99});
  };
  {
    std::jthread left(branch,10),right(branch,20);
  }
  for(const uint32_t token:{10u,20u})
    test_require(std::ranges::contains(registry.saved,Tokens{1,2,3,token,token+1}),
                 "finishing under one UUID must preserve both independent branches");
  Registry unrelated;
  Runner isolated(unrelated);
  Session other(isolated,64,[](int32_t){return false;},options);
  test_require(!run(other,{1,2,3,10,11,12}).cached_tokens,"no cross-engine checkpoint lookup");
}
void recovery(TurnParking policy) {
  Registry registry;
  Runner model(registry);
  PromptCache options;
  options.parking=policy;
  Session s(model,64,[](int32_t){return false;},options);
  auto result=run(s,{1,2});
  result.interrupted=true;
  test_ok(s.complete_turn(a,result));
  run(s,{7,8});
  test_require(registry.saved.empty(),"cancelled and anonymous work stays unparked");
  registry.fail=true;
  auto status=s.complete_turn(b,run(s,{10,11}));
  if(policy!=TurnParking::eager) {
    test_ok(status);
    const uint32_t prompt[]={3,4};
    test_require(!s.run(prompt,{},[](int32_t)->Result<bool>{return false;}),"propagate deferred capture failure");
  } else test_require(!status,"propagate eager capture failure");
  registry.fail=false;
  test_require(!run(s,{10,11,12,13}).cached_tokens,"failed capture forces a clean restart");
  test_ok(s.complete_turn(a,run(s,{30,31})));
  test_value(s.erase_slot());
  const auto count=registry.saved.size();
  run(s,{1,2});
  test_require(registry.saved.size()==count,"erase suppresses deferred capture");
}
}
int main() {
  explicit_files();
  spare();
  concurrent_returns();
  rotation(TurnParking::off);
  for(auto p:{TurnParking::eager,TurnParking::displace,TurnParking::spare}) {rotation(p);recovery(p);}
}
