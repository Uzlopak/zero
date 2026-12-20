#include "serve/idle.hpp"
#include "serve/fake.hpp"
#include "serve/response_test_fixture.hpp"
#include "core/test_support.hpp"

#include <atomic>
#include <chrono>
#include <semaphore>
#include <thread>

using namespace std::chrono_literals;
namespace zero::serve {
// Advance only the deadline. The production worker still saves, releases and wakes the model.
struct IdleServerTest {
  static void expire(IdleServer& server,bool saved=true) {
    std::unique_lock lock(server.mutex_);
    server.deadline_=IdleServer::Clock::time_point::min();
    server.changed_.notify_all();
    test_require(server.changed_.wait_for(lock,5s,[&] {
      return !server.releasing_ && (saved ? !server.live_ : server.deadline_>IdleServer::Clock::now());
    }),"idle deadline did not finish");
  }
  static void overlap(IdleServer& server) {
    std::unique_lock lock(server.mutex_);
    test_require(server.changed_.wait_for(lock,5s,[&] { return server.waiting_>0; }),"no caller waiting for the model");
  }
  static void expire_busy(IdleServer& server) {
    std::lock_guard lock(server.mutex_);
    test_require(server.users_==2 && server.live_,"both active and queued requests keep the model");
    server.deadline_=IdleServer::Clock::time_point::min();
    server.changed_.notify_all();
  }
};
namespace {
using Api=std::unique_ptr<ServeApi>;
Api make_api() {
  auto engine=fake_engine(512,2);
  engine.model_id="test-idle";
  ApiOptions options;
  options.api_key="primary";
  options.api_keys={"secondary","spare"};
  options.sampling.filters.top_k=45;
  options.sampling.filters.min_p=0.25;
  options.sampling.reasoning_budget=128;
  return std::make_unique<ServeApi>(std::move(engine),std::move(options));
}
ApiTestResponse call(IdleServer& server,std::string path,std::string method="GET",std::string key="Bearer secondary",
                     std::string host="localhost",std::string type="application/json") {
  ApiTestResponse response;
  server.handle({std::move(method),std::move(path),std::move(key),std::move(type),std::move(host),
      R"({"content":"test","messages":[{"role":"user","content":"hello"}]})"},response);
  return response;
}
void idle_routes() {
  int loads=0;
  IdleServer server(make_api(),[&]() -> Result<Api> { ++loads;return make_api(); },1h);
  test_require(server.sequence_count()==2,"live slot count");
  test_require(call(server,"/v1/models","GET","Bearer primary").status==200,"original key");
  test_require(call(server,"/v1/models","GET","Bearer spare").status==200,"additional key");
  IdleServerTest::expire(server);
  const auto props=call(server,"/props");
  test_require(props.status==200 && props.body.contains(R"("model_alias":"test-idle")") &&
      props.body.contains(R"("total_slots":2)") && props.body.contains(R"("top_k":45)") &&
      props.body.contains(R"("min_p":0.25)") && props.body.contains(R"("reasoning_budget":128)"),"idle metadata and sampling defaults");
  for (const auto* path:{"/metrics","/slots","/requests","/experts","/queue","/tools","/v1/models"}) {
    test_require(call(server,path).status==200,"monitoring remains available asleep");
    test_require(call(server,path,"GET","").status==401,"idle monitoring remains private");
  }
  test_require(call(server,"/health","GET","").body.contains(R"("sleeping":true)"),"public sleeping state");
  test_require(call(server,"/metrics").body.contains("zero_sleeping 1"),"sleep metric");
  constexpr auto inference="/v1/chat/completions";
  test_require(call(server,inference,"POST","Bearer secondary-extra").status==401 &&
      call(server,inference,"POST","Bearer primary","evil.net").status==403 &&
      call(server,inference,"POST","Bearer primary","localhost","text/plain").status==415 &&
      call(server,inference).status==405 && call(server,"/missing","POST").status==404,"invalid requests refused before wake");
  test_require(loads==0,"polling and unauthorized calls cannot load the model");
  test_ok(server.save_cache());
  test_require(call(server,"/tokenize","POST").status==200 && loads==1,"inspection wakes the tokenizer");
  test_require(call(server,inference,"POST").body.contains("hello") && loads==1,"generation reuses a reload");
  server.cancel();
  test_require(call(server,inference,"POST").status==503,"cancel prevents admission");
}
void idle_audio() {
  std::weak_ptr<int> weights;
  int loads=0;
  auto load=[&]() -> Result<Api> {
    auto engine=fake_engine();
    auto owner=std::make_shared<int>(++loads);
    weights=owner;
    engine.transcribe=[owner](const AudioUpload&, const auto&) -> Result<asr::Transcription> {
      asr::Transcription result{};
      result.text=std::to_string(*owner);
      return result;
    };
    return std::make_unique<ServeApi>(std::move(engine),ApiOptions{});
  };
  IdleServer server(test_value(load()),load,1h);
  IdleServerTest::expire(server);
  test_require(weights.expired() && call(server,"/props").body.contains(R"("audio":true)"),
               "sleep retains capability without ASR weights");
  test_require(call(server,"/v1/audio/transcriptions","POST","","localhost","multipart/form-data; boundary=x").status==400
      && loads==1,"malformed WAV requests cannot wake the model");
  test_require(call(server,"/tokenize","POST").status==200 && loads==2 && !weights.expired(),"ASR reloads with the model");
}
void coalesced(bool fail,bool cancel=false) {
  std::binary_semaphore entered(0),resume(0);
  std::atomic<int> loads=0;
  IdleServer server(make_api(),[&]() -> Result<Api> {
    if (++loads==1) {
      entered.release();
      resume.acquire();
      if (fail) return failure("private-file-name",ErrorCode::io);
    }
    return make_api();
  },1h);
  IdleServerTest::expire(server);
  const auto request=[&] { return call(server,"/v1/chat/completions","POST"); };
  ApiTestResponse first,second;
  std::thread a([&] {first=request();});
  test_require(entered.try_acquire_for(5s),"wake started");
  std::thread b([&] {second=request();});
  IdleServerTest::overlap(server);
  test_require(call(server,"/health").status==200,"monitoring stays responsive during reload");
  if (cancel) server.cancel();
  resume.release();
  a.join();
  b.join();
  test_require(first.status==(fail||cancel?503:200) && second.status==first.status && loads==1,"one wake shared by overlapping calls");
  test_require(!first.body.contains("private-file-name"),"no private loader diagnostics in response");
  if (cancel) {
    test_require(request().status==503 && loads==1,"cancelled reload cannot publish a new model");
    return;
  }
  test_require(request().status==200 && loads==(fail?2:1),"retry after failure");
}
void active_and_queued() {
  IdleServer server(std::make_unique<ServeApi>(fake_engine(),ApiOptions{}),[]() -> Result<Api> {
    return failure("unexpected reload");
  },1h);
  struct Blocked : ApiTestResponse {
    std::binary_semaphore entered{0},resume{0};
    bool event(std::string_view text) override {
      if (events.empty()) {
        entered.release();
        resume.acquire();
      }
      return ApiTestResponse::event(text);
    }
  } first,second;
  const HttpCall stream{"POST","/v1/completions","","application/json","localhost",
      R"({"prompt":"test","stream":true,"return_progress":true})"};
  std::thread a([&] {server.handle(stream,first);});
  test_require(first.entered.try_acquire_for(5s),"active stream");
  std::thread b([&] {server.handle(stream,second);});
  test_require(second.entered.try_acquire_for(5s),"queued stream");
  IdleServerTest::expire_busy(server);
  test_require(call(server,"/queue").body.contains("queued"),"model still has a queued request");
  first.resume.release();
  a.join();
  second.resume.release();
  b.join();
  test_require(first.ended && second.ended,"both requests finished");
  IdleServerTest::expire(server);
}
struct Saving : ServeModel {
  bool& fail;
  int& saves;
  std::binary_semaphore entered{0},resume{0};
  explicit Saving(bool& failed,int& count):fail(failed),saves(count) {}
  Status configure(const SamplingParams&) override {return {};}
  Status feed(std::span<const uint32_t>,size_t) override {return {};}
  Status rewind(uint32_t) override {return {};}
  Result<int32_t> select(std::span<const uint32_t>) override {return 256;}
  Status save_state(const std::string&) override {
    ++saves;
    if (fail) return failure("unwritable cache");
    if (saves==2) {
      entered.release();
      resume.acquire();
    }
    return {};
  }
};
void save_before_release() {
  bool fail=true;
  int saves=0;
  auto engine=fake_engine();
  engine.model=std::make_unique<Saving>(fail,saves);
  auto* saver=static_cast<Saving*>(engine.model.get());
  engine.cache.file="test";
  IdleServer server(std::make_unique<ServeApi>(std::move(engine),ApiOptions{}),[]() -> Result<Api> {
    return failure("unexpected reload");
  },1h);
  test_require(call(server,"/v1/chat/completions","POST").status==200,"created a checkpointable conversation");
  IdleServerTest::expire(server,false);
  test_require(saves==1 && call(server,"/metrics").body.contains("zero_sleeping 0"),"a failed save keeps the live model");
  fail=false;
  std::thread expire([&] { IdleServerTest::expire(server,false); });
  test_require(saver->entered.try_acquire_for(5s),"cache save started");
  ApiTestResponse result;
  std::thread arriving([&] {result=call(server,"/v1/chat/completions","POST");});
  IdleServerTest::overlap(server);
  test_require(call(server,"/health").status==200,"monitoring stays responsive while saving");
  saver->resume.release();
  expire.join();
  arriving.join();
  test_require(saves==2 && result.status==200,"request during a save keeps the model resident");
  IdleServerTest::expire(server);
  test_require(saves==3,"successful save before release");
}
}
}
int main() {
  zero::serve::idle_routes();
  zero::serve::idle_audio();
  zero::serve::coalesced(false);
  zero::serve::coalesced(true);
  zero::serve::coalesced(false,true);
  zero::serve::active_and_queued();
  zero::serve::save_before_release();
}
