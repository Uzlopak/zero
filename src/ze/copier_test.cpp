// Pipelined host-to-device copies. Needs the GPU, not any kernel.
#include "ze/copier.hpp"
#include "core/test_support.hpp"
#include <cstring>
#include <vector>

int main() {
  using namespace zero;
  auto ctx=test_value(ZeContext::create());
  constexpr size_t chunk=1u<<20, chunks=7, tail=12345, total=chunk*chunks+tail;
  auto device=test_value(ZeBuffer::create(*ctx,total,ZeMemory::device));
  auto copier=test_value(ZeCopier::create(*ctx,chunk));
  test_require(copier.capacity()==chunk,"wrong slot size");
  test_require(!copier.submit(device.mapped(),1),"a copy without a slot was accepted");
  std::vector<uint8_t> want(total);
  for (size_t i=0;i<total;++i) want[i]=uint8_t(i*31+i/chunk);
  // More chunks than slots, so a slot is reused only after its copy ended.
  for (size_t at=0;at<total;at+=chunk) {
    const size_t count=std::min(chunk,total-at);
    const auto slot=test_value(copier.acquire());
    test_require(slot.size()==chunk,"a slot is not whole");
    std::memcpy(slot.data(),want.data()+at,count);
    test_ok(copier.submit(static_cast<char*>(device.mapped())+at,count));
  }
  test_ok(copier.wait());
  test_ok(copier.wait());
  std::vector<uint8_t> back(total);
  test_ok(ctx->copy(back.data(),device.mapped(),total));
  test_require(back==want,"the copied bytes differ");
  test_require(test_value(copier.acquire()).size()==chunk,"no slot after waiting");
  test_require(!copier.submit(device.mapped(),chunk+1),"a copy larger than a slot was accepted");
  ZeCopier moved=std::move(copier);
  test_require(moved.capacity()==chunk && !copier.capacity() && !copier.acquire(),"a moved-from copier still works");
  test_require(!ZeCopier::create(*ctx,0),"an empty copier was made");
  return 0;
}
