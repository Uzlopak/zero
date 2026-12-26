// The imported corpus exercises native masks with bytes, composite tokens and UTF-8 tails.
#include "runner/grammar.hpp"
#include "serve/schema_test_fixture.hpp"
#include "serve/grammar.hpp"
#include "reference/base/grammar.hpp"
#include "runner/model_sampler.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <bit>
#include <iostream>
#include <map>

using namespace zero;
namespace {
uint32_t advance(const ByteGrammar& p,uint32_t state,const GrammarToken& token) {
  if(!state||token.kind==2||(token.kind==0&&token.bytes.empty()))return 0;
  if(state==UINT32_MAX)return token.kind==1?state:0;
  if(token.kind==1)return p.words[4+(state&0x3fff)]?UINT32_MAX:0;
  return grammar_advance(p,state,token.bytes);
}
}
int main(int argc,char** argv) {
  test_require(argc==3,"usage: qwen4_grammar_corpus_test KERNEL_DIR FIXTURES");
  const auto cases=test_value(serve::load_schema_cases(argv[2]));
  std::vector<GrammarToken> vocabulary;
  for(unsigned byte=0;byte<256;++byte)vocabulary.push_back({std::string(1,char(byte))});
  vocabulary.push_back({"EOS",1});vocabulary.push_back({"<blocked>",2});vocabulary.push_back({"",0});
  std::map<std::string,uint32_t,std::less<>> composites;
  for(const auto& item:cases)for(const auto& sample:item.examples)
    if(!sample.json.empty()&&!composites.contains(sample.json)) {
      composites.emplace(sample.json,uint32_t(vocabulary.size()));vocabulary.push_back({sample.json});
    }
  auto context=test_value(ZeContext::create());
  auto grammar=test_value(Qwen4ZeGrammar::create(*context,argv[1],vocabulary));
  const uint32_t vocab=uint32_t(vocabulary.size()),tiles=(vocab+1023)/1024,chunks=(vocab+kSampleChunk-1)/kSampleChunk;
  const auto allocate=[&](size_t bytes){auto b=test_value(ZeBuffer::create(*context,bytes,ZeMemory::device));test_ok(context->fill_zero(b.mapped(),bytes));return b;};
  size_t masks=0;
  for(uint32_t rows:{1u,4u,8u}) {
    auto logits=allocate(size_t(rows)*vocab*4),partials=allocate(size_t(rows)*tiles*8),picks=allocate(size_t(rows)*64),
        masses=allocate(size_t(rows)*chunks*kSampleBins*4),params=allocate(size_t(rows)*16),sampled=allocate(size_t(rows)*16),ids=allocate(size_t(rows)*4);
    auto gate=test_value(ZeGate::create(*context));
    // A recorded batch holds its program's kind of kernels, plain or counted.
    const auto record=[&](std::string_view schema) {
      auto batch=test_value(ZeBatch::create(*context,24));
      const auto initial=test_value(serve::compile_grammar(schema));
      test_ok(grammar->configure(&initial));
      test_ok(grammar->record(batch,{logits,partials,picks,masses,params,sampled,ids},rows,gate));test_ok(batch.prepare());
      return batch;
    };
    auto plain=record(R"({"type":"boolean"})"),counted=record(R"({"type":"string","maxLength":512})");
    std::vector<SampleParams> draws(rows,test_value(sample_params(0.7,0.9,0.25)));
    test_ok(context->copy(params.mapped(),draws.data(),params.size()));
    for(const auto& item:cases) {
      if(item.compilation!="supported")continue;
      const auto program=test_value(serve::compile_grammar(item.schema));
      auto& batch=program.words[2]?counted:plain;
      const auto good=std::ranges::find_if(item.examples,[](const auto& x){return x.generated;});
      test_require(good!=item.examples.end(),"schema has no positive instance: "+item.name);
      const auto composite=composites.find(good->json);test_require(composite!=composites.end(),"missing composite token");
      std::vector<uint32_t> proposals{UINT32_MAX};proposals.resize(rows,256);
      for(uint32_t row=1;row<rows&&row<=good->json.size();++row)proposals[row]=uint8_t(good->json[row-1]);
      test_ok(context->copy(ids.mapped(),proposals.data(),ids.size()));
      std::vector<float> scores(size_t(rows)*vocab,-100.f);
      for(bool sampling:{false,true}) {
        std::ranges::fill(scores,-100.f);
        for(uint32_t row=0;row<rows;++row) {
          const uint32_t preferred=sampling?(row<good->json.size()?uint8_t(good->json[row]):256u):composite->second;
          scores[size_t(row)*vocab+preferred]=100.f;
        }
        test_ok(grammar->configure(&program));test_ok(context->copy(logits.mapped(),scores.data(),logits.size()));
        if(sampling)test_ok(gate.open());else test_ok(gate.close());test_ok(batch.run());
        std::vector<uint32_t> actual(scores.size());test_ok(context->copy(actual.data(),logits.mapped(),logits.size()));
        uint32_t prefix=program.words[1];
        for(uint32_t row=0;row<rows;++row) {
          if(row)prefix=advance(program,prefix,vocabulary[proposals[row]]);
          for(uint32_t token=0;token<vocab;++token) {
            const uint32_t expected=advance(program,prefix,vocabulary[token])?std::bit_cast<uint32_t>(scores[size_t(row)*vocab+token]):0xff800000u;
            test_require(actual[size_t(row)*vocab+token]==expected,item.name+": native mask mismatch at row "+std::to_string(row)+" token "+std::to_string(token));++masks;
          }
        }
        uint32_t state=0;test_ok(context->copy(&state,grammar->state_buffer().mapped(),4));
        uint32_t expected=program.words[1];
        if(sampling)for(uint32_t row=0;row<rows;++row)
          expected=advance(program,expected,vocabulary[row<good->json.size()?uint8_t(good->json[row]):256u]);
        else expected=advance(program,expected,vocabulary[composite->second]);
        uint32_t accepted=0;test_ok(context->copy(&accepted,static_cast<const char*>(picks.mapped())+9*4,4));
        test_require(accepted==(sampling?rows-1:0),item.name+": accepted-row count differs");
        test_require(state==expected,item.name+": wrong accepted/rejected prefix committed");
      }
    }
  }
  std::cout<<masks<<" vocabulary masks matched the independent byte oracle\n";
}
