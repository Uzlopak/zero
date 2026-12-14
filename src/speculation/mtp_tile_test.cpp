// MTP tile projections preserve every FP32 output bit and untouched rows.
#include "layers/dense.hpp"
#include "runner/test_support.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"
#include <bit>
#include <cstring>

namespace {
using namespace zero;
void joined(ZeContext& ze,const std::string& directory,std::mt19937& rng,bool packed=true) {
  auto scalar=test_value(Qwen4ZeKernel::load(ze,directory,"mtp_join"));
  auto tiled=test_value(Qwen4ZeKernel::load(ze,directory,packed?"mtp_join_m_packed":"mtp_join_m"));
  test_require(tiled.kernel.info().registers<=128 && !tiled.kernel.info().spill_bytes &&
      !tiled.kernel.info().private_bytes,"join register budget");
  constexpr uint32_t h=2048,wide=4*h;
  for(uint32_t m:{1u,6u,8u,14u,16u}) {
    const auto upload=[&](size_t n) {
      auto buffer=test_value(ZeBuffer::create(ze,n*4,ZeMemory::device));
      const auto values=qwen4_test_noise(rng,n,1.f);
      test_ok(ze.copy(buffer.mapped(),values.data(),n*4));return buffer;
    };
    auto e=upload(size_t(m)*h),residual=upload(size_t(m)*wide),en=upload(h),hn=upload(wide);
    auto a=test_value(ZeBuffer::create(ze,size_t(m)*2*wide*4,ZeMemory::device));
    auto b=test_value(ZeBuffer::create(ze,a.size(),ZeMemory::device));
    auto batch=test_value(ZeBatch::create(ze,m+1));
    for(uint32_t t=0;t<m;++t)
      test_ok(batch.add("scalar",scalar.kernel,{16,1,1},{128,1,1},
          {ZeArg(e,size_t(t)*h*4),ZeArg(residual,size_t(t)*wide*4),en,hn,ZeArg(a,size_t(t)*2*wide*4),
           ZeArg::u32(h),ZeArg::f32(1e-6f)}));
    test_ok(batch.add("tile",tiled.kernel,{4,m,1},{128,1,1},{e,residual,en,hn,b,ZeArg::u32(h),ZeArg::f32(1e-6f)}));
    test_ok(batch.prepare());test_ok(batch.run());
    std::vector<uint32_t> want(a.size()/4),got(want.size());
    test_ok(ze.copy(want.data(),a.mapped(),a.size()));test_ok(ze.copy(got.data(),b.mapped(),b.size()));
    for(size_t i=0;i<want.size();++i) {
      const size_t at=packed?(i&~size_t(31))+(i&3)*8+((i>>2)&7):i;
      test_require(got[at]==want[i],"all logical MTP join bits");
    }
  }
}
void projection(ZeContext& ze,const std::string& directory,bool bf16,uint32_t k,uint32_t n,std::mt19937& rng,
                bool packed=false) {
  auto scalar=test_value(Qwen4ZeKernel::load(ze,directory,bf16?"ple_bf16":"dense_q5k"));
  auto tiled=test_value(Qwen4ZeKernel::load(ze,directory,bf16?"ple_bf16_m16":
      packed?"dense_q5k_m16_packed":"dense_q5k_m16"));
  const auto& info=tiled.kernel.info();
  test_require(info.registers<=128 && info.registers && !info.spill_bytes && !info.private_bytes &&
      info.required_subgroup_size==8,"SIMD8 within 128 registers, no spills/private memory");
  std::vector<uint8_t> data;
  if(bf16) {
    const auto values=qwen4_test_noise(rng,size_t(k)*n,1.f);
    data.resize(values.size()*2);
    for(size_t i=0;i<values.size();++i) {
      const auto bits=uint16_t(std::bit_cast<uint32_t>(values[i])>>16);
      std::memcpy(data.data()+i*2,&bits,2);
    }
  } else {
    const auto raw=qwen4_test_blocks(rng,size_t(n)*k/256,176,{0,2},.01f);
    data.resize(raw.size());
    test_ok(qwen4_ze_pack(GgufType::Q5_K,raw,data));
  }
  const auto device=[&](size_t bytes){ return test_value(ZeBuffer::create(ze,bytes,ZeMemory::device)); };
  auto weights=device(data.size());test_ok(ze.copy(weights.mapped(),data.data(),data.size()));
  const auto u=ZeArg::u32;
  for(uint32_t m:{1u,2u,6u,7u,8u,9u,14u,15u,16u}) {
    const auto values=qwen4_test_noise(rng,size_t(m)*k,1.f);
    auto x=device(values.size()*4);test_ok(ze.copy(x.mapped(),values.data(),values.size()*4));
    auto tiled_x=device(x.size());
    auto transposed=values;
    if(packed)for(size_t i=0;i<values.size();++i)
      transposed[(i&~size_t(31))+(i&3)*8+((i>>2)&7)]=values[i];
    test_ok(ze.copy(tiled_x.mapped(),transposed.data(),tiled_x.size()));
    const uint32_t split=bf16?n:n/2;
    auto a=device(size_t(m)*n*4),b=device(size_t(m+1)*split*4),c=device(size_t(m+1)*(n-split+1)*4);
    std::vector<uint32_t> guard(b.size()/4,0xdeadbeef),other(c.size()/4,0xdeadbeef);
    test_ok(ze.copy(b.mapped(),guard.data(),b.size()));test_ok(ze.copy(c.mapped(),other.data(),c.size()));
    auto batch=test_value(ZeBatch::create(ze,m+1));
    for(uint32_t t=0;t<m;++t) {
      const ZeArg in(x,size_t(t)*k*4),out(a,size_t(t)*n*4);
      if(bf16) test_ok(batch.add("scalar",scalar.kernel,{(n+31)/32,1,1},{128,1,1},{in,weights,out,u(k),u(n)}));
      else test_ok(batch.add("scalar",scalar.kernel,{(n+15)/16,1,1},{128,1,1},{in,weights,out,u(k),u(n)}));
    }
    if(bf16) test_ok(batch.add("tile",tiled.kernel,{(n+31)/32,1,1},{128,1,1},{x,weights,b,u(k),u(n),u(m)}));
    else test_ok(batch.add("tile",tiled.kernel,{(n+15)/16,1,1},{128,1,1},
        {tiled_x,weights,b,c,u(k),u(n),u(split),u(m)}));
    test_ok(batch.prepare());test_ok(batch.run());
    std::vector<uint32_t> expected(size_t(m)*n);
    test_ok(ze.copy(expected.data(),a.mapped(),a.size()));
    test_ok(ze.copy(guard.data(),b.mapped(),b.size()));test_ok(ze.copy(other.data(),c.mapped(),c.size()));
    for(uint32_t t=0;t<m;++t)
      for(uint32_t row=0;row<n;++row)
        test_require(expected[size_t(t)*n+row]==(row<split?guard[size_t(t)*split+row]:
            other[size_t(t)*(n-split)+row-split]),"all projection bits, m="+std::to_string(m));
    for(size_t i=size_t(m)*split;i<guard.size();++i)test_require(guard[i]==0xdeadbeef,"y guard");
    for(size_t i=size_t(m)*(n-split);i<other.size();++i)test_require(other[i]==0xdeadbeef,"z guard");
  }
}
}
int main(int argc,char** argv) {
  test_require(argc==2,"usage: mtp_tile_test KERNEL_DIR");
  auto ze=test_value(ZeContext::create());std::mt19937 rng(43);
  for(auto [k,n]:{std::pair{256u,19u},{2048u,128u},{8192u,33u}})projection(*ze,argv[1],false,k,n,rng);
  for(auto [k,n]:{std::pair{64u,33u},{2048u,128u}})projection(*ze,argv[1],true,k,n,rng);
  for(auto [k,n]:{std::pair{256u,19u},{2048u,128u},{4096u,2048u}})
    projection(*ze,argv[1],false,k,n,rng,true);
  joined(*ze,argv[1],rng);
  joined(*ze,argv[1],rng,false);
}
