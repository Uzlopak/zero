// The fused merge must produce the exact scales and both byte planes of the
// separate attention merge and Q16 pack, including across prompt slices.
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <bit>
#include <cstring>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: attn_merge_q16_compact_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto load=[&](const char* name){return test_value(Qwen4ZeKernel::load(*context,argv[1],name));};
  const auto merge=load("attn_merge"),pack=load("q16_pack"),fused=load("attn_merge_q16_compact");
  const auto info=fused.kernel.info();
  test_require(info.registers==128 && info.subgroup_size==8 && !info.spill_bytes && !info.private_bytes,
      "unexpected merge + Q16 kernel resources");
  const auto u=[](uint32_t x){return ZeArg::u32(x);};
  const auto dev=[&](size_t bytes){return test_value(ZeBuffer::create(*context,bytes,ZeMemory::device));};
  constexpr uint32_t heads=16,width=256,k=heads*width,segments=32,slice=256;
  std::mt19937 rng(173);
  for (uint32_t m:{8u,24u,264u}) {
    const uint32_t rows=std::min(m,slice);
    auto partial=qwen4_test_noise(rng,rows*heads*segments*(width+2),2.f);
    auto partials=dev(partial.size()*4),compact=dev(partial.size()*4);
    auto grid=qwen4_test_upload(*context,std::vector<uint32_t>{2,rows,0,0});
    auto qg=qwen4_test_upload(*context,qwen4_test_noise(rng,2*m*k,4.f));
    auto step=qwen4_test_upload(*context,std::vector<uint32_t>{41,m,0,0});
    auto y=dev(m*k*4);
    const size_t size=size_t(m)*k/32*68;
    auto want=dev(size),got=dev(size);
    auto a=test_value(ZeBatch::create(*context,3)),b=test_value(ZeBatch::create(*context,2));
    for (uint32_t at=0;at<m;at+=slice) {
      const auto count=std::min(m-at,slice);
      const ZeArg gates(qg,at*2*k*4);
      test_ok(a.add("attn_merge",merge.kernel,{heads,count,1},{128,1,1},
          {partials,gates,ZeArg(y,at*k*4),step,u(heads),u(width),u(segments)}));
      test_ok(b.add("attn_merge_q16_compact",fused.kernel,{heads,count,1},{64,1,1},
          {compact,gates,got,u(m),u(heads),u(at),grid}));
    }
    test_ok(a.add("q16_pack",pack.kernel,{qwen4_pack_groups(m,k),1,1},{128,1,1},{y,y,want,step,u(m),u(k),u(5)}));
    test_ok(a.prepare());
    test_ok(b.prepare());
    for (uint32_t live:{1u,7u,8u,9u,16u,31u,32u,0u}) {
      for (uint32_t q=0;q<rows*heads;++q) for (uint32_t s=0;s<segments;++s) {
        const size_t start=(q*segments+s)*(width+2);
        const bool kept=live?s<=q%live:s==0 || (q+s)%3==0;
        partial[start+width]=kept?-float((s+q)%13):-INFINITY;
        partial[start+width+1]=kept?float(1+s%17):0.f;
        for (uint32_t j=0;j<width;++j)
          partial[start+j]=kept?(q?float(int((j*7+q+s)%41)-20)*0.0625f:0.f):std::bit_cast<float>(0x7fc12345u);
      }
      test_ok(context->copy(partials.mapped(),partial.data(),partials.size()));
      // Dense grids have one slot per visible 64-key chunk. A closed dense gate
      // (Z = 0) means sparse attention wrote all 32 slots, possibly with holes.
      const size_t stride=(live?live:segments)*(width+2);
      if (live && live<segments) for (size_t q=1;q<rows*heads;++q)
        std::memmove(partial.data()+q*stride,partial.data()+q*segments*(width+2),stride*4);
      test_ok(context->copy(compact.mapped(),partial.data(),rows*heads*stride*4));
      test_ok(context->copy(grid.data<uint32_t>()+2,&live,4));
      test_ok(a.run());
      test_ok(b.run());
      std::vector<uint32_t> x(size/4),z(size/4);
      test_ok(context->copy(x.data(),want.mapped(),size));
      test_ok(context->copy(z.data(),got.mapped(),size));
      test_require(x==z,"attention + Q16 differs for m="+std::to_string(m)+" live="+std::to_string(live));
    }
  }
}
