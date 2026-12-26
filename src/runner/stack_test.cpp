#include "cli/gbnf.hpp"
#include "runner/model_sampler.hpp"
#include "core/test_support.hpp"
#include "runner/grammar.hpp"

#include <algorithm>
#include <cmath>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"pass kernel directory");
  auto context=test_value(ZeContext::create());
  const std::vector<GrammarToken> vocabulary{{"("},{")"},{"["},{"]"},{"x"},{"[(x)]"},{"x]"},{"!",2},{"",1},{"("},{"ab"},{"a"},{"b"}};
  const auto vocab=uint32_t(vocabulary.size());
  auto grammar=test_value(Qwen4ZeGrammar::create(*context,argv[1],vocabulary));
  auto nested=std::make_shared<ByteGrammar>(test_value(compile_gbnf(R"g(root ::= "x" | "(" root ")" | "[" root "]")g")));
  test_ok(grammar->configure(nested.get()));
  const auto buffer=[&](size_t words){return test_value(ZeBuffer::create(*context,words*4));};
  auto scores=buffer(4*vocab),partials=buffer(8),picks=buffer(64),masses=buffer(4*kSampleBins),
       params=buffer(16),sampled=buffer(16),ids=buffer(4);
  auto gate=test_value(ZeGate::create(*context,false,48));
  const auto record=[&](uint32_t rows) {
    auto batch=test_value(ZeBatch::create(*context,32));
    test_ok(grammar->record(batch,{scores,partials,picks,masses,params,sampled,ids},rows,gate));
    test_ok(batch.prepare());
    return batch;
  };
  auto single=record(1),verify=record(4);
  test_ok(gate.close());
  const auto step=[&](uint32_t id,std::initializer_list<uint32_t> allowed) {
    auto* logits=scores.data<float>();
    std::fill_n(logits,vocab,0.f);
    logits[id]=100.f;
    test_ok(single.run());
    for (uint32_t k=0;k<vocab;++k) {
      if (std::isfinite(logits[k])!=std::ranges::contains(allowed,k))
        std::cerr<<"pick "<<id<<" mask mismatch for "<<k<<" score="<<logits[k]<<'\n';
      test_require(std::isfinite(logits[k])==std::ranges::contains(allowed,k),"exact stack grammar mask");
    }
    test_require(picks.data<uint32_t>()[0]==id,"selected requested token");
  };
  for (int i=0;i<80;++i) step(0,{0,2,4,5,9});
  step(4,{0,2,4,5,9});
  for (int i=0;i<80;++i) step(1,{1});
  step(8,{8});
  step(8,{8});
  test_ok(grammar->configure(nested.get()));
  step(5,{0,2,4,5,9});
  step(8,{8});
  test_ok(grammar->configure(nested.get()));
  std::fill_n(scores.data<float>(),4*vocab,0.f);
  ids.data<uint32_t>()[1]=2;
  ids.data<uint32_t>()[2]=0;
  ids.data<uint32_t>()[3]=3;
  scores.data<float>()[2]=100;
  scores.data<float>()[vocab+4]=100;
  test_ok(verify.run());
  test_require(picks.data<uint32_t>()[9]==1,"commit the matching prefix and the correction only");
  step(3,{3});
  step(8,{8});
  auto tokens=test_value(compile_gbnf(R"g(root ::= <[7]> <[0,2-3]> !<[1-3,7]> "(")g"));
  test_ok(grammar->configure(&tokens));
  step(7,{7});
  step(3,{0,2,3});
  step(4,{0,4,5,6,9,10,11,12});
  step(9,{9});
  step(8,{8});
  auto mixed=test_value(compile_gbnf(R"g(root ::= "a" <[12]>)g"));
  test_ok(grammar->configure(&mixed));
  step(11,{11});
  step(12,{12});
  step(8,{8});
  auto ambiguous=test_value(compile_gbnf(R"g(root ::= ("x" | "x" root) ("a" | "b"))g"));
  test_ok(grammar->configure(&ambiguous));
  step(4,{4});
  step(4,{4,11,12});
  step(10,{4,10,11,12});
  step(8,{8});
  auto bad_id=test_value(compile_gbnf("root ::= <[13]>"));
  test_require(!grammar->configure(&bad_id),"reject ID outside the bound vocabulary");
  test_ok(grammar->configure(nested.get()));
  test_ok(gate.open());
  std::fill_n(params.data<SampleParams>(),4,test_value(sample_params(.7,.9,.5)));
  std::fill_n(scores.data<float>(),4*vocab,0.f);
  ids.data<uint32_t>()[1]=2;
  ids.data<uint32_t>()[2]=4;
  ids.data<uint32_t>()[3]=3;
  for (uint32_t i=0;i<3;++i) scores.data<float>()[i*vocab+ids.data<uint32_t>()[i+1]]=100;
  test_ok(verify.run());
  test_require(picks.data<uint32_t>()[9]==3 && sampled.data<uint32_t>()[12]==8,"sampled verification through EOS");
  test_ok(gate.close());
  // Inject an epsilon cycle with valid instruction offsets to exercise the device guard.
  auto expensive=test_value(compile_gbnf(R"g(root ::= <[7]> | "a" root)g"));
  auto& w=expensive.words;
  w[w[1]+1]=w[1];
  test_ok(grammar->configure(&expensive));
  std::fill_n(scores.data<float>(),vocab,0.f);
  test_ok(single.run());
  test_require(picks.data<int32_t>()[0]<0,"a cyclic program fails closed at the device work limit");
}
