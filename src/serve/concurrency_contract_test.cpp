// Queued-client correctness, not parallel GPU execution or a timing benchmark.
#include "serve/fake.hpp"
#include "serve/json.hpp"
#include "serve/response_test_fixture.hpp"
#include "core/test_support.hpp"
#include <barrier>
#include <array>
#include <iostream>
#include <set>
#include <thread>
#include <simdjson.h>

using namespace zero;
using namespace zero::serve;
namespace {
ApiTestResponse post(ServeApi& api,const std::string& prompt,bool stream) {
  ApiTestResponse response;
  api.handle({"POST","/v1/chat/completions","","application/json","localhost",
      "{\"messages\":[{\"role\":\"user\",\"content\":"+json_quote(prompt)+"}],\"max_tokens\":64,\"stream\":"+
      (stream?"true":"false")+"}"},response);return response;
}
std::string response_id(const ApiTestResponse& response) {
  const auto& text=response.body.empty()?response.events.front():response.body;
  simdjson::dom::parser parser;simdjson::dom::element root;std::string_view id;
  test_require(!parser.parse(text).get(root)&&!root["id"].get(id),"completion ID");return std::string(id);
}
}
int main() {
  ServeApi api(fake_engine(512),{});constexpr size_t clients=16;
  std::barrier ready{std::ptrdiff_t(clients)};
  std::vector<std::array<std::string,2>> ids(clients);
  std::vector<std::thread> threads;
  for(size_t client=0;client<clients;++client)threads.emplace_back([&,client]{
    ready.arrive_and_wait();
    for(size_t turn=0;turn<2;++turn) {
      const std::string prompt="client "+std::to_string(client)+" turn "+std::to_string(turn)+" 妈 🤗";
      const bool stream=(client+turn)%2;
      const auto response=post(api,prompt,stream);const auto reply=test_value(response.reply());
      test_require(response.status==200&&reply.content==prompt&&reply.finish=="stop"&&reply.calls.empty(),"concurrent client output isolation");
      test_require(!stream||(response.ended&&reply.done),"concurrent stream completes");
      ids[client][turn]=response_id(response);
    }
  });
  for(auto& thread:threads)thread.join();
  std::set<std::string> unique;
  for(const auto& client:ids)for(const auto& id:client)test_require(unique.insert(id).second,"completion IDs must not leak between clients");
  ApiTestResponse metrics;api.handle({"GET","/metrics","","","localhost",""},metrics);
  test_require(metrics.body.contains("zero_requests_running 0")&&metrics.body.contains("zero_requests_waiting 0"),"queue drains after clients finish");
  struct Gone final : ApiTestResponse {bool alive() override{return false;}} gone;
  api.handle({"POST","/v1/chat/completions","","application/json","localhost",R"({"messages":[{"role":"user","content":"left"}]})"},gone);
  test_require(gone.status==0&&gone.body.empty()&&gone.events.empty(),"client that left gets no generation");
  test_require(test_value(post(api,"healthy after disconnect",false).reply()).content=="healthy after disconnect","disconnect does not poison next request");
  api.cancel();const auto stopped=post(api,"after shutdown",true);
  test_require(stopped.status==503&&stopped.events.empty()&&stopped.body.contains("shutting down"),"shutdown rejects new work before streaming");
  std::cout<<"32 queued completions, unique IDs, disconnect recovery and shutdown passed\n";
}
