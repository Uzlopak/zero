#include "runner/sampling.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "runner/model_sampler.hpp"

#include <algorithm>
#include <bit>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: sampling_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto sample=test_value(Qwen4ZeKernel::load(*context,argv[1],"sample"));
  auto mass=test_value(Qwen4ZeKernel::load(*context,argv[1],"sample_mass"));
  auto pick=test_value(Qwen4ZeKernel::load(*context,argv[1],"sample_pick_pairs"));
  test_require(mass.kernel.info().local_bytes==128 && !mass.kernel.info().private_bytes &&
      !mass.kernel.info().spill_bytes,"mass pass resource regression");
  test_require(pick.kernel.info().local_bytes==32768 && !pick.kernel.info().private_bytes &&
      !pick.kernel.info().spill_bytes,"pick pass resource regression");
  std::mt19937 rng(239);
  constexpr uint32_t guard=0x5ac0de00u;
  const auto upload=[&]<class T>(const std::vector<T>& values) {
    auto b=test_value(ZeBuffer::create(*context,values.size()*sizeof(T),ZeMemory::device));
    test_ok(context->copy(b.mapped(),values.data(),b.size()));
    return b;
  };
  const auto read=[&](const ZeBuffer& b) {
    auto host=test_value(ZeBuffer::create(*context,b.size()));
    test_ok(context->copy(host.mapped(),b.mapped(),b.size()));
    std::vector<uint32_t> words(b.size()/4);
    std::memcpy(words.data(),host.mapped(),b.size());
    return words;
  };
  for(const uint32_t vocab:{1u,37u,4097u,65017u,248320u}) {
    auto scores=qwen4_test_noise(rng,vocab,12.f);
    for(size_t id=1;id<scores.size();id+=17)scores[id]=-INFINITY;
    const uint32_t best=uint32_t(std::max_element(scores.begin(),scores.end())-scores.begin());
    auto logits=upload(scores);
    for(const double top_p:{1.0,0.9,0.05})
    for(const double temperature:{0.001,0.7,100.0})for(const double draw:{0.0,0.5,0x1.fffffffffffffp-1}) {
      const auto p=test_value(sample_params(temperature,top_p,draw));
      auto params=upload(std::vector<SampleParams>{p});
      auto partial=upload(std::vector<uint32_t>(size_t((vocab-1)/kSampleChunk+1)*kSampleBins,guard));
      auto fast_partial=upload(std::vector<uint32_t>(partial.size()/4,guard));
      std::vector<uint32_t> initial(12,guard);initial[0]=best;
      auto full_state=upload(initial),fast_state=upload(initial);
      auto full_token=upload(std::vector<uint32_t>(3,guard)),fast_token=upload(std::vector<uint32_t>(3,guard));
      auto full=test_value(ZeBatch::create(*context,16)),fast=test_value(ZeBatch::create(*context,16));
      test_ok(qwen4_record_sample(full,sample.kernel,{logits,full_state,partial,params,full_token},vocab,true));
      test_ok(qwen4_record_sample(fast,sample.kernel,{logits,fast_state,fast_partial,params,fast_token},vocab,
          p.top_p!=1.f,&mass.kernel,&pick.kernel));
      test_require(full.size()==16 && fast.size()==(p.top_p==1.f?4u:16u),"sampling records unnecessary radix rounds");
      test_ok(full.prepare());test_ok(fast.prepare());test_ok(full.run());test_ok(fast.run());
      const auto want=read(full_token),got=read(fast_token);
      test_require(want==got && got[0]<vocab && got[1]==guard && got[2]==guard,"sampled token or guard differs");
      const auto a=read(full_state),b=read(fast_state);
      for(const size_t i:{1u,6u,7u,8u})test_require(a[i]==b[i],"sample mass or draw differs");
      for(size_t i=9;i<12;++i)test_require(a[i]==guard && b[i]==guard,"sampling state guard overwritten");
    }
  }
  auto small=upload(std::vector<uint32_t>(16,guard));
  auto refused=test_value(ZeBatch::create(*context,16));
  test_require(!qwen4_record_sample(refused,sample.kernel,{small,small,small,small,small},0,false),"accepted empty vocab");
  test_require(!qwen4_record_sample(refused,sample.kernel,{small,small,small,small,small},128,false),"accepted short logits");
  test_require(!refused.size(),"invalid sampling buffers recorded commands");
}
