// Normal and rejected server operations adapted from llama.cpp basic/security tests.
#include "serve/fake.hpp"
#include "runner/expert_activity.hpp"
#include "serve/response_test_fixture.hpp"
#include "core/test_support.hpp"
#include <array>
#include <iostream>
#include <simdjson.h>

using namespace zero;
using namespace zero::serve;
namespace {
ApiTestResponse call(ServeApi& api,std::string path,std::string method="GET",std::string key={},std::string host="localhost",
    std::string type="application/json",std::string body=R"({"messages":[{"role":"user","content":"Hi"}]})") {
  ApiTestResponse response;api.handle({std::move(method),std::move(path),std::move(key),std::move(type),std::move(host),std::move(body)},response);return response;
}
void experts() {
  ServeApi disabled(fake_engine(), {});
  test_require(call(disabled,"/experts").body==R"({"enabled":false})" && call(disabled,"/experts","POST").status==405,
      "expert collection is opt-in and read-only");
  auto engine=fake_engine();
  auto activity=test_value(ExpertActivity::create(1,3,2));
  engine.experts=activity;
  ServeApi api(std::move(engine),{});
  const uint32_t ids[]{2,0,9,9};
  test_ok(activity->routes(ids,4,1,0));
  const auto reply=call(api,"/experts");
  test_require(reply.status==200 && reply.body.contains(R"("enabled":true)") &&
      reply.body.contains(R"("counts":[1,0,1])") && reply.body.contains(R"("latest":[1,0,1])"),
      "live layer-major counts and latest pass");
}
void history() {
  ServeApi api(fake_engine(), {});
  test_require(call(api, "/requests").body == "[]" && call(api, "/requests", "POST").status == 405,
               "request history starts empty and is read-only");
  for (int i = 0; i < 102; ++i) {
    const auto reply = call(api, "/v1/completions", "POST", {}, "localhost", "application/json",
                            R"({"prompt":"private-text","max_tokens":3})");
    test_require(reply.status == 200, "completion counted");
  }
  const auto response = call(api, "/requests");
  simdjson::dom::parser parser;
  simdjson::dom::array rows;
  test_require(response.status == 200 && !response.body.contains("private") &&
               !parser.parse(response.body).get(rows) && rows.size() == 100, "bounded metadata only");
  int number = 102;
  for (const auto row : rows) {
    std::string_view id, reason;
    uint64_t tokens = 0;
    double elapsed = 0;
    test_require(!row["request_id"].get(id) && id.ends_with("-" + std::to_string(number--)) &&
                 !row["finish_reason"].get(reason) && reason == "length" &&
                 !row["completion_tokens"].get(tokens) && tokens == 3 &&
                 !row["duration_ms"].get(elapsed) && elapsed >= 0, "newest request first with timing and outcome");
    double first = 0, queued = 0;
    simdjson::dom::object bins;
    test_require(!row["ttft_ms"].get(first) && first >= 0 && first <= elapsed &&
                 !row["queue_ms"].get(queued) && queued == 0 && !row["itl_ms"].get(bins),
                 "immediate admission has no queue wait and records first token");
    uint64_t intervals = 0;
    for (const auto bin : bins) {
      uint64_t count = 0;
      test_require(!bin.value.get(count), "interval bucket is a count");
      intervals += count;
    }
    test_require(intervals == tokens - 1, "each token after the first contributes one interval");
  }
}
void metadata() {
  auto engine=fake_engine(262144);engine.model_id="zero/agent\"🦊";
  ApiOptions options;options.sampling.penalties={1.25f,-1,0.5f,-0.25f};ServeApi api(std::move(engine),options);
  for(const std::string_view host:{"localhost","localhost:8080","127.0.0.1","127.0.0.1:8080","[::1]","[::1]:8080"})
    test_require(call(api,"/health","GET",{},std::string(host)).status==200,"valid loopback Host");
  const auto models=call(api,"/v1/models");simdjson::dom::parser parser;simdjson::dom::element root;
  test_require(models.status==200&&!parser.parse(models.body).get(root),"model discovery");
  simdjson::dom::array data;test_require(!root["data"].get(data)&&data.size()==1,"one served model");
  const auto model=*data.begin();std::string_view id,object;uint64_t context=0;
  test_require(!model["id"].get(id)&&id=="zero/agent\"🦊"&&!model["object"].get(object)&&object=="model"&&
      !model["context_length"].get(context)&&context==262144,"escaped model alias and context");
  const auto props=call(api,"/props");simdjson::dom::parser props_parser;
  test_require(props.status==200&&!props_parser.parse(props.body).get(root)&&!root["total_slots"].get(context)&&context==1,
      "single-sequence capabilities");
  const auto params=root["default_generation_settings"]["params"];
  double repeat=0,presence=0,frequency=0;int64_t window=0;
  test_require(!params["repeat_penalty"].get(repeat)&&repeat==1.25&&!params["repeat_last_n"].get(window)&&window==-1&&
      !params["presence_penalty"].get(presence)&&presence==0.5&&!params["frequency_penalty"].get(frequency)&&frequency==-0.25,
      "server advertises configured penalty defaults");
  bool vision=true,audio=true;
  test_require(!root["modalities"]["vision"].get(vision)&&!vision&&!root["modalities"]["audio"].get(audio)&&!audio,
      "unsupported modalities are not advertised");
  const auto metrics=call(api,"/metrics");test_require(metrics.status==200&&metrics.body.contains("zero_requests_running 0")&&
      metrics.body.contains("zero_requests_waiting 0"),"initial idle metrics");
}
void authentication() {
  ApiOptions policy;policy.api_key="fixture-secret";ServeApi api(fake_engine(),policy);
  test_require(call(api,"/v1/streams/lookup","POST").status==401,"stream discovery requires the key");
  test_require(call(api,"/tokenize","POST").status==401,"tokenizer requires the key");
  test_require(call(api,"/health").status==200,"health is public");
  for(const auto path:{"/v1/models","/props","/metrics","/requests","/experts","/tools","/slots","/queue","/v1/chat/completions","/v1/completions"}) {
    const bool completion=std::string_view(path).ends_with("completions");
    const auto body=std::string_view(path)=="/v1/completions"?R"({"prompt":"Hi"})":R"({"messages":[{"role":"user","content":"Hi"}]})";
    for(const std::string_view key:{"","Bearer wrong","fixture-secret","Bearer fixture-secret-extra","Bearer fixture-secre"}) {
      const auto rejected=call(api,path,completion?"POST":"GET",std::string(key),"localhost","application/json",body);
      test_require(rejected.status==401&&rejected.events.empty()&&rejected.body.contains("invalid_api_key"),"protected endpoint requires exact credential");
    }
    const auto accepted=call(api,path,completion?"POST":"GET","Bearer fixture-secret","localhost","application/json",body);
    test_require(accepted.status==200,"authenticated operation after rejection");
  }
}
void routing() {
  // A read-only list lets Llama Chat discover that this server has no built-in tools.
  ServeApi api(fake_engine(),{});
  const auto lookup=call(api,"/v1/streams/lookup","POST",{},"localhost","application/json",R"({"conversation_ids":["unknown"]})");
  test_require(lookup.status==200&&lookup.body=="[]"&&call(api,"/v1/streams/lookup","POST").status==400,
      "no resumable sessions and invalid lookup rejected");
  test_require(call(api,"/tools").body=="[]" && call(api,"/tools","POST").status==405,"no server-side tools");
  test_require(call(api,"/slots","POST").status==405 && call(api,"/tokenize","GET").status==405,"web route methods");
  for(const std::string_view host:{"attacker.example","localhost.attacker.example","localhost@attacker.example",
      "127.0.0.1.attacker.example","[::1]attacker.example","[::1].attacker.example:80","localhost:8080.evil","127.0.0.1:bad","[::1]:80@evil"})
    test_require(call(api,"/health","GET",{},std::string(host)).status==403,"DNS-rebinding Host is rejected");
  for(const std::string_view type:{"","text/plain","application/x-www-form-urlencoded","multipart/form-data","application/jsonfoo"})
    test_require(call(api,"/v1/chat/completions","POST",{},"localhost",std::string(type)).status==415,"non-JSON completion body is rejected");
  test_require(call(api,"/v1/chat/completions","POST",{},"localhost","application/json; charset=utf-8").status==200,
      "normal JSON content-type parameters");
  for(const auto method:{"GET","PUT","OPTIONS","DELETE"})
    test_require(call(api,"/v1/chat/completions",method).status==405,"unsupported completion methods");
  for(const auto path:{"/completion","/detokenize","/embedding","/v1/embeddings",
      "/reranking","/v1/responses","/lora-adapters","/infill"})
    test_require(call(api,path,"POST").status==404,"unimplemented API is rejected explicitly");
  ApiOptions network;network.local_only=false;ServeApi remote(fake_engine(),network);
  test_require(call(remote,"/health","GET",{},"model.internal:8080").status==200,"configured network mode accepts its Host");
}
}
int main(){metadata();experts();history();authentication();routing();std::cout<<"metadata, authenticated operations, routing and security contracts passed\n";}
