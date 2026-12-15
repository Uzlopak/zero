// Completed-response checks for the opt-in live-model suite; no per-token model work.
#include "serve/response_test_fixture.hpp"
#include "serve/json_document.hpp"
#include "serve/tool_schema.hpp"
#include "serve/json.hpp"
#include "core/file_read.hpp"
#include <fstream>
#include <iostream>
#include <simdjson.h>

namespace {
using namespace zero;
using namespace zero::serve;
[[nodiscard]] Result<std::string> file(const std::string& path){std::ifstream input(path);if(!input)return failure("cannot open "+path);return read_text(input,path);}
[[nodiscard]] Status fold(const std::string& path) {
  ZERO_ASSIGN(text,file(path));ApiTestResponse response;
  if(text.starts_with("{"))response.body=text;
  else {
    size_t start=0;
    while(start<text.size()){
      const size_t end=text.find('\n',start);auto line=std::string_view(text).substr(start,end==std::string::npos?text.size()-start:end-start);
      if(line.ends_with('\r'))line.remove_suffix(1);
      if(line.starts_with("data: "))response.events.emplace_back(line.substr(6));
      start=end==std::string::npos?text.size():end+1;
    }
  }
  ZERO_ASSIGN(result,response.reply());
  if(result.error||result.finish.empty()||(!response.events.empty()&&!result.done))return failure("incomplete or failed response stream");
  if(result.finish!="stop"&&result.finish!="tool_calls")return failure("response did not complete: "+result.finish);
  std::cout<<"{\"content\":"<<json_quote(result.content)<<",\"reasoning\":"<<json_quote(result.reasoning)
      <<",\"finish\":"<<json_quote(result.finish)<<",\"calls\":[";
  for(size_t i=0;i<result.calls.size();++i){const auto& c=result.calls[i];if(i)std::cout<<',';
    std::cout<<"{\"id\":"<<json_quote(c.id)<<",\"name\":"<<json_quote(c.name)<<",\"arguments\":"<<json_quote(c.arguments)<<'}';}
  std::cout<<"]}\n";return {};
}
[[nodiscard]] Status check(std::string_view mode,const std::string& path,size_t index,const std::string& output) {
  ZERO_ASSIGN(source,file(path));ZERO_ASSIGN(document,JsonDocument::parse(source));
  const std::string pointer="/cases/"+std::to_string(index);
  ZERO_ASSIGN(selected,document.member(pointer));if(!selected)return failure("scenario index out of range");
  ZERO_ASSIGN(reply,file(output));
  simdjson::dom::parser config_parser,reply_parser;
  simdjson::dom::element config,result;
  if(config_parser.parse(*selected).get(config)||reply_parser.parse(reply).get(result))return failure("invalid scenario or reply JSON");
  simdjson::dom::array calls;if(result["calls"].get(calls))return failure("missing call array");
  if(mode=="call") {
    ZERO_ASSIGN(tools,document.member(pointer+"/tools"));if(!tools)return failure("no tools offered");
    ToolSchemas hints;ToolValidators validators;ZERO_CHECK(collect_tool_schemas(*tools,hints,validators));
    if(!calls.size())return failure("expected an executable call");
    for(const auto call:calls){std::string_view name,arguments,id;
      if(call["name"].get(name)||call["arguments"].get(arguments)||call["id"].get(id)||id.empty())return failure("malformed executable call");
      const auto found=validators.find(name);if(found==validators.end())return failure("unoffered tool");ZERO_CHECK(found->second.validator.validate(arguments));}
    return {};
  }
  std::string_view expected_call,content;
  if(result["content"].get(content))return failure("missing answer content");
  if(!config["expect_call"].get(expected_call)) {
    if(calls.size()!=1)return failure("expected exactly one call");
    const auto call=*calls.begin();std::string_view name,arguments;
    if(call["name"].get(name)||name!=expected_call||call["arguments"].get(arguments))return failure("wrong required/named call");
    ZERO_ASSIGN(expected,document.member(pointer+"/expected_arguments"));
    if(!expected)return failure("missing expected arguments");
    ZERO_ASSIGN(validator,JsonSchema::compile("{\"const\":"+*expected+"}"));return validator.validate(arguments);
  }
  if(calls.size())return failure("final answer contains a call");
  bool no_calls=false;
  if(!config["expect_no_calls"].get(no_calls)&&no_calls)return {};
  std::string_view expected_text;
  if(!config["expected_text"].get(expected_text)) {
    if(content!=expected_text)return failure("unexpected plain answer: "+std::string(content));
    return {};
  }
  ZERO_ASSIGN(schema,document.member(pointer+"/schema"));if(!schema)return failure("missing final response schema");
  ZERO_ASSIGN(validator,JsonSchema::compile(*schema));ZERO_CHECK(validator.validate(content));
  simdjson::dom::element expected;std::string predicate=R"({"type":"object","properties":{)";
  if(!config["expected"].get(expected)){
    simdjson::dom::object fields;if(expected.get(fields))return failure("expected values must be an object");
    bool first=true;std::string required="[";
    for(auto [key,value]:fields){if(!first){predicate+=',';required+=',';}first=false;
      predicate+=json_quote(key)+":{\"const\":"+simdjson::minify(value)+"}";required+=json_quote(key);}
    predicate+="},\"required\":"+required+"]}";
    ZERO_ASSIGN(constraints,JsonSchema::compile(predicate));ZERO_CHECK(constraints.validate(content));
  }
  simdjson::dom::element ranges;simdjson::dom::object bounds;
  if(!config["ranges"].get(ranges)&&!ranges.get(bounds)) {
    simdjson::dom::parser values;simdjson::dom::element answer;if(values.parse(content).get(answer))return failure("invalid answer JSON");
    for(auto [key,limits]:bounds){simdjson::dom::array pair;if(limits.get(pair)||pair.size()!=2)return failure("invalid bounds");
      auto it=pair.begin();double low=0,high=0,value=0;
      if((*it).get(low)||(*++it).get(high)||answer[key].get(value)||value<low||value>high)return failure("value outside semantic range");}
  }
  return {};
}
[[nodiscard]] Status run(int argc,char** argv){
  if(argc==3&&std::string_view(argv[1])=="fold")return fold(argv[2]);
  if(argc!=5)return failure("usage: structured_check fold RESPONSE | call/check CASES INDEX SUMMARY");
  const std::string_view mode=argv[1];if(mode!="call"&&mode!="check")return failure("unknown check mode");
  ZERO_ASSIGN(index,parse_number<size_t>(argv[3],"scenario index"));return check(mode,argv[2],index,argv[4]);
}
}
int main(int argc,char** argv){const auto status=run(argc,argv);if(status)return 0;std::cerr<<status.error().message<<'\n';return 1;}
