#include "runner/ze.hpp"
#include "model/test_support.hpp"
#include <algorithm>
#include <array>

namespace {
size_t fills=0;
size_t fail_copy=0;
}
extern "C" {
extern decltype(zeCommandListAppendMemoryFill) __real_zeCommandListAppendMemoryFill;
ze_result_t ZE_APICALL __wrap_zeCommandListAppendMemoryFill(ze_command_list_handle_t list,void* dest,
    const void* pattern,size_t width,size_t bytes,ze_event_handle_t signal,uint32_t count,ze_event_handle_t* events) {
  ++fills;
  return __real_zeCommandListAppendMemoryFill(list,dest,pattern,width,bytes,signal,count,events);
}
extern decltype(zeCommandListAppendMemoryCopy) __real_zeCommandListAppendMemoryCopy;
ze_result_t ZE_APICALL __wrap_zeCommandListAppendMemoryCopy(ze_command_list_handle_t list,void* dest,
    const void* source,size_t bytes,ze_event_handle_t signal,uint32_t count,ze_event_handle_t* events) {
  if (fail_copy && !--fail_copy) return ZE_RESULT_ERROR_UNKNOWN;
  return __real_zeCommandListAppendMemoryCopy(list,dest,source,bytes,signal,count,events);
}
}

namespace zero {
struct CheckpointRestoreTest {
  static void split(GgufFile& file,const Qwen4Engram& engram,Qwen4Config config) {
    config.kv_heads=2;
    Qwen4Ze runner(file,engram,config,{});
    runner.context_=test_value(ZeContext::create());
    runner.initialize_group();
    runner.layers_=config.layers;
    auto& context=*runner.context_;
    runner.weights_=test_value(Qwen4ZeWeights::create(context,file));
    runner.positions_=16;
    auto& weights=*runner.weights_;
    constexpr size_t stride=288;
    auto* k=test_value(weights.state("blk.0.keys",16*stride));
    auto* v=test_value(weights.state("blk.0.values",16*stride));
    (void)test_value(weights.state("blk.0.memory",64));
    const auto write=[&](size_t n,uint8_t pattern) {
      std::vector<uint8_t> bytes(n*stride,pattern);
      for (auto* b:{k,v}) test_ok(context.copy(b->mapped(),bytes.data(),bytes.size()));
    };
    write(5,42);
    auto first=std::make_shared<Segment>();
    first->device=test_value(KvPrefix::capture(runner.context_,runner.group_,runner.checkpoint_layout_,
        weights.states(),16,2,5,runner.checkpoint_copies_));
    first->device_bytes=first->device->bytes();
    first->to=5;
    test_ok(runner.fetch_rows(*first));
    runner.bind_prefix(first);
    runner.tokens_.resize(8);
    write(3,13);
    auto nested=test_value(runner.capture(false,{.fork=true}));
    test_ok(runner.materialize(*nested));
    test_require(runner.fits_state(*nested) && nested->segments.size()==2 &&
                 nested->segments.back()->from==5,"fork shares root and copies only private tail");
    auto shorter=std::make_shared<Checkpoint>(*nested);
    shorter->tokens.resize(3);
    auto clipped=std::make_shared<Segment>(*first);
    clipped->to=3;
    shorter->segments={clipped};
    test_require(runner.fits_state(*shorter),"a logical prefix can be shorter than its pinned allocation");
    std::vector<std::shared_ptr<const Checkpoint>> exports{shorter,nested};
    test_ok(runner.host_snapshots(exports));
    test_require(runner.fits_state(*exports[0]) && runner.fits_state(*exports[1]) &&
                 exports[0]->segments.front()->rows[0].size()==3*stride &&
                 exports[1]->segments.front()->rows[0].size()==5*stride &&
                 exports[0]->segments.front()->rows[0].data()==exports[1]->segments.front()->rows[0].data(),
                 "named export copies each allocation once and clips each view");
    test_require(first->to==5 && first->device->boundary()==5,"shortening changed a sibling's boundary");
    clipped->to=6;
    shorter->tokens.resize(6);
    test_require(!runner.fits_state(*shorter),"reject a logical prefix beyond its publication");
    auto invalid=*nested;
    invalid.segments[0].reset();
    test_require(!runner.apply(invalid) && runner.position()==8,"reject missing prefix before mutation");
    std::vector<std::shared_ptr<const Checkpoint>> saves{nested,nested};
    test_ok(runner.host_snapshots(saves));
    test_require(saves[0]->segments.front()==saves[1]->segments.front() &&
                 !saves[0]->segments.front()->device && first->device,"host export preserves shared root");
    const auto check=[&] {
      std::vector<uint8_t> bytes(8*stride),expected(bytes.size(),13);
      std::fill_n(expected.begin(),5*stride,42);
      for (auto* b:{k,v}) {
        test_ok(context.copy(bytes.data(),b->mapped(),bytes.size()));
        test_require(bytes==expected,"private restore composes prefix and tail");
      }
    };
    test_ok(runner.ensure_private_layout());
    test_require(!runner.bound_prefix_ && runner.position()==8,"scalar fallback must detach");
    check();
    const auto contiguous=test_value(runner.capture(false));
    test_require(!contiguous->segments.front()->device,"private recapture must not rebind the detached root");
    for (size_t at:{1u,3u,5u}) {
      runner.reset();
      write(8,99);
      fail_copy=at;
      auto failed=runner.apply(*nested);
      test_require(!failed && !fail_copy && !runner.position() && !runner.bound_prefix_,
                   "failed attach resets destination");
      test_ok(runner.apply(*nested));
      check();
    }
    runner.reset();
    write(8,99);
    test_ok(runner.apply(*saves.front()));
    check();
  }
  static void run() {
    Qwen4Config config{};
    config.ple.width=32;
    config.pool=4;
    const auto path=write({},0,{{"per_layer_token_embd.weight",{32,60},8}});
    auto engram=test_value(Qwen4Engram::open(path,config));
    std::remove(path.c_str());
    GgufFile file;
    split(file,engram,config);
    Qwen4Ze runner(file,engram,config,{});
    runner.context_=test_value(ZeContext::create());
    auto& context=*runner.context_;
    runner.weights_=test_value(Qwen4ZeWeights::create(context,file));
    runner.positions_=16;
    auto& weights=*runner.weights_;
    const auto* keys=test_value(weights.state("blk.0.keys",256));
    std::vector<const ZeBuffer*> recurrent;
    for (const auto* name:{"blk.0.ple_history","blk.0.history","blk.0.memory"})
      recurrent.push_back(test_value(weights.state(name,64)));
    runner.tokens_={1,2,3};
    auto pattern=[](uint8_t v) {std::array<uint8_t,64> bytes;bytes.fill(v);return bytes;};
    const auto poison=[&] {
      for (const auto* buffer:recurrent)
        test_ok(context.copy(buffer->mapped(),pattern(0xa5).data(),64));
    };
    const auto check=[&](uint8_t first) {
      std::array<uint8_t,64> bytes;
      for (const auto* buffer:recurrent) {
        test_ok(context.copy(bytes.data(),buffer->mapped(),64));
        test_require(bytes==pattern(first),"wrong recurrent state");
        if (first) ++first;
      }
    };
    uint8_t value=1;
    for (const auto* buffer:recurrent)
      test_ok(context.copy(buffer->mapped(),pattern(value++).data(),64));
    test_ok(context.copy(keys->mapped(),pattern(42).data(),64));
    auto snapshot=test_value(runner.capture(false));
    test_ok(runner.materialize(*snapshot));
    test_require(snapshot->materialized() && runner.fits_state(*snapshot),"complete fixture");
    runner.reset();
    check(0);
    poison();
    fills=0;
    test_ok(runner.apply(*snapshot));
    check(1);
    test_require(!fills,"full checkpoint restore issued redundant fills");
    poison();
    test_ok(runner.apply(*snapshot));
    check(1);
    test_require(!fills,"same-slot restore issued redundant fills");
    fail_copy=1;
    const auto failed=runner.apply(*snapshot);
    test_require(!failed && !runner.position() && fills==3,"failed restore must fully reset");
    check(0);
    test_ok(runner.apply(*snapshot));
    check(1);
    runner.reset();
    check(0);
  }
};
}
int main() { zero::CheckpointRestoreTest::run(); }
