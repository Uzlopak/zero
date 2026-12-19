#include "runner/kv_copy_source.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <array>
#include <semaphore>
#include <thread>

int main() {
  using namespace zero;
  auto context=test_value(ZeContext::create());
  constexpr size_t positions=16385,row=288,bytes=positions*row;
  auto parent=test_value(ZeBuffer::create(*context,bytes,ZeMemory::device));
  auto child=test_value(ZeBuffer::create(*context,bytes,ZeMemory::device));
  std::vector<uint8_t> in(bytes),out(bytes);
  for (size_t i=0;i<bytes;++i) in[i]=uint8_t(i*7+1);
  test_ok(context->copy(parent.mapped(),in.data(),bytes));
  const std::array<KvState,2> src{{{"blk.0.keys",&parent},{"blk.0.index_keys",&parent}}};
  const std::array<KvState,2> dst{{{"blk.0.keys",&child},{"blk.0.index_keys",&child}}};
  KvCopyOwner owner;
  const KvCopyScope scope{context.get(),&owner,42};
  auto ticket=owner.publish(scope,src,16384);
  test_require(KvCopyPin::attention("blk.0.values") && !KvCopyPin::attention("blk.0.index_pooled") &&
               !KvCopyPin::attention("mtp.0.keys") && !KvCopyPin::attention("taps"),
               "only append-only trunk KV can bypass the snapshot");
  test_require(!KvCopyPin::acquire(ticket,{context.get(),&child,42}),"reject unrelated group");
  test_require(!KvCopyPin::acquire(ticket,{context.get(),&owner,43}),"reject wrong layout");
  test_require(!KvCopyPin::acquire(ticket,{nullptr,&owner,42}),"reject different context");
  ZeCopyBatch batch;
  for (const auto end:std::array<size_t,4>{4096,7281,7282,16384}) {
    auto pin=KvCopyPin::acquire(ticket,scope);
    test_require(pin.has_value(),"published source remains live");
    std::ranges::fill(out,uint8_t{0x5a});
    test_ok(context->copy(child.mapped(),out.data(),bytes));
    std::vector<ZeCopyRegion> transfers;
    const size_t from=end==7282?7281:0;
    test_require(test_value(pin->append(dst,positions,from,end,transfers))==(end-from)*row &&
                 transfers.size()==1,"only the missing ordinary KV rows should move");
    test_ok(batch.run(*context,transfers));
    test_ok(context->copy(out.data(),child.mapped(),bytes));
    for (size_t i=0;i<bytes;++i) if (out[i]!=(i>=row*from && i<row*end?in[i]:0x5a))
      test_require(false,"private copy damaged a guard or missed a valid byte");
    test_require(!pin->append(dst,positions,0,positions,transfers),"never read unpublished rows");
    test_require(!pin->append(src,positions,0,end,transfers),"never overwrite the parent");
    auto other=dst;
    other[0].first="blk.1.keys";
    test_require(!pin->append(other,positions,0,end,transfers),"reject a different layer with the same shape");
  }
  auto pin=KvCopyPin::acquire(ticket,scope);
  std::binary_semaphore entered(0),retired(0);
  std::jthread reset([&]{entered.release();owner.retire();retired.release();});
  entered.acquire();
  test_require(!retired.try_acquire(),"source reused with a live copy pin");
  pin.reset();
  retired.acquire();
  test_require(!KvCopyPin::acquire(ticket,scope),"reset requests host fallback");
  auto next=owner.publish(scope,src,4096);
  test_require(!KvCopyPin::acquire(ticket,scope) && KvCopyPin::acquire(next,scope),
               "reusing a slot cannot revive an old checkpoint");
  auto advanced=owner.publish(scope,src,7282);
  test_require(KvCopyPin::acquire(next,scope).has_value(),"appending preserves a completed prefix");
  auto shorter=owner.publish(scope,src,4096);
  test_require(!KvCopyPin::acquire(advanced,scope) && KvCopyPin::acquire(shorter,scope),
               "publishing a shorter history retires old rows");
  test_ok(context->copy(out.data(),parent.mapped(),bytes));
  test_require(out==in,"copy changed the parent");
}
