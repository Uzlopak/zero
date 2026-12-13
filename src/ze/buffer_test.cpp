// USM buffers and views of them. Needs the GPU, not any kernel.
#include <cstring>
#include "ze/buffer.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <limits>
#include <vector>

int main() {
  using namespace zero;
  auto ctx=test_value(ZeContext::create());
  constexpr size_t bytes=4096;

  const ZeBuffer empty;
  test_require(!empty.mapped() && !empty.size() && !empty.weights(),"a default buffer is not empty");
  test_require(!ZeBuffer::view(empty,0,1),"a view of an empty buffer was accepted");
  test_require(!ZeBuffer::create(*ctx,0),"a buffer of no bytes was accepted");
  test_require(!ZeBuffer::create(*ctx,bytes,static_cast<ZeMemory>(99)),"an unknown kind of memory was accepted");

  // Both kinds start as zeros and report their size; device memory is read through the context.
  // Host memory is only copied to and from: the GPU's copy of it comes back as written.
  {
    auto host=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::host));
    auto device=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::device));
    auto back=test_value(ZeBuffer::create(*ctx,bytes,ZeMemory::host));
    for (size_t i=0;i<bytes;++i) host.data<uint8_t>()[i]=uint8_t(i*7);
    test_ok(ctx->copy(device.mapped(),host.mapped(),bytes));
    test_ok(ctx->copy(back.mapped(),device.mapped(),bytes));
    test_require(std::memcmp(back.mapped(),host.mapped(),bytes)==0,"host memory round trip differs");
  }
  for (const ZeMemory memory:{ZeMemory::shared,ZeMemory::device}) {
    auto buffer=test_value(ZeBuffer::create(*ctx,bytes,memory));
    test_require(buffer.mapped() && buffer.size()==bytes && !buffer.weights(),"a new buffer is wrong");
    test_require(reinterpret_cast<uintptr_t>(buffer.mapped())%64==0,"a buffer is not 64-byte aligned");
    std::vector<uint8_t> host(bytes,0xff);
    test_ok(ctx->copy(host.data(),buffer.mapped(),bytes));
    test_require(std::ranges::all_of(host,[](uint8_t v) { return v==0; }),"a new buffer is not zero-filled");
  }

  auto owner=test_value(ZeBuffer::create(*ctx,bytes));
  auto plain=test_value(ZeBuffer::view(owner,256,512));
  test_require(plain.data<char>()==owner.data<char>()+256 && plain.size()==512,"view offset or size is wrong");
  test_require(!plain.weights(),"a view of plain memory counts as weights");
  test_require(!ZeBuffer::view(owner,0,0),"an empty view was accepted");
  test_require(!ZeBuffer::view(owner,bytes,1) && !ZeBuffer::view(owner,1,bytes),"a view past its owner was accepted");
  test_require(!ZeBuffer::view(owner,1,std::numeric_limits<size_t>::max()),"a view size that wraps was accepted");

  // A view of weights, and a view of that view, are weights: the bandwidth ledger counts them.
  owner.mark_weights();
  auto part=test_value(ZeBuffer::view(owner,0,1024));
  test_require(part.weights() && test_value(ZeBuffer::view(part,64,64)).weights(),"a view of weights lost the tag");

  // Moving takes everything, and destroying a view frees nothing.
  owner.data<uint32_t>()[0]=0x12345678u;
  auto moved=std::move(owner);
  test_require(moved.size()==bytes && moved.weights() && !owner.mapped() && !owner.size() && !owner.weights(),
               "a move left something behind");
  { auto gone=std::move(part); }
  test_require(moved.data<uint32_t>()[0]==0x12345678u,"destroying a view touched its owner");
  auto& same=moved;
  moved=std::move(same);
  test_require(moved.size()==bytes && moved.data<uint32_t>()[0]==0x12345678u,"self-move lost the buffer");
  return 0;
}
