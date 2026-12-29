// boundary DIR: moe_combine_decode and moe_hc_pack from DIR, each buffer in turn across a 4 GiB line at every
// 256-byte split, against moe_sum then hc_combine or hc_pack from DIR in plain buffers. A lost carry lands in a mapped
// page 4 GiB away (ZeBoundaryMemory): wrong words, no fault. `ze_studio --boundary` splits each buffer once.
//   g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/moe_sum/timing/boundary.cpp build/libqwen4_ze.a \
//     build/libzero_ze.a build/libzero_core.a build/librapidyaml.a -lze_loader -o build/moe_sum-boundary
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include "ze/boundary.hpp"

#include <algorithm>
#include <array>
#include <bit>
#include <cstdio>
#include <memory>
#include <string>

using namespace zero;
namespace {
constexpr uint32_t H=2048, streams=4, used=8, rank=256, rows=rank+streams;
const auto u=[](uint32_t v) { return ZeArg::u32(v); };
enum { kShared, kGate, kExperts, kRoutes, kBlock, kLow, kResidual, kNorms, kWeight, kBuffers };
using Words=std::array<std::vector<uint32_t>,3>;  // residual, norms, block
struct Kernels { Qwen4ZeKernel sum, combine, pack, fused_combine, fused_pack; };

// `split` is the buffer laid across the line with `below` of its bytes before it (kBuffers: none).
Words run(ZeContext& c,const Kernels& k,uint32_t m,bool norm,bool fused,
          const std::array<std::vector<uint32_t>,kBuffers>& data,int split,size_t below) {
  std::array<ZeBuffer,kBuffers> plain;
  std::unique_ptr<ZeBoundaryMemory> across;
  std::array<const ZeBuffer*,kBuffers> at{};
  for (int i=0;i<kBuffers;++i) {
    if (i==split) {
      across=test_value(ZeBoundaryMemory::create(c,data[i].size()*4,below));
      at[i]=&across->buffer();
    } else {
      plain[i]=test_value(ZeBuffer::create(c,data[i].size()*4,ZeMemory::device));
      at[i]=&plain[i];
    }
    test_ok(c.copy(at[i]->mapped(),data[i].data(),data[i].size()*4));
  }
  const ZeArg inject(*at[kLow],rank*4);
  auto batch=test_value(ZeBatch::create(c,2));
  if (fused && norm) {
    // moe_hc_pack takes the packed copy it no longer writes: the block buffer stands in and stays as it was.
    test_ok(batch.add("moe_hc_pack",k.fused_pack.kernel,{m,1,1},{128,1,1},
        {*at[kResidual],*at[kWeight],*at[kBlock],*at[kNorms],*at[kShared],*at[kLow],*at[kGate],*at[kExperts],*at[kRoutes],
         ZeArg::f32(1e-6f)}));
  } else if (fused) {
    test_ok(batch.add("moe_combine_decode",k.fused_combine.kernel,{H/128,m,1},{128,1,1},
        {*at[kShared],*at[kGate],*at[kExperts],*at[kRoutes],*at[kBlock],inject,*at[kResidual],u(rows)}));
  } else {
    test_ok(batch.add("moe_sum",k.sum.kernel,{H/128,m,1},{128,1,1},
        {*at[kShared],*at[kGate],*at[kExperts],*at[kRoutes],*at[kBlock],u(H),u(used)}));
    if (norm)
      test_ok(batch.add("hc_pack",k.pack.kernel,{m*streams,1,1},{128,1,1},
          {*at[kResidual],*at[kWeight],*at[kBlock],*at[kNorms],*at[kBlock],*at[kLow],ZeArg::f32(1e-6f),u(1)}));
    else
      test_ok(batch.add("hc_combine",k.combine.kernel,{H/128,m*streams,1},{128,1,1},
          {*at[kResidual],*at[kBlock],inject,u(H),u(streams),u(rows)}));
  }
  test_ok(batch.prepare());
  test_ok(batch.run(false));
  Words out;
  const int read[]={kResidual,kNorms,kBlock};
  for (int i=0;i<3;++i) {
    out[i].resize(data[read[i]].size());
    test_ok(c.copy(out[i].data(),at[read[i]]->data<char>(),out[i].size()*4));
  }
  return out;
}
}

int main(int argc,char** argv) {
  if (argc!=2) { std::fprintf(stderr,"boundary DIR\n"); return 2; }
  auto context=test_value(ZeContext::create()); auto& c=*context; const std::string dir=argv[1];
  const auto load=[&](const char* name) { return test_value(Qwen4ZeKernel::load(c,dir,name)); };
  const Kernels k{load("moe_sum"),load("hc_combine"),load("hc_pack"),load("moe_combine_decode"),load("moe_hc_pack")};
  const char* names[]={"shared","gate","experts","routes","block","low","residual","norms","weight"};
  std::mt19937 rng(5);
  int wrong_in_all=0;
  for (const uint32_t m:{3u,9u}) {
    std::array<std::vector<uint32_t>,kBuffers> data;
    const auto noise=[&](int i,size_t words,float scale) {
      for (const float v:qwen4_test_noise(rng,words,scale)) data[i].push_back(std::bit_cast<uint32_t>(v));
    };
    noise(kShared,size_t(m)*H,1.f); noise(kGate,size_t(m)*16,3.f); noise(kExperts,size_t(m)*used*H,1.f);
    noise(kBlock,size_t(m)*H,1.f); noise(kLow,std::max<size_t>(size_t(m)*rows,256),2.f);
    noise(kResidual,size_t(m)*H*streams,1.f); noise(kNorms,std::max<size_t>(size_t(m)*streams,256),1.f);
    noise(kWeight,size_t(H)*streams,1.f);
    for (uint32_t t=0;t<m;++t) {  // eight expert ids, then eight weights, a token
      for (uint32_t s=0;s<used;++s) data[kRoutes].push_back(rng()%256);
      for (uint32_t s=0;s<used;++s) data[kRoutes].push_back(std::bit_cast<uint32_t>(float(rng()%1000)/4000.f));
    }
    data[kGate].resize(std::max<size_t>(data[kGate].size(),256),0);
    data[kRoutes].resize(std::max<size_t>(data[kRoutes].size(),256),0);
    for (const bool norm:{false,true}) {
      const Words want=run(c,k,m,norm,false,data,kBuffers,0);
      int runs=0, wrong=0;
      for (int split=0;split<kBuffers;++split) {
        if (!norm && (split==kNorms || split==kWeight)) continue;
        for (size_t below=256;below<data[split].size()*4;below+=256) {
          const Words got=run(c,k,m,norm,true,data,split,below);
          ++runs;
          // moe_sum writes the block; moe_hc_pack keeps it in registers.
          if (got[0]!=want[0] || got[1]!=want[1] || (!norm && got[2]!=want[2])) {
            if (wrong++<4) std::printf("WRONG %s, %s across at %zu\n",norm?"moe_hc_pack":"moe_combine_decode",names[split],below);
          }
        }
      }
      std::printf("%u tokens, %s: %d placements, %d wrong\n",m,norm?"moe_hc_pack":"moe_combine_decode",runs,wrong);
      std::fflush(stdout);
      wrong_in_all+=wrong;
    }
  }
  return wrong_in_all?1:0;
}
