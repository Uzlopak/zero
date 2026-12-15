#include "serve/schema_test_fixture.hpp"
#include "serve/json_document.hpp"
#include "core/file_read.hpp"
#include <fstream>
#include <simdjson.h>

namespace zero::serve {
Result<std::vector<SchemaCase>> load_schema_cases(const std::string& path) {
  std::ifstream input(path);
  if(!input)return failure("cannot open schema fixtures: "+path);
  ZERO_ASSIGN(text,read_text(input,path));
  ZERO_ASSIGN(document,JsonDocument::parse(text));
  simdjson::dom::parser parser;
  simdjson::dom::array cases;
  if(parser.parse(text)["cases"].get(cases))return failure("schema fixtures need a cases array");
  std::vector<SchemaCase> result;
  size_t index=0;
  for(const auto item:cases) {
    std::string_view name,compilation;
    simdjson::dom::array examples;
    if(item["name"].get(name)||item["compile"].get(compilation)||item["tests"].get(examples))
      return failure("invalid schema fixture fields");
    ZERO_ASSIGN(schema,document.member("/cases/"+std::to_string(index++)+"/schema"));
    if(!schema)return failure("schema fixture is missing its schema");
    SchemaCase out{std::string(name),std::move(*schema),std::string(compilation),{}};
    if(compilation!="supported"&&compilation!="unsupported"&&compilation!="invalid")
      return failure("unknown schema fixture compilation expectation");
    for(const auto sample:examples) {
      std::string_view json;bool valid=false,generated=false;
      if(sample["json"].get(json)||sample["valid"].get(valid)||sample["generated"].get(generated)||(generated&&!valid))
        return failure("invalid schema fixture example");
      out.examples.push_back({std::string(json),valid,generated});
    }
    result.push_back(std::move(out));
  }
  if(result.empty())return failure("schema fixture corpus is empty");
  return result;
}
}
