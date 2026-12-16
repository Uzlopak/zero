// Poisoned empty segments must behave exactly like zero-filled segments.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <bit>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: attn_merge_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto merge=test_value(Qwen4ZeKernel::load(*context,argv[1],"attn_merge"));
  test_require(!merge.kernel.info().spill_bytes && !merge.kernel.info().private_bytes,
      "merge kernel spills or uses private scratch");
  std::mt19937 rng(173);
  constexpr uint32_t width=256,heads=16,guard=0x5ac0de00u;
  const auto upload=[&]<class T>(const std::vector<T>& values) {
    auto b=test_value(ZeBuffer::create(*context,values.size()*sizeof(T),ZeMemory::device));
    test_ok(context->copy(b.mapped(),values.data(),b.size()));
    return b;
  };
  const auto read=[&](const ZeBuffer& b) {
    std::vector<uint32_t> words(b.size()/4);
    test_ok(context->copy(words.data(),b.mapped(),b.size()));
    return words;
  };
  for(const uint32_t segments:{1u,7u,16u,32u})for(const uint32_t tokens:{1u,3u,17u,256u}) {
    const size_t queries=size_t(tokens)*heads,stride=width+2;
    auto partial=qwen4_test_noise(rng,queries*segments*stride,2.f);
    for(size_t query=0;query<queries;++query)for(uint32_t s=0;s<segments;++s) {
      const size_t at=(query*segments+s)*stride;
      partial[at+width]=-float(s%7);
      partial[at+width+1]=float(1+rng()%17);
    }
    auto partials=upload(partial),qg=upload(qwen4_test_noise(rng,queries*2*width,4.f));
    auto step=upload(std::vector<uint32_t>{1024,tokens,0,0});
    const std::vector<uint32_t> initial(queries*width+32,guard);
    auto got=upload(initial);
    auto batch=test_value(ZeBatch::create(*context,1));
    test_ok(batch.add("attn_merge",merge.kernel,{heads,tokens,1},{128,1,1},
        {partials,qg,ZeArg(got,64),step,ZeArg::u32(heads),ZeArg::u32(width),ZeArg::u32(segments)}));
    test_ok(batch.prepare());
    for(const uint32_t pattern:{0u,1u,2u,3u}) {
      // Dense causal prefixes, sparse holes, all-live and single-segment queries.
      for(size_t query=0;query<queries;++query)for(uint32_t s=0;s<segments;++s) {
        const uint32_t live=1+uint32_t(query%segments);
        const bool kept=pattern==0?s<live:pattern==1?s==0 || (s+query)%3==0:pattern==2 || s==0;
        const size_t at=(query*segments+s)*stride;
        partial[at+width]=kept?-float(s%7):-INFINITY;
        partial[at+width+1]=kept?float(1+s%17):0.f;
        for(uint32_t i=0;i<width;++i)
          partial[at+i]=kept?float(int((i+s+query)%33)-16)*0.0625f:
              std::bit_cast<float>((i%3)==0?0x7fc12345u:(i%3)==1?0xff800000u:0x80000000u);
      }
      test_ok(context->copy(partials.mapped(),partial.data(),partials.size()));
      test_ok(batch.run());
      const auto output=read(got);
      for(size_t at=0;at<partial.size();at+=stride)
        if(partial[at+width]==-INFINITY) std::fill_n(partial.data()+at,width,0.f);
      test_ok(context->copy(partials.mapped(),partial.data(),partials.size()));
      test_ok(context->copy(got.mapped(),initial.data(),got.size()));
      test_ok(batch.run());
      const auto reference=read(got);
      test_require(reference==output,"merge bits differ: segments="+std::to_string(segments)+
          " tokens="+std::to_string(tokens)+" pattern="+std::to_string(pattern));
      for(size_t i=0;i<16;++i)
        test_require(output[i]==guard && output[output.size()-1-i]==guard,"merge output guard overwritten");
      for(size_t i=16;i<output.size()-16;++i)
        test_require(std::isfinite(std::bit_cast<float>(output[i])),"poison from an empty segment escaped");
    }
    // Recorded capacity exceeds the logical token count; inactive output stays untouched.
    const uint32_t active=tokens/2;
    test_ok(context->copy(static_cast<uint8_t*>(step.mapped())+4,&active,4));
    test_ok(context->copy(got.mapped(),initial.data(),got.size()));
    test_ok(batch.run());
    const auto tail=read(got);
    for(size_t i=16+size_t(active)*heads*width;i<tail.size();++i)
      test_require(tail[i]==guard,"inactive token was written");
  }
}
