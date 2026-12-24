// dit_pack and dit_gemm against the CPU matrix product, for both weight types and the SwiGLU input.
#include "core/test_support.hpp"
#include "qwen-image/dit_tiles.hpp"
#include "reference/qwen-image/ops.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

int main(int argc, char** argv) {
  using namespace zero;
  using namespace zero::qwen_image;
  test_require(argc==2,"usage: qwen_image_dit_gemm_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto pack=test_value(Qwen4ZeKernel::load(*context,argv[1],"dit_pack"));
  const auto gemm=test_value(Qwen4ZeKernel::load(*context,argv[1],"dit_gemm"));
  std::mt19937 rng(3);
  struct Case { uint32_t m, k, n; GgufType type; bool swiglu; };
  for (const Case c:{Case{1,256,16,GgufType::Q4_K,false},Case{77,512,48,GgufType::Q4_K,false},
                     Case{130,256,32,GgufType::Q5_K,false},Case{20,768,16,GgufType::Q5_K,true}}) {
    const size_t block=c.type==GgufType::Q5_K?176:144, rows=size_t(c.n)*c.k/256;
    const auto raw=qwen4_test_blocks(rng,rows,block,{0,2},1e-3f);
    const Matrix w{c.type,raw,c.n,c.k};
    const uint32_t stride=c.swiglu?2*c.k:c.k, m16=(c.m+15)/16*16;
    auto x=qwen4_test_noise(rng,size_t(c.m)*stride,2.0f);
    // Magnitudes differ between tokens and between blocks of channels.
    for (size_t i=0;i<x.size();++i) x[i]*=float(1u<<((i/32)%7))/16.0f;
    std::vector<float> plain=x;
    if (c.swiglu) {
      plain.assign(size_t(c.m)*c.k,0);
      for (size_t t=0;t<c.m;++t)
        for (size_t i=0;i<c.k;++i)
          plain[t*c.k+i]=x[t*stride+i]/(1+std::exp(-x[t*stride+i]))*x[t*stride+c.k+i];
    }
    const auto tiled=test_value(tile_weight(w));
    const auto in=qwen4_test_upload(*context,x);
    const auto weights=qwen4_test_upload(*context,tiled.words);
    const auto words=test_value(ZeBuffer::create(*context,size_t(m16)*(c.k/32)*(8+64)));
    const auto y=qwen4_test_upload(*context,std::vector<float>(size_t(c.m+1)*c.n,7.0f));
    auto batch=test_value(ZeBatch::create(*context,2));
    test_ok(batch.add("dit_pack",pack.kernel,{m16,c.k/32,1},{8,1,1},
        {in,words,ZeArg::u32(c.m),ZeArg::u32(c.k),ZeArg::u32(stride),ZeArg::u32(c.swiglu)}));
    test_ok(batch.add("dit_gemm",gemm.kernel,{(c.m+63)/64,c.n/16,1},{8,1,1},
        {words,weights,y,ZeArg::u32(c.m),ZeArg::u32(c.k),ZeArg::u32(c.n),ZeArg::u32(tiled.five)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    const auto want=test_value(linear(w,plain));
    qwen4_test_close("gemm "+std::to_string(c.m)+"x"+std::to_string(c.k)+"x"+std::to_string(c.n),
        std::span(y.data<float>(),want.size()),want);
    for (size_t i=want.size();i<size_t(c.m+1)*c.n;++i) test_require(y.data<float>()[i]==7.0f,"wrote past the last token");
  }
}
