#include "runner/weights.hpp"
#include "core/test_support.hpp"
#include <array>

namespace {
size_t maps=0,fail_at=0,copies=0;
}
extern "C" {
extern decltype(zeVirtualMemMap) __real_zeVirtualMemMap;
ze_result_t ZE_APICALL __wrap_zeVirtualMemMap(ze_context_handle_t context,const void* ptr,size_t bytes,
    ze_physical_mem_handle_t physical,size_t offset,ze_memory_access_attribute_t access) {
  if (++maps==fail_at) return ZE_RESULT_ERROR_OUT_OF_DEVICE_MEMORY;
  return __real_zeVirtualMemMap(context,ptr,bytes,physical,offset,access);
}
extern decltype(zeCommandListAppendMemoryCopy) __real_zeCommandListAppendMemoryCopy;
ze_result_t ZE_APICALL __wrap_zeCommandListAppendMemoryCopy(ze_command_list_handle_t list,void* dest,
    const void* src,size_t size,ze_event_handle_t signal,uint32_t count,ze_event_handle_t* events) {
  ++copies;
  return __real_zeCommandListAppendMemoryCopy(list,dest,src,size,signal,count,events);
}
}

namespace zero {
struct KvGrowthTest {
  static void run() {
    GgufFile file;
    std::shared_ptr<ZeContext> ctx=test_value(ZeContext::create());
    auto first=test_value(Qwen4ZeWeights::create(*ctx,file));
    constexpr size_t positions=32768,row=288;
    first->page_state(positions,positions/4,4);
    auto& a=*first;
    const auto* keys=test_value(a.state("blk.0.keys",row*positions));
    (void)test_value(a.state("blk.0.values",row*positions));
    const auto page=a.paged_.front().memory->committed();
    const auto before=a.device_bytes();
    const auto boundary=page/row;
    test_require(boundary>0 && 2*boundary+2<positions,"fixture covers two page crossings");
    std::array<uint8_t,row> marker{},read{};
    marker.fill(0xa5);
    auto* guard=keys->data<uint8_t>()+(boundary-1)*row;
    test_ok(ctx->copy(guard,marker.data(),row));
    for (size_t failure:{1u,2u,4u}) {
      maps=0;
      fail_at=failure;
      auto status=a.prepare_write(boundary,2*boundary+2);
      test_require(!status && maps==failure,"injected failure reached");
      test_require(a.device_bytes()==before,"failed growth must return every new mapping");
      test_ok(ctx->copy(read.data(),guard,row));
      test_require(marker==read,"rollback changed existing KV");
    }
    fail_at=0;
    test_ok(a.prepare_write(boundary,2*boundary+2));
    test_require(a.device_bytes()==before+4*page,"retry grows both buffers");
    for (auto& item:a.paged_) test_ok(item.memory->trim(1));

    auto group=std::make_shared<int>();
    ZeCopyBatch batch;
    auto sibling=test_value(Qwen4ZeWeights::create(*ctx,file));
    auto& b=*sibling;
    b.page_state(positions,positions/4,4);
    for (const auto* name:{"blk.0.keys","blk.0.values"}) (void)test_value(b.state(name,row*positions));
    a.prefix_=b.prefix_=test_value(KvPrefix::capture(ctx,group,1,a.states(),positions,2,
                                                     uint32_t(boundary),batch));
    a.prefix_rows_=b.prefix_rows_=uint32_t(boundary);
    const auto* shared=a.prefix_->find("blk.0.keys");
    test_require(shared && a.prefix_.use_count()==2,"two readers of a complete prefix");
    marker.fill(0x33);
    test_ok(ctx->copy(guard,marker.data(),row));
    maps=copies=0;
    test_require(!a.prepare_write(boundary-1,boundary+1),"reject overlapping write even if its end is private");
    test_require(!a.prepare_write(boundary+1,boundary),"reject inverted range");
    test_ok(a.prepare_write(boundary,2*boundary-1));
    test_ok(a.prepare_write(2*boundary-1,2*boundary));
    test_require(!maps && !copies,"private writes inside a mapping need no transfers or mapping changes");

    using Write=Qwen4ZeWeights::StateWrite;
    std::array writes{Write{&a,2*boundary,2*boundary+1},Write{&b,boundary,positions+1}};
    test_require(!Qwen4ZeWeights::prepare_writes(writes) && !maps,"validate all slots before mapping");
    writes[1].end=2*boundary+1;
    fail_at=4;
    auto status=Qwen4ZeWeights::prepare_writes(writes);
    test_require(!status && maps==4 && !copies && a.device_bytes()==before && b.device_bytes()==before &&
                 a.prefix_.use_count()==2,"last sibling failure releases both reservations and pins");
    maps=fail_at=0;
    test_ok(Qwen4ZeWeights::prepare_writes(writes));
    test_require(maps==4 && !copies && a.device_bytes()==before+2*page && b.device_bytes()==before+2*page,
                 "split-row retry grows only the private pages");
    test_ok(ctx->copy(read.data(),guard,row));
    test_require(read==marker,"private rows survived rollback and retry");
    test_ok(ctx->copy(read.data(),shared->data<uint8_t>()+(boundary-1)*row,row));
    marker.fill(0xa5);
    test_require(read==marker,"private writes never changed the original publication");
    test_ok(ctx->copy(read.data(),keys->data<uint8_t>()+page,row));
    test_require(read==std::array<uint8_t,row>{},"retry initialized the newly mapped suffix");
    std::weak_ptr<const KvPrefix> weak=a.prefix_;
    a.prefix_.reset();
    b.prefix_.reset();
    test_require(weak.expired(),"no transaction pins after dropping the readers");
  }
};
}
int main() { zero::KvGrowthTest::run(); }
