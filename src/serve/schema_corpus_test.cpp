#include "serve/schema_test_fixture.hpp"
#include "serve/grammar.hpp"
#include "serve/json_schema.hpp"
#include "reference/base/grammar.hpp"
#include "core/test_support.hpp"
#include <iostream>

using namespace zero;
using namespace zero::serve;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: serve_schema_corpus_test FIXTURES");
  const auto cases=test_value(load_schema_cases(argv[1]));
  size_t failures=0,examples=0;
  for(const auto& item:cases) {
    const auto oracle=JsonSchema::compile(item.schema);
    const auto grammar=compile_grammar(item.schema);
    const auto check=[&](bool ok,const std::string& message){
      if(!ok){++failures;std::cerr<<item.name<<": "<<message<<'\n';}
    };
    if(item.compilation=="invalid") {check(!oracle,"invalid schema passed validation");check(!grammar,"invalid schema compiled");continue;}
    if(item.compilation=="unsupported") {check(!grammar,"unsupported profile compiled");continue;}
    check(bool(oracle),oracle?"":"validator: "+oracle.error().message);
    check(bool(grammar),grammar?"":"compiler: "+grammar.error().message);
    if(!oracle||!grammar)continue;
    bool accepted=false;
    for(const auto& example:item.examples) {
      ++examples;
      check(bool(oracle->validate(example.json))==example.valid,"reference validity differs: "+example.json);
      check(grammar_accepts(*grammar,example.json)==example.generated,"DFA acceptance differs: "+example.json);
      accepted|=example.generated;
    }
    check(accepted,"supported schema has no positive example");
  }
  std::cout<<cases.size()<<" schema fixtures, "<<examples<<" examples, "<<failures<<" failures\n";
  return failures?1:0;
}
