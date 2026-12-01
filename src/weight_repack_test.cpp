#include "weight_repack.hpp"
#include "model_moe_pack.hpp"
#include "q8_codec.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <cstring>
#include <iostream>
#include <sys/mman.h>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create(false));
  const auto memory=ctx.memory_properties();
  for (uint32_t i=0;i<memory.memoryTypeCount;++i)
    std::cout<<"memory_type="<<i<<" flags="<<memory.memoryTypes[i].propertyFlags<<'\n';
  constexpr size_t capacity=2*1024*1024;
  auto* mapping=static_cast<uint8_t*>(mmap(nullptr,capacity,PROT_READ|PROT_WRITE,
      MAP_PRIVATE|MAP_ANONYMOUS,-1,0));
  test_require(mapping!=MAP_FAILED,"repack fixture mmap failed");
  {
    // Small staging capacity deliberately crosses expert and dense block chunks.
    auto gpu=test_value(WeightRepack::create(ctx,mapping,capacity,
        {.discard_source=false,.writable_source=true,.staging_bytes=262144}));
    for (uint32_t blocks : {1u,3u,16u,19u,32u})
      for (bool staging : {false,true}) for (bool q8 : {false,true}) for (bool gate : {false,true}) {
      constexpr uint32_t rows=24,experts=7;
      const size_t bytes=size_t(rows)*blocks*experts*(gate?2:1)*(q8?68:36);
      auto raw=std::span(mapping+32,bytes);
      for (size_t i=0;i<bytes;++i) raw[i]=uint8_t(i*73+i/7);
      std::vector<uint8_t> expected(bytes);
      if (q8) pack_xmx_q8(raw,expected.data(),rows,blocks,experts,gate);
      else pack_xmx_nvfp4(raw,expected.data(),rows,blocks,experts,gate);
      auto output=test_value(Buffer::create(ctx,bytes+64,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
      std::memset(output.mapped(),0xa5,output.size());
      test_ok(gpu->xmx(raw,output,rows,blocks,experts,gate,q8,staging));
      test_require(std::memcmp(output.mapped(),expected.data(),bytes)==0,"GPU XMX layout differs from serial CPU bytes");
      test_require(std::all_of(output.data<uint8_t>()+bytes,output.data<uint8_t>()+output.size(),
          [](uint8_t v){return v==0xa5;}),"GPU XMX overwrote destination guard");
    }
    for (bool staging : {false,true}) {
      constexpr size_t blocks=9001;
      auto raw=std::span(mapping+34,blocks*34);
      for (size_t i=0;i<raw.size();++i) raw[i]=uint8_t(i*37+i/11);
      const auto expected=test_value(pack_q8_rows(raw));
      auto payload=test_value(Buffer::create(ctx,blocks*32+64,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
      auto scales=test_value(Buffer::create(ctx,((blocks+1)/2)*4+64,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
      std::memset(payload.mapped(),0xa5,payload.size()); std::memset(scales.mapped(),0xa5,scales.size());
      // Odd matrix boundaries exercise low/high scale parity across dispatches.
      test_ok(gpu->split(raw.first(3*34),payload,scales,0,blocks,staging));
      test_ok(gpu->split(raw.subspan(3*34),payload,scales,3,blocks,staging));
      test_require(std::memcmp(payload.mapped(),expected.payload.data(),blocks*32)==0,"GPU dense Q8 payload differs");
      test_require(std::memcmp(scales.mapped(),expected.scales.data(),expected.scales.size()*4)==0,"GPU dense Q8 scales/padding differ");
      test_require(std::all_of(payload.data<uint8_t>()+blocks*32,payload.data<uint8_t>()+payload.size(),
          [](uint8_t v){return v==0xa5;}),"GPU dense split overwrote guard");
      test_require(std::all_of(scales.data<uint8_t>()+expected.scales.size()*4,scales.data<uint8_t>()+scales.size(),
          [](uint8_t v){return v==0xa5;}),"GPU dense scales overwrote guard");
      test_require(!gpu->split(raw.first(35),payload,scales,0,blocks,staging),"GPU split accepted partial block");
      test_require(!gpu->split(std::span(mapping+35,34),payload,scales,0,blocks,staging),"GPU split accepted unaligned scale");
    }
    Buffer empty;
    test_require(!gpu->xmx({},empty,0,0,0,false,false),"GPU repack accepted empty shape");
  }
  {
    const auto raw=std::span(mapping+34,34*9);
    const auto expected=test_value(pack_q8_rows(raw));
    test_require(mprotect(mapping,capacity,PROT_READ)==0,"readonly source protection failed");
    auto gpu=test_value(WeightRepack::create(ctx,mapping,capacity,{.discard_source=false,.staging_bytes=32768}));
    auto payload=test_value(Buffer::create(ctx,9*32,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    auto scales=test_value(Buffer::create(ctx,20,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    test_ok(gpu->split(raw,payload,scales,0,9));
    test_require(std::memcmp(payload.mapped(),expected.payload.data(),9*32)==0 &&
        std::memcmp(scales.mapped(),expected.scales.data(),20)==0,"readonly source staging differs");
  }
  {
    auto gpu=test_value(WeightRepack::create(ctx,mapping,capacity,{.discard_source=false,.staging_bytes=32768}));
    std::vector<Buffer> payloads,scales;
    std::vector<Q8PackedRows> expected;
    for (uint32_t tensor=0;tensor<13;++tensor) {
      // More than one staging batch; each source can be reused after enqueue.
      auto raw=std::span(mapping+34,34*127);
      test_require(mprotect(mapping,capacity,PROT_READ|PROT_WRITE)==0,"batch fixture protection failed");
      for (size_t i=0;i<raw.size();++i) raw[i]=uint8_t(i*37+tensor*53);
      expected.push_back(test_value(pack_q8_rows(raw)));
      payloads.push_back(test_value(Buffer::create(ctx,127*32,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT)));
      scales.push_back(test_value(Buffer::create(ctx,64*4,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT)));
      test_ok(gpu->queue_split(raw,payloads.back(),scales.back(),0,127));
    }
    test_ok(gpu->flush());
    test_require(gpu->stats().submissions==2 && gpu->stats().dispatches>=13 && gpu->stats().dispatches<=26,
        "dense tensors were not batched into shared submissions");
    for (size_t i=0;i<payloads.size();++i)
      test_require(std::memcmp(payloads[i].mapped(),expected[i].payload.data(),127*32)==0 &&
          std::memcmp(scales[i].mapped(),expected[i].scales.data(),64*4)==0,"batched dense output or parameter lifetime differs");
    const auto raw=std::span(mapping+34,34*9);
    const auto odd=test_value(pack_q8_rows(raw));
    auto payload=test_value(Buffer::create(ctx,9*32,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    auto scale=test_value(Buffer::create(ctx,20,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    test_ok(gpu->queue_split(raw.first(3*34),payload,scale,0,9));
    test_ok(gpu->queue_split(raw.subspan(3*34),payload,scale,3,9));
    test_ok(gpu->flush());
    test_require(std::memcmp(payload.mapped(),odd.payload.data(),9*32)==0 &&
        std::memcmp(scale.mapped(),odd.scales.data(),20)==0,"batched odd scale boundary changed bits");
  }
  test_require(munmap(mapping,capacity)==0,"repack fixture munmap failed");
}
