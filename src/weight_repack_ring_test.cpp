#include "weight_repack.hpp"
#include "model_moe_pack.hpp"
#include "q8_codec.hpp"
#include "gguf.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <cstring>
#include <cstdlib>
#include <vector>
#include <unistd.h>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create(false));
  // Each tensor fills a slot exactly; the third tensor must retire slot zero.
  constexpr uint32_t rows=8,blocks=1,experts=8;
  constexpr size_t bytes=rows*blocks*experts*36;
  alignas(4) std::array<uint8_t,bytes> source{};
  std::array<std::vector<uint8_t>,5> expected;
  std::vector<Buffer> outputs;
  auto gpu=test_value(WeightRepack::create(ctx,source.data(),source.size(),
      {.discard_source=false,.staging_bytes=bytes}));
  for (size_t tensor=0;tensor<expected.size();++tensor) {
    for (size_t i=0;i<bytes;++i) source[i]=uint8_t(i*73+tensor*53);
    expected[tensor].resize(bytes);
    pack_xmx_nvfp4(source,expected[tensor].data(),rows,blocks,experts,false);
    outputs.push_back(test_value(Buffer::create(ctx,bytes+64,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT)));
    std::memset(outputs.back().mapped(),0xa5,bytes+64);
    test_ok(gpu->queue_xmx(source,outputs.back(),rows,blocks,experts,false,false));
    if (tensor==1)
      test_require(gpu->stats().submissions==2 && gpu->stats().waits==0 &&
          gpu->stats().max_in_flight==2,"ring waited before either slot needed reuse");
  }
  // Invalid work must not submit a partial command or poison the next flush.
  test_require(!gpu->queue_xmx(source,outputs.back(),0,blocks,experts,false,false),
      "queued XMX accepted an invalid shape");
  test_ok(gpu->flush()); test_ok(gpu->flush());
  for (size_t i=0;i<outputs.size();++i) {
    test_require(std::memcmp(outputs[i].mapped(),expected[i].data(),bytes)==0,
        "slot reuse or parameter lifetime corrupted queued XMX output");
    test_require(std::all_of(outputs[i].data<uint8_t>()+bytes,outputs[i].data<uint8_t>()+bytes+64,
        [](uint8_t v){return v==0xa5;}),"queued XMX overwrote its guard");
  }
  // Mix dense and expert jobs in one slot, including overlapping scale words.
  auto dense=test_value(Buffer::create(ctx,9*32,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
  auto scales=test_value(Buffer::create(ctx,20,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
  const auto raw=std::span(source).first(9*34);
  const auto split=test_value(pack_q8_rows(raw));
  test_ok(gpu->queue_split(raw.first(3*34),dense,scales,0,9));
  test_ok(gpu->queue_split(raw.subspan(3*34),dense,scales,3,9));
  constexpr size_t small_bytes=bytes/experts*2;
  std::vector<uint8_t> small_expected(small_bytes);
  pack_xmx_nvfp4(std::span(source).first(small_bytes),small_expected.data(),rows,blocks,2,false);
  test_ok(gpu->queue_xmx(std::span(source).first(small_bytes),outputs[0],rows,blocks,2,false,false));
  const auto before=gpu->stats();
  test_ok(gpu->flush());
  test_require(gpu->stats().submissions==before.submissions+1,"dense jobs were not batched");
  test_require(std::memcmp(dense.mapped(),split.payload.data(),9*32)==0 &&
      std::memcmp(scales.mapped(),split.scales.data(),20)==0,"ring changed odd dense scale bits");
  test_require(std::memcmp(outputs[0].mapped(),small_expected.data(),small_bytes)==0,
      "mixed shader jobs reused another job's source or parameters");
  // Destruction drains submitted commands while their output owners are alive.
  std::fill(source.begin(),source.end(),uint8_t(19));
  pack_xmx_nvfp4(source,expected[0].data(),rows,blocks,experts,false);
  test_ok(gpu->queue_xmx(source,outputs[0],rows,blocks,experts,false,false));
  gpu.reset();
  test_require(std::memcmp(outputs[0].mapped(),expected[0].data(),bytes)==0,
      "repack destruction released a live command or input slot");
  {
    // The span is backed by valid storage, but its second chunk is outside the
    // repacker's borrowed mapping. Failure must retire the submitted first chunk.
    alignas(4) std::array<uint8_t,34*256> invalid{};
    auto rollback=test_value(WeightRepack::create(ctx,invalid.data(),invalid.size()/2,
        {.discard_source=false,.staging_bytes=invalid.size()/2}));
    auto payload=test_value(Buffer::create(ctx,256*32,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    auto scale=test_value(Buffer::create(ctx,128*4,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    test_require(!rollback->queue_split(invalid,payload,scale,0,256),"queued read escaped borrowed mapping");
    const auto submitted=rollback->stats().submissions;
    test_require(submitted==1 && rollback->stats().waits==1,"failed read left an earlier slot live");
    test_ok(rollback->flush());
    test_require(rollback->stats().submissions==submitted,"failed batch retained stale destinations");
    test_ok(rollback->queue_split(std::span(invalid).first(34*9),payload,scale,0,9));
    test_ok(rollback->flush());
  }
  {
    constexpr size_t file_blocks=384,slot=34*128;
    std::vector<uint8_t> file_bytes(32+34*file_blocks);
    std::memcpy(file_bytes.data(),"GGUF\3\0\0\0",8);
    for (size_t i=32;i<file_bytes.size();++i) file_bytes[i]=uint8_t(i*37+i/11);
    char path[]="zero-repack-read-XXXXXX";
    const int fd=mkstemp(path); test_require(fd>=0,"ring file fixture open failed");
    test_require(write(fd,file_bytes.data(),file_bytes.size())==ssize_t(file_bytes.size()),"ring fixture write failed");
    auto file=test_value(GgufFile::open(path));
    test_require(unlink(path)==0,"ring fixture unlink failed");
    auto file_gpu=test_value(WeightRepack::create(ctx,file,{.discard_source=false,.staging_bytes=slot}));
    auto payload=test_value(Buffer::create(ctx,file_blocks*32,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    auto scale=test_value(Buffer::create(ctx,file_blocks*2,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    const auto reference=test_value(pack_q8_rows(std::span(file_bytes).subspan(32)));
    const auto file_source=std::span(file.data()+32,34*file_blocks);
    test_ok(file_gpu->queue_split(file_source,payload,scale,0,file_blocks)); test_ok(file_gpu->flush());
    test_require(file_gpu->stats().file_bytes==34*file_blocks && file_gpu->stats().submissions==3,
        "file ring did not reuse both bounded input slots");
    test_require(std::memcmp(payload.mapped(),reference.payload.data(),file_blocks*32)==0 &&
        std::memcmp(scale.mapped(),reference.scales.data(),file_blocks*2)==0,"file ring changed Q8 bits");
    test_ok(file_gpu->queue_split(file_source.first(slot),payload,scale,0,file_blocks));
    test_require(ftruncate(fd,0)==0,"ring fixture truncate failed");
    const auto failed=file_gpu->queue_split(file_source,payload,scale,0,file_blocks);
    test_require(!failed && failed.error().code==ErrorCode::io,"ring ignored a file read failure");
    test_ok(file_gpu->flush());
    test_require(close(fd)==0,"ring fixture close failed");
  }
}
