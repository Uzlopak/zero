#include "core/test_support.hpp"
#include "runner/advanced.hpp"

#include <bit>
#include <cmath>
#include <random>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"compact_test KERNEL_DIR");
  auto ctx=test_value(ZeContext::create());
  const auto dev=[&](size_t size){return test_value(ZeBuffer::create(*ctx,size,ZeMemory::device));};
  auto chain=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"sampler_chain"));
  auto shortlist=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"sampler_shortlist"));
  constexpr uint32_t n=12289,rows=8;
  auto meta=dev(n*12),bytes=dev(n),left=dev(n*rows*4),right=dev(n*rows*4);
  auto sampler=test_value(Qwen4Advanced::create(*ctx,argv[1],n,meta,bytes));
  SamplingFilters filters;
  filters.top_k=40;filters.min_p=.05;
  auto& v=filters.advanced;
  v.xtc_probability=.65;v.xtc_threshold=.002;v.dry_multiplier=.8;v.dry_sequence_breakers.clear();
  v.typical_p=.9;
  // Record the general graph before configuration so both lists consume
  // exactly the same settings, history and scores on each replay.
  const auto compare=[&](bool compact) {
    auto batch=test_value(ZeBatch::create(*ctx,18));
    test_ok(sampler->configure({}));
    test_ok(sampler->record(batch,chain.kernel,shortlist.kernel,left,rows));
    test_ok(sampler->configure(filters));
    test_require(compact?sampler->compact():sampler->dense_typical(),"wrong sampler graph");
    test_ok(sampler->record(batch,chain.kernel,shortlist.kernel,right,rows));
    test_ok(batch.prepare());
    return batch;
  };
  auto batch=compare(true);
  std::mt19937 rng(25065);
  std::vector<uint32_t> history(512);
  for(unsigned i=0;i<history.size();i++) history[i]=i%13;
  std::vector<float> logits(n*rows),a(n*rows),b(n*rows);
  const auto check=[&](uint32_t count) {
    std::fill(logits.begin(),logits.end(),-INFINITY);
    for (uint32_t i=0;i<count;++i) {
      // The first row overflows independently, forcing a whole-batch fallback.
      logits[i]=1.f;
      if (i>=256 && filters.top_k) continue;
      logits[n+i]=float(rng()%10000)/4000.f;
      logits[2*n+(i*47)%n]=float(i%3);
      if (i<48) logits[3*n+256*i]=float(i%7)*.25f;
      logits[4*n+i]=i==0?0.f:-12.f;
      logits[5*n+i]=i%2?.125f:-.125f;
      logits[6*n+(i*317)%n]=float(rng()%1000)/1000.f;
    }
    test_ok(sampler->configure(filters));test_ok(sampler->update(history,rows));
    test_ok(ctx->copy(left.mapped(),logits.data(),left.size()));
    test_ok(ctx->copy(right.mapped(),logits.data(),right.size()));
    test_ok(batch.run());
    test_ok(ctx->copy(a.data(),left.mapped(),left.size()));
    test_ok(ctx->copy(b.data(),right.mapped(),right.size()));
    for(size_t i=0;i<a.size();++i)
      if(std::bit_cast<uint32_t>(a[i])!=std::bit_cast<uint32_t>(b[i]))
        test_require(false,"compact mismatch count="+std::to_string(count)+" row="+std::to_string(i/n)+
            " token="+std::to_string(i%n)+" p="+std::to_string(v.typical_p));
  };
  for (double p:{0.,.5,.9,.99999994,1.}) {
    v.typical_p=p;v.seed=rng();
    for(uint32_t count:{0u,1u,40u,256u,257u,93u}) check(count);
  }
  v.dry_multiplier=0;v.typical_p=.75;v.xtc_probability=1;v.xtc_threshold=0;
  filters.top_k=256;check(256);
  std::swap(v.samplers[1],v.samplers[3]);
  test_ok(sampler->configure(filters));
  test_require(!sampler->compact(),"reordered chain needs the general graph");
  filters={};v.typical_p=.9;
  batch=compare(false);
  for(double p:{0.,.001,.5,.9,.99999994}) {
    v.typical_p=p;
    check(0);check(47);check(n);
  }

  // Eight SIMD8 reads advance each lane by 8 * 256 IDs. Check the first
  // complete subgroup, uneven final lanes and a full model vocabulary. From
  // 2056 to 2063 and at 2303 and 4104 only one thread of a fused pair still
  // has a whole round of eight reads. Eight large logits behind the row, inside
  // the buffer, show a read past its end.
  constexpr uint32_t behind=8;
  for (uint32_t width:{2055u,2056u,2057u,2063u,2064u,2303u,2312u,4104u,248320u}) {
    auto metadata=dev(width*12),text=dev(width),original=dev(width*4),probe=dev((width+behind)*4);
    auto dense=test_value(Qwen4Advanced::create(*ctx,argv[1],width,metadata,text));
    auto pair=test_value(ZeBatch::create(*ctx,18));
    test_ok(dense->configure({}));
    test_ok(dense->record(pair,chain.kernel,shortlist.kernel,original,1));
    v.typical_p=.9;
    test_ok(dense->configure(filters));
    test_ok(dense->record(pair,chain.kernel,shortlist.kernel,probe,1));
    test_ok(pair.prepare());
    std::vector<float> input(width+behind,20.f),expected(width),actual(width+behind);
    for (uint32_t i=0;i<width;++i)
      input[i]=i+1==width?15.f:i%13==0?-INFINITY:float(int(rng()%30000)-15000)/1000.f;
    test_ok(dense->update(history,1));
    test_ok(ctx->copy(original.mapped(),input.data(),original.size()));
    test_ok(ctx->copy(probe.mapped(),input.data(),probe.size()));
    test_ok(pair.run());
    test_ok(ctx->copy(expected.data(),original.mapped(),original.size()));
    test_ok(ctx->copy(actual.data(),probe.mapped(),probe.size()));
    for (uint32_t i=width;i<width+behind;++i)
      test_require(actual[i]==20.f,"typical wrote past width "+std::to_string(width));
    for (uint32_t i=0;i<width;++i)
      if (std::bit_cast<uint32_t>(actual[i])!=std::bit_cast<uint32_t>(expected[i]))
        test_require(false,"typical block read mismatch at width "+std::to_string(width)+" ID "+std::to_string(i));
  }
}
