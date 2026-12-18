#include "core/test_support.hpp"
#include "serve/fake.hpp"
#include "serve/logprobs.hpp"

#include <limits>
#include <simdjson.h>

using namespace zero;
using namespace zero::serve;
namespace {
std::string value(const std::string& fragment,std::string_view pointer) {
  simdjson::dom::parser parser;
  simdjson::dom::element part;
  const std::string choice="{\"index\":0"+fragment+"}";
  test_require(!parser.parse(choice).at_pointer(pointer).get(part),"logprobs output "+choice);
  return simdjson::minify(part);
}
void chat(const ServeEngine& engine) {
  Logprobs report(engine,true);
  TokenProbability first[]={{195,-1.25f},{'a',-0.8f},{195,-1.25f}},second[]={{169,-0.5f}};
  test_require(report.push(195,"\xc3",first).has_value() && report.take("").empty(),"hold incomplete bytes");
  first[0].logprob=0;
  test_require(report.push(169,"\xa9",second).has_value(),"complete UTF-8");
  const auto json=report.take("é");
  test_require(value(json,"/logprobs/content/0/token")=="\"�\"" &&
    value(json,"/logprobs/content/0/bytes")=="[195]" && value(json,"/logprobs/content/1/bytes")=="[169]" &&
    value(json,"/logprobs/content/0/logprob")=="-1.25" &&
    value(json,"/logprobs/content/0/top_logprobs/0/token")=="\"a\"" &&
    value(json,"/logprobs/content/0/top_logprobs/1/bytes")=="[195]" &&
    value(json,"/logprobs/content/1/top_logprobs")=="[]" && report.take("é").empty(),
    "chat reports own their raw UTF-8 bytes and do not repeat across chunks");
}
void legacy(const ServeEngine& engine) {
  Logprobs report(engine,false);
  const TokenProbability a[]={{8,-1.5f},{'x',-0.5f},{'y',-0.9f}},b[]={{9,-2.f}};
  test_require(report.push(8,"café",a).has_value() && report.push(9,"!",b).has_value(),"legacy output");
  auto json=report.take("café!");
  test_require(value(json,"/logprobs/tokens")==R"(["café","!"])" &&
    value(json,"/logprobs/token_logprobs")=="[-1.5,-2]" && value(json,"/logprobs/text_offset")=="[0,4]" &&
    value(json,"/logprobs/top_logprobs/0/x")=="-0.5" && value(json,"/logprobs/top_logprobs/1")=="{}",
    "legacy arrays agree on each token");
  test_require(report.push(9,"?",b).has_value() && value(report.take("?"),"/logprobs/text_offset")=="[5]",
    "text offsets continue across chunks");
}
void hidden(const ServeEngine& engine) {
  Logprobs report(engine,true);
  const TokenProbability a[]={{'a',-0.25f},{'a',-0.25f}},t[]={{1,-0.5f}};
  test_require(report.push(1,"<tool_call>secret</tool_call>",t).has_value() &&
      report.push('a'," aSTOP",a).has_value(),"hidden prefixes");
  const auto json=report.take("a");
  test_require(!json.contains("secret") && !json.contains("STOP") &&
    value(json,"/logprobs/content/0/bytes")=="[97]" && value(json,"/logprobs/content/0/logprob")=="-0.25",
    "hidden tool arguments and stop suffix stay hidden");
  Logprobs split(engine,true);
  test_require(split.push(1,"a ",t).has_value(),"trailing space");
  const auto head=split.take("a");
  test_require(split.push('a',"a",a).has_value(),"delayed tail");
  const auto tail=split.take(" a");
  test_require(value(head,"/logprobs/content/0/token")=="\"a\"" &&
    value(tail,"/logprobs/content/0/token")=="\" \"" && value(tail,"/logprobs/content/1/token")=="\"a\"",
    "a token can cross two visible deltas");
}
void invalid(const ServeEngine& engine) {
  Logprobs report(engine,true);
  const TokenProbability selected[]={{1,0.f}},bad[]={{1,0.f},{2,std::numeric_limits<float>::quiet_NaN()}},
    unknown[]={{1,0.f},{500,0.f}};
  test_require(!report.push(-1,"x",selected) && !report.push(1,"x",{}) && !report.push(2,"x",selected) &&
    !report.push(1,"x",bad) && !report.push(1,"x",unknown) && report.take("x").empty(),
    "invalid selection, missing or malformed GPU report");
}
}
int main() {
  auto engine=fake_engine();
  engine.vocabulary=256;
  chat(engine);legacy(engine);hidden(engine);invalid(engine);
}
