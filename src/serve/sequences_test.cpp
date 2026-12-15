#include "serve/fake.hpp"
#include "serve/response_test_fixture.hpp"
#include "core/test_support.hpp"
#include <barrier>
#include <future>
#include <thread>

using namespace zero;
using namespace zero::serve;
int main() {
  auto engine=fake_engine(8192,2);
  ServeApi api(std::move(engine),{});
  std::barrier both{2};
  struct Response final:ApiTestResponse {
    std::barrier<>& both;
    bool met=false;
    explicit Response(std::barrier<>& b):both(b) {}
    bool event(std::string_view text) override {
      // Rendezvous after real output, while both requests still own their sequences.
      if (!met&&text.contains("\"content\":")) { met=true;both.arrive_and_wait(); }
      return ApiTestResponse::event(text);
    }
  } a(both),b(both);
  const auto run=[&](std::string prompt,Response& response) {
    api.handle({"POST","/v1/chat/completions","","application/json","localhost",
      "{\"messages\":[{\"role\":\"user\",\"content\":\""+prompt+"\"}],\"stream\":true}"},response);
    test_require(test_value(response.reply()).content==prompt,"independent sequence answer");
  };
  auto first=std::async(std::launch::async,[&]{run("first conversation",a);});
  auto second=std::async(std::launch::async,[&]{run("second conversation",b);});
  test_require(first.wait_for(std::chrono::seconds(10))==std::future_status::ready&&
      second.wait_for(std::chrono::seconds(10))==std::future_status::ready,"requests must interleave before either completes");
  first.get();second.get();
  ApiTestResponse props;api.handle({"GET","/props","","","localhost",""},props);
  test_require(props.body.contains("\"total_slots\":2"),"advertise real sequence capacity");
  ApiTestResponse metrics;api.handle({"GET","/metrics","","","localhost",""},metrics);
  test_require(metrics.body.contains("zero_requests_running 0")&&metrics.body.contains("zero_requests_waiting 0"),"all leases drain");
  // More clients than slots must queue without mixing model state or response IDs.
  std::vector<std::future<void>> clients;
  for(size_t client=0;client<16;++client)clients.push_back(std::async(std::launch::async,[&,client]{
    const auto prompt="queued conversation "+std::to_string(client);
    ApiTestResponse response;
    api.handle({"POST","/v1/completions","","application/json","localhost","{\"prompt\":\""+prompt+"\"}"},response);
    test_require(response.status==200&&test_value(response.reply()).content==prompt,"queued multi-sequence response");
  }));
  for(auto& client:clients)client.get();
  ApiTestResponse invalid;
  api.handle({"POST","/v1/chat/completions","","application/json","localhost",
    R"({"messages":[{"role":"user","content":"wrong"}],"response_format":{"type":"json_schema","json_schema":{"schema":{"type":"object","properties":{"reply":{"type":"boolean"}},"required":["reply"],"additionalProperties":false}}}})"},invalid);
  test_require(invalid.status==400,"unsupported constrained backend releases its slot before streaming");
  ApiTestResponse healthy;
  api.handle({"POST","/v1/completions","","application/json","localhost",R"({"prompt":"healthy after slot error"})"},healthy);
  test_require(test_value(healthy.reply()).content=="healthy after slot error","failed slot does not poison later requests");
}
