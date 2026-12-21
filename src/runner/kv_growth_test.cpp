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
  struct Guard final:GrowthGuard {
    size_t bytes=0,limit=0;
    Status resize(size_t n) override {
      if (n>limit) return failure("injected pressure");
      bytes=n;
      return {};
    }
    Status consume(size_t n) override {
      if (n>bytes) return failure("unprotected allocation");
      bytes-=n;
      return {};
    }
    size_t protected_bytes() const override { return bytes; }
    size_t remaining() const override { return bytes; }
  };
  static void partial(ZeContext& ctx,GgufFile& file) {
    constexpr size_t rows=7680,stride=288,bytes=rows*stride,chunk=2u<<20;
    size_t unit=0;
    if (zeVirtualMemQueryPageSize(ctx.context(),ctx.device(),64u<<10,&unit)!=ZE_RESULT_SUCCESS ||
        !unit || unit>=chunk || chunk%unit) return;
    auto weights=test_value(Qwen4ZeWeights::create(ctx,file));
    weights->page_state(rows,rows/4,4);
    auto* k=test_value(weights->state("blk.0.keys",bytes));
    auto& memory=*weights->paged_.front().memory;
    const auto tail=((bytes-chunk+unit-1)/unit)*unit;
    test_require(memory.committed()==chunk,"preserve the full first mapping");
    const auto before=chunk/stride;
    const auto plan=test_value(weights->predict_growth(before,0,0));
    test_require(plan.step.bytes==tail,"last extension cannot exceed the addressable context rounded to a device page");
    maps=0;
    test_ok(weights->prepare_write(before,before+1));
    test_require(maps==1 && memory.committed()==chunk+tail,"commit only the rounded final fragment");
    std::array<uint8_t,stride> marker{},read{};
    marker.fill(0x5c);
    auto* split=k->data<uint8_t>()+before*stride;
    test_ok(ctx.copy(split,marker.data(),stride));
    test_ok(ctx.copy(read.data(),split,stride));
    test_require(read==marker,"row spanning full and partial mappings survives readback");
    test_ok(memory.trim(1));
    test_ok(weights->prepare_write(before,rows));
    test_ok(ctx.copy(read.data(),split,stride));
    std::fill(marker.begin()+std::ptrdiff_t(chunk-before*stride),marker.end(),0);
    test_require(read==marker && maps==2,"remap clears the fragment without touching the old page");
    test_ok(ctx.copy(read.data(),k->data<uint8_t>()+bytes-stride,stride));
    test_require(read==std::array<uint8_t,stride>{},"the last context row is accessible and initialized");
  }

  // A restore to a shorter history (compaction) returns the abandoned tail.
  static void release(ZeContext& ctx,GgufFile& file) {
    constexpr size_t positions=32768,row=288;
    auto weights=test_value(Qwen4ZeWeights::create(ctx,file));
    auto& w=*weights;
    w.page_state(positions,positions/4,4);
    const auto* keys=test_value(w.state("blk.0.keys",row*positions));
    (void)test_value(w.state("blk.0.values",row*positions));
    const auto page=w.paged_.front().memory->committed();
    const auto base=w.device_bytes();
    const auto boundary=page/row;
    test_ok(w.prepare_write(0,3*boundary));
    const auto grown=w.device_bytes();
    test_require(grown==base+4*page,"fixture maps three pages per buffer");
    std::array<uint8_t,row> marker{},read{};
    marker.fill(0x3c);
    auto* live=keys->data<uint8_t>()+(boundary-1)*row;
    test_ok(ctx.copy(live,marker.data(),row));
    Guard claim;
    claim.limit=SIZE_MAX;
    claim.end=2*boundary;
    w.growth_guard_=&claim;
    test_require(test_value(w.release_tail(boundary))==2*page && w.device_bytes()==base+2*page,
                 "an active claim keeps the pages up to its horizon");
    test_require(!w.trim_idle(boundary),"idle trimming still refuses a leased slot");
    w.growth_guard_=nullptr;
    test_require(test_value(w.release_tail(boundary))==2*page && w.device_bytes()==base,
                 "without a claim only the live rows and the first mapping stay");
    test_require(!test_value(w.release_tail(boundary)),"a second release frees nothing");
    test_require(!w.release_tail(positions+1),"reject an end beyond the context");
    test_ok(ctx.copy(read.data(),live,row));
    test_require(read==marker,"releasing the tail preserves live rows");
    test_ok(w.prepare_write(boundary,3*boundary));
    test_require(w.device_bytes()==grown,"released pages map again on growth");
    test_ok(ctx.copy(read.data(),live,row));
    test_require(read==marker,"regrowth preserves live rows");
  }

  static void run() {
    GgufFile file;
    std::shared_ptr<ZeContext> ctx=test_value(ZeContext::create());
    partial(*ctx,file);
    release(*ctx,file);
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
    maps=copies=0;
    auto estimate=test_value(a.predict_growth(boundary-1,0,0));
    test_require(estimate.committed==2*page && estimate.step.bytes==0 && estimate.window.bytes==2*page,
                 "first step fits but a longer window crosses both mappings");
    test_require(test_value(a.predict_growth(boundary-1,0,1)).step.bytes==2*page,
                 "the first proposal includes lookahead");
    test_require(!a.predict_growth(positions+1,0,0) && !a.predict_growth(1,2,0),
                 "reject out-of-context and inverted growth forecasts");
    test_require(!maps && !copies && a.device_bytes()==before,"forecasting must leave mappings alone");
    std::array<uint8_t,row> marker{},read{};
    marker.fill(0xa5);
    auto* guard=keys->data<uint8_t>()+(boundary-1)*row;
    test_ok(ctx->copy(guard,marker.data(),row));
    Guard claim;
    a.growth_guard_=&claim;
    claim.end=boundary+2;
    claim.boundary=boundary;
    test_require(!a.prepare_restore(boundary,0) && !maps && claim.boundary==boundary,
                 "lost hit cannot rewind before reserving the private layout");
    claim.limit=2*page;
    test_ok(a.prepare_restore(boundary,0));
    test_require(claim.bytes==2*page && !claim.boundary && !maps,"revalidated layout before mutation");
    test_require(!a.prepare_write(boundary,2*boundary+2) && !maps && claim.bytes==2*page,
                 "a failed extension preserves the active window");
    claim.limit=4*page;
    for (size_t failure:{1u,2u,4u}) {
      maps=0;
      fail_at=failure;
      auto status=a.prepare_write(boundary,2*boundary+2);
      test_require(!status && maps==failure,"injected failure reached");
      test_require(claim.bytes==4*page,"failed transaction retains protection until release or retry");
      test_require(a.device_bytes()==before,"failed growth must return every new mapping");
      test_ok(ctx->copy(read.data(),guard,row));
      test_require(marker==read,"rollback changed existing KV");
    }
    fail_at=0;
    test_ok(a.prepare_write(boundary,2*boundary+2));
    test_require(!claim.bytes,"only published pages consume the claim");
    test_require(!a.trim_idle(boundary),"a leased mapping cannot be reclaimed");
    a.growth_guard_=nullptr;
    test_require(a.device_bytes()==before+4*page,"retry grows both buffers");
    test_require(test_value(a.trim_idle(boundary+1))==2*page,"preserve the page containing a split live row");
    test_require(test_value(a.trim_idle(boundary))==2*page && a.device_bytes()==before,
                 "return idle tails while retaining the first mapping");
    test_ok(ctx->copy(read.data(),guard,row));
    test_require(read==marker,"reclaiming capacity preserves live rows");

    auto group=std::make_shared<int>();
    ZeCopyBatch batch;
    auto sibling=test_value(Qwen4ZeWeights::create(*ctx,file));
    auto& b=*sibling;
    b.page_state(positions,positions/4,4);
    for (const auto* name:{"blk.0.keys","blk.0.values"}) (void)test_value(b.state(name,row*positions));
    a.prefix_=b.prefix_=test_value(KvPrefix::capture(ctx,group,1,a.states(),positions,2,
                                                     uint32_t(boundary),batch));
    a.prefix_rows_=b.prefix_rows_=uint32_t(boundary);
    auto left=test_value(a.predict_growth(2*boundary,boundary,0));
    auto right=test_value(b.predict_growth(2*boundary-1,boundary,0));
    test_require(left.step.bytes==2*page && !right.step.bytes && right.window.bytes==2*page,
                 "only private rows contribute to shared attention growth");
    a.growth_trace_=&left;
    b.growth_trace_=&right;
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
    Guard one,two;
    one.limit=two.limit=2*page;
    a.growth_guard_=&one;
    b.growth_guard_=&two;
    fail_at=4;
    auto status=Qwen4ZeWeights::prepare_writes(writes);
    test_require(!status && maps==4 && !copies && a.device_bytes()==before && b.device_bytes()==before &&
                 a.prefix_.use_count()==2,"last sibling failure releases both reservations and pins");
    test_require(one.bytes==2*page && two.bytes==2*page,"joint rollback leaves both claims intact");
    test_require(left.failures==1 && right.failures==1 && left.peak==2*page && right.peak==page,
                 "record partial peak before rollback for both owners of a failed transaction");
    maps=fail_at=0;
    test_ok(Qwen4ZeWeights::prepare_writes(writes));
    test_require(maps==4 && !copies && a.device_bytes()==before+2*page && b.device_bytes()==before+2*page,
                 "split-row retry grows only the private pages");
    test_require(!one.bytes && !two.bytes && left.consumed==2*page && right.consumed==2*page,
                 "joint publication consumes only each sequence's mapped pages");
    a.growth_guard_=b.growth_guard_=nullptr;
    test_require(left.step.peak==2*page && !right.step.peak && right.window.peak==2*page,
                 "joint writes attribute growth to the owning slot and horizon");
    test_require(!test_value(a.predict_growth(2*boundary,boundary,0)).window.bytes,
                 "already committed pages cannot be charged again");
    a.growth_trace_=b.growth_trace_=nullptr;
    test_ok(ctx->copy(read.data(),guard,row));
    test_require(read==marker,"private rows survived rollback and retry");
    test_ok(ctx->copy(read.data(),shared->data<uint8_t>()+(boundary-1)*row,row));
    marker.fill(0xa5);
    test_require(read==marker,"private writes never changed the original publication");
    test_ok(ctx->copy(read.data(),keys->data<uint8_t>()+page,row));
    test_require(read==std::array<uint8_t,row>{},"retry initialized the newly mapped suffix");
    test_require(test_value(a.trim_idle(2*boundary))==2*page && a.prefix_.use_count()==2 &&
                 b.device_bytes()==before+2*page,"trim just the idle private tail of a shared prefix");
    std::weak_ptr<const KvPrefix> weak=a.prefix_;
    a.prefix_.reset();
    b.prefix_.reset();
    test_require(weak.expired(),"no transaction pins after dropping the readers");
    constexpr size_t stride=2048;
    auto fp=test_value(Qwen4ZeWeights::create(*ctx,file));
    fp->page_state(positions,positions/4,4);
    (void)test_value(fp->state("blk.0.keys",stride*positions));
    (void)test_value(fp->state("blk.0.index_pooled",stride*positions/4));
    const auto full=page/stride;
    const auto mixed=test_value(fp->predict_growth(4*full,0,0));
    test_require(mixed.step.bytes==5*page,"FP32 attention and pooled indices cross different boundaries");
    Guard fp_claim;
    fp_claim.limit=mixed.step.bytes;
    fp->growth_guard_=&fp_claim;
    test_ok(fp->prepare_write(4*full,4*full+1));
    test_require(!fp_claim.bytes && fp->device_bytes()==7*page,"FP32 K and index pages debit the same guard");
    fp->growth_guard_=nullptr;
    test_require(test_value(fp->trim_idle(full))==5*page && !test_value(fp->trim_idle(0)),
                 "trim FP32 and pooled rows independently without freeing the argument mappings");
    const auto capped=test_value(fp->predict_growth(positions-1,0,SIZE_MAX));
    test_require(capped.step.end==positions && capped.window.end==positions,"cap lookahead at the context");
  }
};
}
int main() { zero::KvGrowthTest::run(); }
