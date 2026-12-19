#include "runner/ze.hpp"
#include "model/test_support.hpp"
#include <algorithm>
#include <array>

namespace {
size_t fills=0;
bool fail_copy=false;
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
  if (fail_copy) return ZE_RESULT_ERROR_UNKNOWN;
  return __real_zeCommandListAppendMemoryCopy(list,dest,source,bytes,signal,count,events);
}
}

namespace zero {
struct CheckpointRestoreTest {
  static void run() {
    Qwen4Config config{};
    config.ple.width=32;
    config.pool=4;
    const auto path=write({},0,{{"per_layer_token_embd.weight",{32,60},8}});
    auto engram=test_value(Qwen4Engram::open(path,config));
    std::remove(path.c_str());
    GgufFile file;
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
    fail_copy=true;
    const auto failed=runner.apply(*snapshot);
    fail_copy=false;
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
