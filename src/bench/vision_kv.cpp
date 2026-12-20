// Paired kernel diagnostic. End-to-end acceptance uses vision_inference_bench.
#include "reference/kv_nvfp4.hpp"
#include "layers/attn.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <array>
#include <iostream>

namespace {
using namespace zero;
constexpr uint32_t kv=2, heads=16, dim=256, top=2048, width=qwen4_qsa_row(top/qwen4_qsa_block);
constexpr size_t row_bytes=qwen4_nvfp4_bytes(dim);

template<class T>
[[nodiscard]] Result<ZeBuffer> upload(ZeContext& ctx,const std::vector<T>& data) {
  ZERO_ASSIGN(buf,ZeBuffer::create(ctx,data.size()*sizeof(T),ZeMemory::device_unfilled));
  ZERO_CHECK(ctx.copy(buf.mapped(),data.data(),buf.size()));
  return buf;
}

[[nodiscard]] Result<ZeBuffer> cache(ZeContext& ctx,std::mt19937& rng) {
  std::vector<uint8_t> data(8192*kv*row_bytes);
  for (size_t offset=0;offset<data.size();offset+=row_bytes) {
    auto x=qwen4_test_noise(rng,dim,1.5f);
    for (float& v:x) v=qwen4_bf16(v);
    ZERO_CHECK(qwen4_nvfp4_store(x,{data.data()+offset,row_bytes}));
  }
  return upload(ctx,data);
}

struct Shape { uint32_t start,rows; bool sparse; };
constexpr Shape shapes[]={{0,92,false},{0,256,false},{256,82,false},{338,1,false},
                          {1792,256,false},{2047,1,false},{7936,256,true},{8191,1,true}};

[[nodiscard]] Status run(int argc,char** argv) {
  if (argc!=3 && argc!=5)
    return failure("usage: vision_kv_bench BASE_KERNELS NEW_KERNELS [BASE_DENSE_NAME BASE_SPARSE_NAME]");
  ZERO_ASSIGN(ctx,ZeContext::create());
  std::mt19937 rng(314);
  ZERO_ASSIGN(key,cache(*ctx,rng));
  ZERO_ASSIGN(value,cache(*ctx,rng));
  std::cout<<"position,rows,sparse,base_us,new_us,change_pct\n";
  for (auto [start,n,sparse]:shapes) {
    const uint32_t runs=std::min(qwen4_attn_segments,(start+n+63)/64);
    std::vector<uint32_t> indices(n*(sparse?width:4));
    for (uint32_t t=0;t<n;++t) {
      if (!sparse) { indices[t*4]=start+t; continue; }
      // Every third four-token block, ending at the query position.
      indices[t*width]=top;
      for (uint32_t i=0;i<top;++i) {
        const uint32_t back=top-1-i;
        indices[t*width+1+i]=start+t-(back/4*12+back%4);
      }
    }
    ZERO_ASSIGN(q,upload(*ctx,qwen4_test_noise(rng,n*heads*dim,1.f)));
    ZERO_ASSIGN(selection,upload(*ctx,indices));
    ZERO_ASSIGN(out,ZeBuffer::create(*ctx,size_t(n)*heads*runs*(dim+2)*sizeof(float),ZeMemory::device));
    ZERO_ASSIGN(ref,ZeBuffer::create(*ctx,out.size(),ZeMemory::device));
    const char* name=sparse?"vision_attn_qsa_rows8_nvfp4":"vision_attn_g8_rows8_nvfp4";
    ZERO_ASSIGN(old,Qwen4ZeKernel::load(*ctx,argv[1],argc==5?argv[sparse?4:3]:name));
    ZERO_ASSIGN(now,Qwen4ZeKernel::load(*ctx,argv[2],name));
    ZERO_ASSIGN(base,ZeBatch::create(*ctx,4));
    ZERO_ASSIGN(trial,ZeBatch::create(*ctx,4));
    const auto u=ZeArg::u32;
    for (bool candidate:{false,true}) {
      auto& batch=candidate?trial:base;
      auto& kernel=candidate?now.kernel:old.kernel;
      auto& result=candidate?out:ref;
      for (int rep=0;rep<4;++rep) {
        if (sparse) ZERO_CHECK(batch.add("sparse",kernel,{kv,n,runs},{128,1,1},
                                        {q,result,key,value,selection,u(width),u(kv)}));
        else ZERO_CHECK(batch.add("dense",kernel,{kv,n,runs},{128,1,1},{q,result,key,value,selection,u(kv)}));
      }
      ZERO_CHECK(batch.prepare());
      ZERO_CHECK(batch.run(true));
    }
    std::vector<uint8_t> a(ref.size()),b(out.size());
    ZERO_CHECK(ctx->copy(a.data(),ref.mapped(),a.size()));
    ZERO_CHECK(ctx->copy(b.data(),out.mapped(),b.size()));
    if (a!=b) return failure("mismatched attention partials at position "+std::to_string(start));
    std::array<std::vector<double>,2> times;
    for (unsigned r=0;r<6;++r) for (unsigned arm:{r%2,1-r%2}) {
      auto& batch=arm?trial:base;
      ZERO_CHECK(batch.run(true));
      ZERO_ASSIGN(t,batch.timings());
      for (auto ms:t.dispatch_ms) times[arm].push_back(ms*1000);
    }
    auto median=[](auto& values) {
      std::sort(values.begin(),values.end());
      const size_t mid=values.size()/2;
      return (values[mid-1]+values[mid])/2;
    };
    if (times[0].size()!=24 || times[1].size()!=24) return failure("missing dispatch timestamps");
    const double before=median(times[0]),after=median(times[1]);
    std::cout<<start<<','<<n<<','<<sparse<<','<<before<<','<<after<<','<<100*(after/before-1)<<'\n';
  }
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) std::cerr<<status.error().message<<'\n';
  return status?0:1;
}
