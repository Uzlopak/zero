// Native grammar-selection comparison; timings are deliberately outside ctest.
#include "runner/grammar.hpp"
#include "serve/grammar.hpp"
#include "reference/base/grammar.hpp"
#include "text/tokenizer.hpp"
#include "format/gguf.hpp"
#include "runner/model_sampler.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <bit>
#include <chrono>
#include <iostream>

using namespace zero;
namespace {
struct Arm {
  Arm(ZeBatch b,ZeGate g):gate(std::move(g)),batch(std::move(b)){}
  std::unique_ptr<Qwen4ZeGrammar> grammar;
  ZeBuffer logits, partials, picks, masses, params, sampled, ids;
  ZeGate gate;
  ZeBatch batch;
};
}
int main(int argc,char** argv) {
  const bool counted=argc==5 && std::string_view(argv[4])=="--counted";
  if(argc!=4 && !counted) {std::cerr<<"usage: ze_grammar_bench MODEL BASE_DIR CANDIDATE_DIR [--counted]\n";return 2;}
  const auto file=test_value(GgufFile::open(argv[1]));
  const auto tokenizer=test_value(Tokenizer::create(file));
  test_require(tokenizer.byte_bpe(),"grammar runtime requires a byte-BPE vocabulary");
  std::vector<GrammarToken> vocabulary;
  for(size_t token=0;token<tokenizer.size();++token) {
    const int32_t id=int32_t(token);
    const bool eos=tokenizer.eos_id()==id || tokenizer.special_id("<|im_end|>")==id;
    const bool blocked=tokenizer.is_special(id) && tokenizer.special_id("</think>")!=id;
    vocabulary.push_back({test_value(tokenizer.decode(std::span(&id,1))),eos?1u:blocked?2u:0u});
  }
  const uint32_t vocab=uint32_t(vocabulary.size()), proposal=uint32_t(test_value(tokenizer.encode("a"))[0]);
  auto context=test_value(ZeContext::create());
  const auto program=test_value(serve::compile_grammar(R"({"type":"object","properties":{"answer":{"type":"string","maxLength":)"+std::string(counted?"32000":"256")+R"(},"ok":{"type":"boolean"}},"required":["answer","ok"],"additionalProperties":false})",true));
  const auto allocate=[&](size_t bytes){return test_value(ZeBuffer::create(*context,bytes,ZeMemory::device));};
  const auto read=[&](const ZeBuffer& buffer){
    std::vector<uint32_t> out(buffer.size()/4);test_ok(context->copy(out.data(),buffer.mapped(),buffer.size()));return out;
  };
  std::cout<<"case,rows,round,order,arm,batch_us,mask_us\n";
  for(const uint32_t rows:{1u,4u,8u}) {
    std::array<Arm,2> arms{
      Arm(test_value(ZeBatch::create(*context,24)),test_value(ZeGate::create(*context))),
      Arm(test_value(ZeBatch::create(*context,24)),test_value(ZeGate::create(*context)))};
    const std::vector<float> logits(size_t(rows)*vocab,1.f);
    for(size_t i=0;i<arms.size();++i) {
      auto& a=arms[i];
      a.grammar=test_value(Qwen4ZeGrammar::create(*context,argv[i+2],vocabulary));
      a.logits=allocate(logits.size()*4);a.partials=allocate(size_t(rows)*((vocab+1023)/1024)*8);
      a.picks=allocate(size_t(rows)*64);a.masses=allocate(size_t(rows)*((vocab+kSampleChunk-1)/kSampleChunk)*kSampleBins*4);
      a.params=allocate(size_t(rows)*16);a.sampled=allocate(size_t(rows)*16);a.ids=allocate(size_t(rows)*4);
      test_ok(context->fill_zero(a.picks.mapped(),a.picks.size()));
      const std::vector<uint32_t> ids(rows,proposal);
      test_ok(context->copy(a.ids.mapped(),ids.data(),a.ids.size()));
      test_ok(a.gate.close());
      test_ok(a.grammar->configure(&program));
      test_ok(a.grammar->record(a.batch,{a.logits,a.partials,a.picks,a.masses,a.params,a.sampled,a.ids},rows,a.gate));
      test_ok(a.batch.prepare());
    }
    const std::array<std::string_view,3> prefixes{"","</think>\n","</think>\n{\"answer\":\""};
    for(size_t scenario=0;scenario<prefixes.size();++scenario) {
      const uint32_t start=grammar_advance(program,program.words[1],prefixes[scenario]);
      test_require(start!=0,"benchmark prefix must be reachable");
      const auto reset=[&](Arm& a){
        test_ok(context->copy(a.grammar->state_buffer().mapped(),&start,4));
        test_ok(context->copy(a.logits.mapped(),logits.data(),a.logits.size()));
      };
      uint32_t row_state=start;
      std::vector<uint32_t> expected(logits.size());
      for(uint32_t row=0;row<rows;++row) {
        if(row)row_state=grammar_advance(program,row_state,vocabulary[proposal].bytes);
        for(uint32_t id=0;id<vocab;++id) {
          const auto& token=vocabulary[id];
          const bool valid=token.kind==1?program.words[4+(row_state&0x3fff)]!=0:
              token.kind==0 && !token.bytes.empty() && grammar_advance(program,row_state,token.bytes)!=0;
          expected[size_t(row)*vocab+id]=valid?std::bit_cast<uint32_t>(1.f):0xff800000u;
        }
      }
      for(auto& a:arms) {
        reset(a);test_ok(a.batch.run());
        test_require(read(a.logits)==expected,"mask differs from independent byte oracle");
      }
      test_require(read(arms[0].picks)==read(arms[1].picks),"baseline and candidate selections differ");
      test_require(read(arms[0].grammar->state_buffer())==read(arms[1].grammar->state_buffer()),"committed states differ");
      for(uint32_t round=0;round<12;++round)for(uint32_t order=0;order<2;++order) {
        const uint32_t arm=(round+order)%2;
        auto& a=arms[arm];
        reset(a);
        const auto begin=std::chrono::steady_clock::now();
        test_ok(a.batch.run());
        const double us=std::chrono::duration<double,std::micro>(std::chrono::steady_clock::now()-begin).count();
        if(round>=2)std::cout<<scenario<<','<<rows<<','<<round<<','<<order<<','<<arm<<','<<us<<",\n";
      }
      // A separate profiling pass locates costs; it does not rank model throughput.
      for(uint32_t arm=0;arm<2;++arm) {
        auto& a=arms[arm];reset(a);test_ok(a.batch.run(true));
        const auto times=test_value(a.batch.timings());
        std::cout<<scenario<<','<<rows<<",profile,0,"<<arm<<",,"<<times.dispatch_ms[1]*1000<<'\n';
      }
    }
  }
}
