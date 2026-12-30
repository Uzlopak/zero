// A variant of dflash2_attn_ze against the shipped kernel, byte for byte, over many positions: the number of context keys
// and the ring row of the first one decide which loops run. Each output has a guard behind it. Then ring_v across a 4 GiB
// boundary, split at every 256 bytes of a 128-row ring. Not part of the build.
//   check OLD_DIR NEW_DIR [MAX_POS]
// Since values-ahead shipped, the old side is build/studio/dflash2_attn_ze/shipped-pair-loop (scripts/studio_build.sh).
// Build from the repository root:
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/dflash2_attn_ze/check.cpp -Wl,--start-group build/libqwen4_ze.a
//     build/libzero_ze.a build/libzero_core.a build/librapidyaml.a build/libsimdjson.a -Wl,--end-group -lze_loader -lpthread
//     -o build/dflash2_attn_check
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include "ze/boundary.hpp"
#include <charconv>
#include <cstdio>
#include <cstring>

using namespace zero;
namespace {
struct Shape { uint32_t heads, kv_heads, ring, window, causal, rows, step, last; bool odd_values; };
constexpr size_t kGuard=4096;

// Noise; with `odd`, one value in 64 is any 32 bits, so that NaNs, infinities and denormals meet the sums.
std::vector<float> values(std::mt19937& rng, size_t n, bool odd) {
  auto v=qwen4_test_noise(rng,n,1.f);
  if (odd) for (size_t i=0;i<n;i+=64) { const uint32_t bits=uint32_t(rng()); std::memcpy(&v[i],&bits,4); }
  return v;
}
}

int main(int argc,char** argv) {
  test_require(argc>=3,"usage: check SHIPPED_DIR VARIANT_DIR [MAX_POS]");
  uint32_t most=~0u;
  if (argc>3) std::from_chars(argv[3],argv[3]+std::strlen(argv[3]),most);
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const auto shipped=test_value(Qwen4ZeKernel::load(c,argv[1],"dflash2_attn_ze"));
  const auto variant=test_value(Qwen4ZeKernel::load(c,argv[2],"dflash2_attn_ze"));
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  std::mt19937 rng(44);
  auto position=test_value(ZeBuffer::create(c,16));
  // Each shape: every position from 0 (in steps of `step`) to `last`.
  const std::vector<Shape> shapes{
      {16,2,2048,2048,1,8,1,4300,false}, {16,2,2048,2048,0,8,7,4300,true}, {16,2,2048,2048,1,1,5,4300,true},
      {16,2,2048,2048,1,3,11,4300,false}, {8,1,2048,2048,1,8,13,4300,true}, {4,4,512,512,1,8,3,1100,true},
      {16,2,128,64,1,8,1,400,true}, {16,2,128,128,0,8,1,400,false}, {16,2,135,131,1,8,1,600,true},
      // Blocks of more than 8 rows: the own keys take more than one turn.
      {16,2,2048,2048,0,9,17,600,true}, {16,2,2048,2048,0,17,19,600,true}, {16,2,512,512,1,16,23,600,false},
      {8,1,2048,2048,0,32,29,600,true}};
  size_t compared=0, wrong=0;
  for (const Shape& s:shapes) {
    const size_t q_n=size_t(s.rows)*s.heads*128, kv=size_t(s.kv_heads)*128, out_bytes=q_n*4;
    const size_t own=std::max<size_t>(s.rows,8);
    const auto q=qwen4_test_upload(c,values(rng,q_n,false)), bk=qwen4_test_upload(c,values(rng,own*kv,false));
    const auto bv=qwen4_test_upload(c,values(rng,own*kv,s.odd_values));
    const auto ck=qwen4_test_upload(c,values(rng,size_t(s.ring)*kv,false));
    const auto cv=qwen4_test_upload(c,values(rng,size_t(s.ring)*kv,s.odd_values));
    auto a=test_value(ZeBuffer::create(c,out_bytes+kGuard)), b=test_value(ZeBuffer::create(c,out_bytes+kGuard));
    const auto record=[&](const Qwen4ZeKernel& k,const ZeBuffer& out) {
      auto batch=test_value(ZeBatch::create(c,1));
      test_ok(batch.add("dflash2_attn_ze",k.kernel,{s.heads,s.rows,1},{128,1,1},
          {q,bk,bv,ck,cv,out,position,u(s.heads),u(s.kv_heads),u(s.window),u(s.ring),u(s.causal),u(s.rows)}));
      test_ok(batch.prepare());
      return batch;
    };
    auto old_batch=record(shipped,a), new_batch=record(variant,b);
    size_t here=0;
    for (uint32_t pos=0;pos<=std::min(s.last,most);pos+=s.step) {
      position.data<uint32_t>()[0]=pos;
      std::memset(a.mapped(),0xa5,out_bytes+kGuard);
      std::memset(b.mapped(),0xa5,out_bytes+kGuard);
      test_ok(old_batch.run());
      test_ok(new_batch.run());
      ++compared;
      if (std::memcmp(a.mapped(),b.mapped(),out_bytes+kGuard)!=0 && here++==0)
        std::printf("differs: heads %u kv %u ring %u window %u causal %u rows %u pos %u\n",s.heads,s.kv_heads,s.ring,
                    s.window,s.causal,s.rows,pos);
      if (here && wrong+here>20) break;
    }
    wrong+=here;
    std::printf("heads %u kv %u ring %u window %u causal %u rows %u: positions 0..%u step %u, %zu differ\n",s.heads,
                s.kv_heads,s.ring,s.window,s.causal,s.rows,std::min(s.last,most),s.step,here);
    std::fflush(stdout);
    if (wrong) return 1;
  }
  if (argc>3) { std::printf("%zu compared, all equal (boundary not run)\n",compared); return 0; }
  // ring_v across a 4 GiB boundary: a lost carry reads the copy 4 GiB lower, which holds zeros.
  const Shape s{16,2,128,128,1,8,1,0,false};
  const size_t q_n=size_t(s.rows)*s.heads*128, kv=size_t(s.kv_heads)*128, out_bytes=q_n*4, ring_bytes=size_t(s.ring)*kv*4;
  const auto q=qwen4_test_upload(c,values(rng,q_n,false)), bk=qwen4_test_upload(c,values(rng,8*kv,false));
  const auto bv=qwen4_test_upload(c,values(rng,8*kv,false)), ck=qwen4_test_upload(c,values(rng,size_t(s.ring)*kv,false));
  const auto content=values(rng,size_t(s.ring)*kv,false);
  auto a=test_value(ZeBuffer::create(c,out_bytes)), b=test_value(ZeBuffer::create(c,out_bytes));
  position.data<uint32_t>()[0]=200;
  size_t splits=0;
  for (size_t below=256;below<ring_bytes;below+=256) {
    auto memory=test_value(ZeBoundaryMemory::create(c,ring_bytes,below));
    test_ok(c.copy(memory->buffer().mapped(),content.data(),ring_bytes));
    for (const auto* k:{&shipped,&variant}) {
      auto batch=test_value(ZeBatch::create(c,1));
      test_ok(batch.add("dflash2_attn_ze",k->kernel,{s.heads,s.rows,1},{128,1,1},
          {q,bk,bv,ck,memory->buffer(),k==&shipped ? a : b,position,u(s.heads),u(s.kv_heads),u(s.window),u(s.ring),
           u(s.causal),u(s.rows)}));
      test_ok(batch.prepare());
      test_ok(batch.run());
    }
    ++splits;
    if (std::memcmp(a.mapped(),b.mapped(),out_bytes)!=0) {
      std::printf("differs across the boundary, %zu bytes below it\n",below);
      return 1;
    }
  }
  // The same for block_v, over 17 own rows (two turns and a single key).
  const uint32_t block=17;
  const size_t bq_n=size_t(block)*s.heads*128, bout_bytes=bq_n*4, bv_bytes=size_t(block)*kv*4;
  const auto bq=qwen4_test_upload(c,values(rng,bq_n,false)), bbk=qwen4_test_upload(c,values(rng,block*kv,false));
  const auto bcontent=values(rng,block*kv,false);
  const auto cv=qwen4_test_upload(c,values(rng,size_t(s.ring)*kv,false));
  auto ba=test_value(ZeBuffer::create(c,bout_bytes)), bb=test_value(ZeBuffer::create(c,bout_bytes));
  size_t block_splits=0;
  for (size_t below=256;below<bv_bytes;below+=256) {
    auto memory=test_value(ZeBoundaryMemory::create(c,bv_bytes,below));
    test_ok(c.copy(memory->buffer().mapped(),bcontent.data(),bv_bytes));
    for (const auto* k:{&shipped,&variant}) {
      auto batch=test_value(ZeBatch::create(c,1));
      test_ok(batch.add("dflash2_attn_ze",k->kernel,{s.heads,block,1},{128,1,1},
          {bq,bbk,memory->buffer(),ck,cv,k==&shipped ? ba : bb,position,u(s.heads),u(s.kv_heads),u(s.window),u(s.ring),
           u(0),u(block)}));
      test_ok(batch.prepare());
      test_ok(batch.run());
    }
    ++block_splits;
    if (std::memcmp(ba.mapped(),bb.mapped(),bout_bytes)!=0) {
      std::printf("differs across the boundary of block_v, %zu bytes below it\n",below);
      return 1;
    }
  }
  std::printf("%zu compared, all equal; %zu splits of ring_v and %zu of block_v across 4 GiB, all equal\n",compared,splits,
              block_splits);
  return 0;
}
