// Each kernel against the CPU decoders on random blocks.
#include "qwen4/reference/qwen4_decode.hpp"
#include "qwen4/layers/qwen4_ze_dense.hpp"
#include "core/test_support.hpp"
#include "ze/ze_module.hpp"

#include <cmath>
#include <cstring>
#include <random>
#include <string>

int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc==2,"usage: qwen4_ze_dense_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  std::mt19937 rng(7);
  for (const auto type:{GgufType::IQ4_XS,GgufType::Q4_K,GgufType::Q5_K,GgufType::Q6_K}) {
    const std::string name=test_value(qwen4_ze_kernel(type));
    auto module=test_value(ZeModule::load(*context,std::string(argv[1])+"/"+name+".bin"));
    auto kernel=test_value(module.kernel(name));
    test_require(kernel.info().spill_bytes==0,name+" spills");
    for (const auto [k,n]:{std::pair{256u,1u},{512u,19u},{2048u,64u}}) {
      const size_t raw_row=test_value(qwen4_row_bytes(type,k)), blocks=k/256, block=raw_row/blocks;
      std::vector<uint8_t> raw(raw_row*(n+1));
      for (auto& byte:raw) byte=uint8_t(rng());
      // The FP16 block scales must be small finite numbers.
      for (size_t at=0;at<raw.size();at+=block) {
        const _Float16 d=_Float16(0.001f*float(1+rng()%7)), minimum=_Float16(0.002f);
        if (type==GgufType::Q6_K) std::memcpy(raw.data()+at+208,&d,2);
        else std::memcpy(raw.data()+at,&d,2);
        if (type==GgufType::Q4_K || type==GgufType::Q5_K) std::memcpy(raw.data()+at+2,&minimum,2);
      }
      const size_t packed_row=blocks*test_value(qwen4_ze_block_bytes(type));
      auto weights=test_value(ZeBuffer::create(*context,packed_row*(n+1)));
      test_ok(qwen4_ze_pack(type,raw,{weights.data<uint8_t>(),weights.size()}));
      auto x=test_value(ZeBuffer::create(*context,k*4));
      auto y=test_value(ZeBuffer::create(*context,(n+8)*4));
      for (uint32_t i=0;i<k;++i) x.data<float>()[i]=float(int(rng()%2001)-1000)/1000.f;
      for (uint32_t i=0;i<n+8;++i) y.data<float>()[i]=-777.f;
      auto batch=test_value(ZeBatch::create(*context,1));
      // Start one row in, as an expert's slice of a tensor does.
      test_ok(qwen4_ze_dense(batch,kernel,x,ZeArg(weights,packed_row),y,k,n));
      test_ok(batch.prepare());
      test_ok(batch.run());
      std::vector<float> row(k);
      for (uint32_t r=0;r<n;++r) {
        test_ok(qwen4_decode_row(type,std::span(raw).subspan((r+1)*raw_row,raw_row),row));
        double sum=0, magnitude=0;
        for (uint32_t i=0;i<k;++i) { sum+=double(row[i])*x.data<float>()[i]; magnitude+=std::abs(double(row[i])*x.data<float>()[i]); }
        test_require(std::abs(sum-y.data<float>()[r])<=2e-6*magnitude+1e-6,
            name+" k="+std::to_string(k)+" row "+std::to_string(r)+": "+std::to_string(y.data<float>()[r])+" != "+std::to_string(sum));
      }
      for (uint32_t i=n;i<n+8;++i) test_require(y.data<float>()[i]==-777.f,name+" wrote past its rows");
    }
  }
}
