#include "serve/fake.hpp"
#include "serve/response_test_fixture.hpp"
#include "core/test_support.hpp"
#include <simdjson.h>

using namespace zero;
using namespace zero::serve;

namespace {
struct Selected final : ServeModel {
  uint32_t first=0;
  bool use=false;
  std::array<std::array<TokenProbability,3>,3> reports{};
  Status configure(const SamplingParams& settings) override {
    use=settings.filters.logprobs;
    first=0;
    for(uint32_t row=0;row<3;++row)reports[row]={TokenProbability{'a'+row,-0.5f},{'a'+row,-0.5f},{'x',-1.f}};
    return {};
  }
  std::span<const TokenProbability> probabilities(uint32_t row) const override {
    if (!use || row+first>=3) return {};
    return reports[first+row];
  }
  Status feed(std::span<const uint32_t>,size_t) override { return {}; }
  Result<int32_t> select(std::span<const uint32_t>) override {return 'a';}
  Status rewind(uint32_t) override {return {};}
  uint32_t draft_width() const override {return 2;}
  Result<std::vector<uint32_t>> draft(uint32_t) override {first=1;return std::vector<uint32_t>{'b','c',256};}
};
void check(bool stream) {
  auto engine=fake_engine(64);
  engine.model=std::make_unique<Selected>();
  ServeApi api(std::move(engine),{});
  ApiTestResponse out;
  std::string json=R"({"messages":[{"role":"user","content":"Hi"}],"logprobs":true,"top_logprobs":2,"stream":)";
  json+=stream?"true}":"false}";
  api.handle({"POST","/v1/chat/completions","","application/json","localhost",json},out);
  const auto reply=test_value(out.reply());
  test_require(reply.content=="abc" && !reply.error,"expected streamed or complete content");
  std::string tokens;
  auto consume=[&](const std::string& body) {
    simdjson::dom::parser parser;
    simdjson::dom::array entries;
    if(parser.parse(body)["choices"].at(0)["logprobs"]["content"].get(entries))return;
    for(auto entry:entries) {
      std::string_view token;
      simdjson::dom::array top;
      test_require(!entry["token"].get(token) && !entry["top_logprobs"].get(top) && top.size()==2,"reported alternatives");
      tokens+=token;
    }
  };
  if(stream)for(const auto& event:out.events)consume(event);
  else consume(out.body);
  test_require(tokens==reply.content,"report only accepted rows in output order");
}
}
int main() {
  check(false);check(true);
  auto custom=test_value(parse_completion_request(R"({"prompt":"a","typical_p":0.8,"dry_multiplier":1,
    "xtc_probability":0.25,"dry_penalty_last_n":-1,"dry_sequence_breakers":["!"],"samplers":["xtc","dry"]})",{}));
  const auto& a=custom.sampling.filters.advanced;
  test_require(a.typical_p==.8 && a.dry_multiplier==1 && a.xtc_probability==.25 && a.samplers.front()=="xtc" &&
               a.dry_sequence_breakers==std::vector<std::string>{"!"},"advanced sampling options");
  for (const auto invalid:{R"("typical_p":-1)",R"("xtc_threshold":0.9)",R"("dry_allowed_length":1.5)",
                           R"("samplers":["xtc","xtc"])",R"("dry_sequence_breakers":[1])",R"("samplers":["xtc,dry"])"})
    test_require(!parse_completion_request(std::string(R"({"prompt":"a",)")+invalid+"}",{}),"invalid advanced filter");
  auto legacy=test_value(parse_completion_request(R"({"prompt":"a","logprobs":3})",{}));
  test_require(legacy.sampling.filters.logprobs && legacy.sampling.filters.top_logprobs==3,"legacy completions alternatives");
  ServeApi api(fake_engine(64),{});
  ApiTestResponse out;
  api.handle({"POST","/v1/completions","","application/json","localhost",R"({"prompt":"a","logit_bias":{"99999":1}})"},out);
  test_require(out.status==400,"out of vocabulary bias");
}
