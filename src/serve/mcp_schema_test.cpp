#include "serve/request.hpp"
#include "serve/grammar.hpp"
#include "serve/json_schema.hpp"
#include "reference/base/grammar.hpp"
#include "core/test_support.hpp"

#include <fstream>
#include <iostream>

using namespace zero;
using namespace zero::serve;

namespace {
void dialect() {
  const auto draft7=test_value(JsonSchema::compile(R"({"$schema":"http://json-schema.org/draft-07/schema#",
    "type":"array","items":[{"type":"string"}],"additionalItems":false})"));
  test_ok(draft7.validate(R"(["ok"])"));
  test_require(!draft7.validate("[1]")&&!draft7.validate(R"(["ok",1])"),"Draft 7 tuple validation");
  const auto reference=R"({"$schema":"http://json-schema.org/draft-07/schema#",
    "definitions":{"word":{"type":"string"}},"$ref":"#/definitions/word","maxLength":1})";
  test_ok(test_value(JsonSchema::compile(reference)).validate(R"("hello")"));
  test_require(grammar_accepts(test_value(compile_grammar(reference)),R"("hello")"),"Draft 7 ignores ref siblings");
  test_require(!compile_grammar(R"({"$schema":"http://json-schema.org/draft-07/schema#",
    "type":"object","dependencies":{"x":["y"]}})"),"never ignore unsupported Draft 7 constraints");
}
void strings() {
  const auto grammar=test_value(compile_grammar(R"({"type":"string","minLength":31999,"maxLength":32000})"));
  test_require(grammar.words[0]<100,"long string must use a counter");
  const std::string start="\""+std::string(31998,'x');
  test_require(!grammar_accepts(grammar,start+"\""),"minimum length");
  for(const std::string tail:{"🍋","é","\\n","\\u0000","\\\"","\\\\"}) {
    test_require(grammar_accepts(grammar,start+tail+"\""),"Unicode scalar or JSON escape counts once");
    test_require(grammar_accepts(grammar,start+tail+"x\""),"inclusive maximum");
    test_require(!grammar_accepts(grammar,start+tail+"xx\""),"over limit");
  }
  test_require(!compile_grammar(R"({"type":"string","maxLength":65536})"),"bounded counter storage");
  test_require(!compile_grammar(R"({"type":"string","maxLength":32000,"pattern":"^a"})"),"no weakening patterns");
}
void split_tokens() {
  const auto grammar=test_value(compile_grammar(R"({"type":"array","items":{"type":"string","maxLength":512}})"));
  auto state=grammar_advance(grammar,grammar.words[1],"[\""+std::string(511,'a'));
  test_require(state>>16==1,"one scalar remains");
  state=grammar_advance(grammar,state,"\xf0\x9f");
  test_require(state && !(state>>16),"first UTF-8 byte charges the final scalar");
  state=grammar_advance(grammar,state,"\x8d\x8b");
  test_require(state && !grammar_advance(grammar,state,"x"),"continuations do not consume another scalar");
  state=grammar_advance(grammar,state,"\",\"");
  test_require(state>>16==512,"the next string resets its budget");
  state=grammar_advance(grammar,state,"\"]");
  test_require(state && !(state>>16) && grammar.words[4+state],"ending a string clears its counter");
}
void catalog(const std::string& dir) {
  std::string tools;
  for(const std::string name:{"web_fetch","web_search","web_search_advanced","crawling","get_code_context",
      "company_research","people_search","linkedin_search","agent_run","agent_run_status",
      "deep_search","deep_researcher_start","deep_researcher_check"}) {
    std::ifstream file(dir+"/"+name+".schema.json");
    test_require(bool(file),name);
    const std::string schema((std::istreambuf_iterator<char>(file)),{});
    if(!tools.empty())tools+=',';
    tools+=R"({"type":"function","function":{"name":")"+name+R"(","parameters":)"+schema+"}}";
  }
  RequestDefaults policy;policy.constrain_tools=true;policy.thinking=true;
  const auto request=test_value(parse_chat_request(R"({"messages":[{"role":"user","content":"research"}],"tools":[)"+tools+"]}",policy));
  test_require(request.grammar&&request.validators.size()==13,"all tools are constrained");
  const auto check=[&](std::string call,bool valid) {
    test_require(grammar_accepts(*request.grammar,"thinking</think>\n"+call)==valid,"catalog grammar: "+call.substr(0,120));
    test_require(bool(request.response_schema->validate(call))==valid,"catalog validation: "+call.substr(0,120));
  };
  check(R"({"name":"agent_run","parameters":{"input":{"data":[{"URL":"abc","score":0.5}],"exclusion":[{"id":42}]},"query":"example"}})",true);
  check(R"({"name":"agent_run","parameters":{"input":{"data":[true]},"query":"example"}})",false);
  check(R"({"name":"deep_researcher_start","parameters":{"instructions":"go","outputSchema":{"type":"object","properties":{"answer":{"type":"string"}},"required":["answer"]}}})",true);
  check(R"({"name":"deep_search","parameters":{"objective":"a","outputSchema":[]}})",false);
  check(R"({"name":"deep_search","parameters":{"objective":"a","wrong":1}})",false);
  for(unsigned n:{32000u,32001u})
    check(R"({"name":"deep_search","parameters":{"objective":"a","systemPrompt":")"+std::string(n,'x')+R"("}})",n==32000);
  check(R"({"name":"web_fetch","parameters":{"urls":["https://example.org"]}})",true);
  check(R"({"final_answer":"done"})",true);
  std::cout<<"13 tools, "<<request.grammar->words[0]<<" states\n";
}
}
int main(int argc,char** argv) {
  test_require(argc==2,"expected schema directory");
  dialect();strings();split_tokens();catalog(argv[1]);
}
