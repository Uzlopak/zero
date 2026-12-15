// CPU transport/state proof, adapted from pinned llama.cpp cached-token tests.
#include "serve/fake.hpp"
#include "serve/json.hpp"
#include "serve/response_test_fixture.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <iostream>
#include <simdjson.h>

using namespace zero;
using namespace zero::serve;
namespace {
struct Expected {std::string_view prompt,reply;uint64_t prompt_tokens,cached,predicted;};
ApiTestResponse complete(ServeApi& api,bool chat,bool stream,std::string_view prompt,uint32_t limit=2) {
  const auto input=chat?"\"messages\":[{\"role\":\"user\",\"content\":"+json_quote(prompt)+"}]":"\"prompt\":"+json_quote(prompt);
  ApiTestResponse response;
  api.handle({"POST",chat?"/v1/chat/completions":"/v1/completions","","application/json","localhost",
      "{"+input+",\"max_tokens\":"+std::to_string(limit)+",\"stream\":"+(stream?"true":"false")+
      ",\"stream_options\":{\"include_usage\":true}}"},response);return response;
}
void check(const ApiTestResponse& response,const Expected& expected,bool stream) {
  test_require(response.status==200&&(!stream||response.ended),"cached request completes");
  const auto reply=test_value(response.reply());
  test_require(reply.content==expected.reply&&reply.finish=="length"&&(!stream||reply.done),"warm/cold response bytes and token budget");
  auto frames=response.events;if(!stream)frames.push_back(response.body);
  size_t found=0;
  for(const auto& frame:frames) {
    if(frame=="[DONE]")continue;
    simdjson::dom::parser parser;simdjson::dom::element root,usage;
    test_require(!parser.parse(frame).get(root),"valid response JSON");
    if(root["usage"].get(usage)||usage.is_null())continue;
    ++found;uint64_t prompt=0,cached=0,predicted=0,total=0,read=0,timing_cached=0,timing_predicted=0;
    test_require(!usage["prompt_tokens"].get(prompt)&&!usage["completion_tokens"].get(predicted)&&
        !usage["total_tokens"].get(total)&&!usage["prompt_tokens_details"]["cached_tokens"].get(cached)&&
        !root["timings"]["prompt_n"].get(read)&&!root["timings"]["cache_n"].get(timing_cached)&&
        !root["timings"]["predicted_n"].get(timing_predicted),"usage and timing fields exist");
    test_require(prompt==expected.prompt_tokens&&cached==expected.cached&&predicted==expected.predicted&&
        total==expected.prompt_tokens+expected.predicted&&read==expected.prompt_tokens-expected.cached&&
        timing_cached==expected.cached&&timing_predicted==expected.predicted,"independent exact cache/usage counts");
  }
  test_require(found==1,"exactly one usage result for streaming and non-streaming");
}
void prefix_accounting() {
  // One byte per token plus a reply marker; changed suffixes share 5, then 3 bytes.
  constexpr Expected sequence[]{
    {"123456","12",7,0,2},{"123456","12",7,6,2},
    {"123459","12",7,5,2},{"123999","12",7,3,2},
    {"unrelated","un",10,0,2},{"123456","12",7,0,2},
    {"123456","12",7,6,2}};
  for(bool chat:{false,true})for(bool stream:{false,true}) {
    ServeApi api(fake_engine(),{});
    for(const auto& expected:sequence)check(complete(api,chat,stream,expected.prompt),expected,stream);
    // Extending input invalidates the old answer marker: only the six input bytes match.
    check(complete(api,chat,stream,"123456XY"),{"123456XY","12",9,6,2},stream);
    check(complete(api,chat,stream,"123456XY"),{"123456XY","12",9,8,2},stream);
  }
}
void dialogue_continuation() {
  for(bool stream:{false,true}) {
    ServeApi api(fake_engine(),{});
    check(complete(api,true,stream,"abc"),{"abc","ab",4,0,2},stream);
    ApiTestResponse response;
    api.handle({"POST","/v1/chat/completions","","application/json","localhost",
        std::string(R"({"messages":[{"role":"user","content":"abc"},{"role":"assistant","content":"ab"},{"role":"user","content":"next"}],"max_tokens":2,"stream":)")+
        (stream?"true":"false")+R"(,"stream_options":{"include_usage":true}})"},response);
    // Message terminators differ from the prior reply marker: exactly 'abc' survives.
    check(response,{"","ne",12,3,2},stream);
    // A cold server must produce the same continuation and full (uncached) usage.
    ServeApi cold(fake_engine(),{});ApiTestResponse fresh;
    cold.handle({"POST","/v1/chat/completions","","application/json","localhost",
        std::string(R"({"messages":[{"role":"user","content":"abc"},{"role":"assistant","content":"ab"},{"role":"user","content":"next"}],"max_tokens":2,"stream":)")+
        (stream?"true":"false")+R"(,"stream_options":{"include_usage":true}})"},fresh);
    check(fresh,{"","ne",12,0,2},stream);
  }
}
// Recurrent-style fixture: stepping back requires a retained checkpoint.
class CheckpointEcho final : public ServeModel {
 public:
  size_t restores=0;
  Status configure(const SamplingParams&) override{return {};}
  Status feed(std::span<const uint32_t> input,size_t) override {
    state_.insert(state_.end(),input.begin(),input.end());return {};
  }
  Result<int32_t> select(std::span<const uint32_t> input) override {
    ZERO_CHECK(feed(input,0));
    const auto marker=std::ranges::find_last(state_,257u).begin();
    if(marker==state_.end())return int32_t(256);
    auto begin=marker;while(begin!=state_.begin()&&*(begin-1)!=256)--begin;
    const auto emitted=size_t(state_.end()-marker)-1;
    return emitted<size_t(marker-begin)?int32_t(*(begin+std::ptrdiff_t(emitted))):int32_t(256);
  }
  Status rewind(uint32_t position) override {
    if(position)return failure("fixture requires checkpoint to step back");
    state_.clear();return {};
  }
  Status checkpoint(bool end) override {
    if(end)tail_=state_;else prefix_=state_;
    return {};
  }
  Result<size_t> restore_checkpoint(std::span<const uint32_t> input,size_t beyond) override {
    const std::vector<uint32_t>* best=nullptr;
    for(const auto* saved:{&prefix_,&tail_})
      if(saved->size()>beyond&&saved->size()<input.size()&&(!best||saved->size()>best->size())&&
          std::equal(saved->begin(),saved->end(),input.begin()))best=saved;
    if(!best)return size_t(0);
    state_=*best;++restores;return state_.size();
  }
 private:
  std::vector<uint32_t> state_,prefix_,tail_;
};
void retained_checkpoints() {
  for(bool stream:{false,true}) {
    auto engine=fake_engine();auto model=std::make_unique<CheckpointEcho>();auto* observed=model.get();
    engine.model=std::move(model);ServeApi api(std::move(engine),{});
    const std::string prefix(300,'p');
    const auto request=[&](std::string_view suffix,uint64_t cached) {
      ApiTestResponse response;
      api.handle({"POST","/v1/chat/completions","","application/json","localhost",
          "{\"messages\":[{\"role\":\"user\",\"content\":"+json_quote(prefix)+
          "},{\"role\":\"user\",\"content\":"+json_quote(suffix)+"}],\"max_tokens\":2,\"stream\":"+
          (stream?"true":"false")+",\"stream_options\":{\"include_usage\":true}}"},response);
      // 300 bytes + message delimiter + six bytes + reply marker = 308 tokens.
      // The session keeps the message boundary rounded down to eight: 296.
      check(response,{"",suffix.substr(0,2),308,cached,2},stream);
    };
    request("abcdef",0);request("UVWXYZ",296);request("123456",296);
    test_require(observed->restores==2,"successive changed suffixes reuse the retained prefix checkpoint");
    check(complete(api,true,stream,"unrelated"),{"unrelated","un",10,0,2},stream);
    request("UVWXYZ",296);
    test_require(observed->restores==3,"an unrelated request must not poison the retained prefix");
    request("abcdef",307);
    test_require(observed->restores==4,"returning to the original long request selects its better tail checkpoint");
  }
}
}
int main(){prefix_accounting();dialogue_continuation();retained_checkpoints();std::cout<<"54 exact raw/chat cache, continuation and retained-checkpoint usage cases passed (CPU transport/state only)\n";}
