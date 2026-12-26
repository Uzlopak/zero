#include "runner/grammar.hpp"
#include "core/test_support.hpp"
#include "runner/model_sampler.hpp"
#include "serve/grammar.hpp"
#include <algorithm>
#include <cmath>
#include <numeric>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"kernel directory");
  auto context=test_value(ZeContext::create());
  constexpr uint32_t n=4353,rows=4;
  std::vector<GrammarToken> vocabulary(n,{"0"});
  vocabulary[0]={"1"};vocabulary.back()={"",1};
  auto grammar=test_value(Qwen4ZeGrammar::create(*context,argv[1],vocabulary));
  const auto program=test_value(serve::compile_grammar(R"({"enum":[0]})"));
  const auto buffer=[&](size_t bytes){return test_value(ZeBuffer::create(*context,bytes,ZeMemory::device));};
  auto logits=buffer(n*rows*4),partials=buffer(rows*5*8),picks=buffer(rows*64),masses=buffer(rows*2*kSampleBins*4);
  auto sampled=buffer(rows*16),ids=buffer(rows*4),params=buffer(rows*16);
  std::vector<SampleParams> draws(rows,test_value(sample_params(0.7,0.9,0.25)));
  test_ok(context->copy(params.mapped(),draws.data(),params.size()));
  test_ok(context->fill_zero(ids.mapped(),ids.size()));
  SamplingFilters filters;
  filters.bias[n]=1;
  test_require(!grammar->set_filters(filters),"reject invalid bias token");
  filters.bias.clear();filters.bias[0]=10;filters.bias[303]=5;filters.logprobs=true;filters.top_logprobs=4;
  for (const bool mask:{false,true}) for(const auto k:{0u,1u,17u,5000u}) for(const double p:{0.,0.1,1.}) {
    filters.top_k=k;filters.min_p=p;
    test_ok(grammar->configure(mask?&program:nullptr));
    test_ok(grammar->set_filters(filters));
    auto gate=test_value(ZeGate::create(*context));
    auto batch=test_value(ZeBatch::create(*context,32));
    test_ok(grammar->record(batch,{logits,partials,picks,masses,params,sampled,ids},rows,gate));
    test_ok(batch.prepare());
    for(const bool sample:{true,false}) {
      test_ok(grammar->configure(mask?&program:nullptr));
      if(sample)test_ok(gate.open());else test_ok(gate.close());
      std::vector<float> scores(n*rows);
      for(size_t i=0;i<scores.size();++i)scores[i]=float(int((i*37)%11)-7);
      test_ok(context->copy(logits.mapped(),scores.data(),logits.size()));
      test_ok(batch.run());
      std::vector<float> observed(scores.size());
      test_ok(context->copy(observed.data(),logits.mapped(),logits.size()));
      for(uint32_t r=0;r<(mask?1u:rows);++r) {
        auto* row=scores.data()+r*n;
        for(auto [id,b]:filters.bias)row[id]+=b;
        if(mask)row[0]=row[n-1]=-INFINITY;
        std::vector<uint32_t> order(n);std::iota(order.begin(),order.end(),0);
        std::stable_sort(order.begin(),order.end(),[&](auto a,auto b){return row[a]>row[b];});
        const float best=row[order[0]];
        double mass=0;
        uint32_t count=0;
        for(uint32_t id:order) {
          if((k && count>=k) || row[id]<best+std::log(p))row[id]=-INFINITY;
          test_require(row[id]==observed[r*n+id],"filtered score, tie order or grammar mismatch");
          mass+=std::exp(double(row[id]-best));
          count+=std::isfinite(row[id]);
        }
        const auto report=grammar->probabilities(r);
        test_require(report.size()==1+std::min(count,4u),"logprob count");
        for(size_t i=0;i<report.size();++i) {
          const auto [id,lp]=report[i];
          test_require(id<n && (!i||id==order[i-1]) && (sample||i||id==order[0]),"logprob ID");
          test_require(std::abs(lp-(row[id]-best-std::log(mass)))<0.0001,"normalized logprob");
        }
      }
    }
  }
  test_ok(grammar->set_filters({})); test_ok(grammar->configure(nullptr));
  test_require(!grammar->enabled(),"disabled filters restore default path");
}
