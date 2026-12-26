#include "runner/grammar.hpp"
#include "runner/model_sampler.hpp"
#include "serve/grammar.hpp"
#include "core/test_support.hpp"
#include <bit>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: qwen4_grammar_counted_test KERNEL_DIR");
  const auto program=test_value(serve::compile_grammar(R"({"type":"string","minLength":31999,"maxLength":32000})"));
  const std::string prefix="\""+std::string(31998,'x');
  const std::vector<GrammarToken> vocabulary{{prefix},{"\xf0\x9f"},{"\x8d\x8b"},{"\\n"},{"x"},{"\""},{"EOS",1},{"bad",2},{"x\""},{"xx\""}};
  auto context=test_value(ZeContext::create());
  auto grammar=test_value(Qwen4ZeGrammar::create(*context,argv[1],vocabulary));
  auto allocate=[&](size_t bytes){return test_value(ZeBuffer::create(*context,bytes,ZeMemory::device));};
  constexpr uint32_t rows=4,vocab=10;
  auto logits=allocate(rows*vocab*4),partials=allocate(rows*8),picks=allocate(rows*64),
       masses=allocate(rows*kSampleBins*4),params=allocate(rows*16),sampled=allocate(rows*16),ids=allocate(rows*4);
  auto gate=test_value(ZeGate::create(*context));
  auto batch=test_value(ZeBatch::create(*context,24));
  const auto shared=std::make_shared<const ByteGrammar>(program);
  test_ok(grammar->configure(shared.get()));
  test_ok(grammar->record(batch,{logits,partials,picks,masses,params,sampled,ids},rows,gate));
  test_ok(batch.prepare());
  test_ok(gate.close());
  const uint32_t proposals[]{0,0,1,2};
  test_ok(context->copy(ids.mapped(),proposals,sizeof(proposals)));
  std::vector<float> scores(rows*vocab,-10.f);
  for(unsigned i=0;i<rows;++i)scores[i*vocab+i]=100.f;
  test_ok(context->copy(logits.mapped(),scores.data(),logits.size()));
  test_ok(batch.run());
  test_ok(context->copy(scores.data(),logits.mapped(),logits.size()));
  const auto blocked=[&](size_t row,size_t token){return std::bit_cast<uint32_t>(scores[row*vocab+token])==0xff800000;};
  test_require(blocked(1,5)&&blocked(2,5)&&!blocked(3,5)&&!blocked(3,8)&&blocked(3,9),"UTF-8 split and length masks");
  uint32_t accepted=0;
  test_ok(context->copy(&accepted,static_cast<const char*>(picks.mapped())+9*4,4));
  test_require(accepted==3,"all proposed pieces accepted");
  std::fill(scores.begin(),scores.end(),0.f);
  test_ok(context->copy(logits.mapped(),scores.data(),logits.size()));
  test_ok(batch.run());
  test_ok(context->copy(scores.data(),logits.mapped(),logits.size()));
  for(size_t token=0;token<vocab;++token)test_require(blocked(0,token)==(token!=5),"only closing quote valid at limit");
  test_ok(grammar->configure(nullptr));
  test_ok(grammar->configure(shared.get()));
  uint32_t state=0;
  test_ok(context->copy(&state,grammar->state_buffer().mapped(),sizeof(state)));
  test_require(state==program.words[1],"reusing a program resets its per-request length and DFA state");
}
