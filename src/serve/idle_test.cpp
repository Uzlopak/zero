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
  static void asleep(IdleServer& server) {
    std::unique_lock lock(server.mutex_);
    test_require(server.changed_.wait_for(lock,5s,[&] { return server.asleep_; }),"no sleep pending");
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
// A picture's turn: it waits for the running reply, the model makes way only without room, and chat comes back after it.
void exclusive(bool room) {
  int loads=0;
  std::atomic<bool> working=false;
  IdleServer server(std::make_unique<ServeApi>(fake_engine(),ApiOptions{}),[&]() -> Result<Api> {
    test_require(!working,"no reload during the work");
    ++loads;
    return std::make_unique<ServeApi>(fake_engine(),ApiOptions{});
  },0s);
  struct Blocked : ApiTestResponse {
    std::binary_semaphore entered{0},resume{0};
    bool event(std::string_view text) override {
      if (events.empty()) { entered.release(); resume.acquire(); }
      return ApiTestResponse::event(text);
    }
  } running;
  std::thread reply([&] {server.handle({"POST","/v1/completions","","application/json","localhost",R"({"prompt":"test","stream":true})"},running);});
  test_require(running.entered.try_acquire_for(5s),"a reply is running");
  std::binary_semaphore asked(0),started(0),finish(0);
  Status done=failure("not run");
  std::thread picture([&] {
    done=server.exclusive([&] {asked.release();return true;},[&] {return room;},[&]() -> Status {
      working=true;
      started.release();
      finish.acquire();
      working=false;
      return {};
    });
  });
  test_require(asked.try_acquire_for(5s) && !working,"the picture waits for the reply");
  running.resume.release();
  reply.join();
  test_require(running.ended && started.try_acquire_for(5s),"then it runs");
  test_require(call(server,"/health").status==200 && call(server,"/v1/models","GET","").status==200,"monitoring goes on meanwhile");
  ApiTestResponse later;
  std::thread message([&] {later=call(server,"/v1/chat/completions","POST");});
  std::this_thread::sleep_for(50ms);
  test_require(working && !loads,"a message waits for the picture");
  finish.release();
  picture.join();
  message.join();
  test_ok(done);
  test_require(later.status==200 && loads==(room?0:1),"and is answered after it, with a reload only if the model left");
  test_require(!server.exclusive([] {return true;},[] {return true;},[] {return Status(failure("broken"));}) &&
               call(server,"/v1/chat/completions","POST").status==200,"a failed picture leaves the chat usable");
}
// A client that leaves while waiting gives up its turn; attached routes come first.
void exclusive_given_up() {
  IdleServer server(make_api(),[]() -> Result<Api> {return make_api();},0s);
  server.attach([](const HttpCall& request,Responder& out) {
    if (request.path!="/image") return false;
    out.send(200,"text/html","page");
    return true;
  });
  test_require(call(server,"/image").body=="page" && call(server,"/v1/models").status==200,"attached routes");
  test_require(server.authorized({"GET","/","Bearer spare","","",""}) && !server.authorized({"GET","/","Bearer no","","",""}),"keys");
  std::binary_semaphore started(0),finish(0);
  std::thread first([&] {
    test_ok(server.exclusive([] {return true;},[] {return true;},[&]() -> Status {started.release();finish.acquire();return {};}));
  });
  test_require(started.try_acquire_for(5s),"first turn");
  bool ran=false;
  test_require(!server.exclusive([] {return false;},[] {return true;},[&]() -> Status {ran=true;return {};}) && !ran,"left while waiting");
  finish.release();
  first.join();
  server.cancel();
  test_require(!server.exclusive([] {return true;},[] {return true;},[&]() -> Status {ran=true;return {};}) && !ran,"none after a stop");
}
// An operator's sleep holds until a wake: no request loads the model meanwhile.
void sleep_and_wake() {
  int loads=0;
  bool fail=false;
  IdleServer server(make_api(),[&]() -> Result<Api> {
    ++loads;
    if (fail) return failure("private-file-name",ErrorCode::io);
    return make_api();
  },0s);
  constexpr auto chat="/v1/chat/completions";
  test_require(call(server,"/sleep").status==405 && call(server,"/sleep","POST","").status==401 &&
      call(server,"/wake","POST","Bearer no").status==401 &&
      call(server,"/sleep","POST","Bearer primary","localhost","text/plain").status==415 &&
      call(server,"/sleep","POST","Bearer primary","evil.net").status==403,"guarded like a model request");
  test_require(call(server,"/wake","POST").body==R"({"status":"awake"})" && !loads,"waking an awake server does nothing");
  for (int again=0;again<2;++again)
    test_require(call(server,"/sleep","POST").body==R"({"status":"asleep"})","sleep, then sleep again");
  test_require(call(server,"/health","GET","").body.contains(R"("sleeping":true)"),"reported as sleeping");
  const auto refused=call(server,chat,"POST");
  test_require(refused.status==503 && refused.body.contains("model_asleep") && refused.body.contains("/wake") &&
      call(server,"/tokenize","POST").status==503 && !loads,"requests are refused and load nothing");
  test_require(!server.exclusive([] {return true;},[] {return true;},[] {return Status{};}),"no picture either");
  fail=true;
  const auto failed=call(server,"/wake","POST");
  test_require(failed.status==503 && !failed.body.contains("private-file-name") && loads==1 &&
      call(server,chat,"POST").body.contains("model_asleep") && loads==1,"a failed wake keeps the hold");
  fail=false;
  test_require(call(server,"/wake","POST").body==R"({"status":"awake"})" && loads==2,"wake loads the model");
  test_require(call(server,chat,"POST").status==200 && call(server,"/wake","POST").status==200 && loads==2,"and it answers");
  ApiTestResponse alone;
  make_api()->handle({"POST","/sleep","Bearer primary","application/json","localhost","{}"},alone);
  test_require(alone.status==404,"an API that owns no model cannot release it");
}
// A sleep lets the reply in progress finish; whatever arrives meanwhile is refused, except what steers that reply.
void sleep_waits() {
  ApiOptions options;
  options.thinking=true;
  options.sampling.reasoning_budget=128;
  IdleServer server(std::make_unique<ServeApi>(fake_engine(),options),[]() -> Result<Api> {
    return failure("unexpected reload");
  },0s);
  struct Blocked : ApiTestResponse {
    std::binary_semaphore entered{0},resume{0};
    std::string first;
    bool event(std::string_view text) override {
      if (first.empty()) { first=text; entered.release(); resume.acquire(); }
      return ApiTestResponse::event(text);
    }
  } running;
  std::thread reply([&] {server.handle({"POST","/v1/chat/completions","","application/json","localhost",
      R"({"messages":[{"role":"user","content":"hello"}],"stream":true,"reasoning_control":true})"},running);});
  test_require(running.entered.try_acquire_for(5s),"a reply is running");
  const auto from=running.first.find("chatcmpl-");
  test_require(from!=std::string::npos,"the stream names its completion");
  const auto id=running.first.substr(from,running.first.find('"',from)-from);
  ApiTestResponse slept;
  std::thread sleep([&] {slept=call(server,"/sleep","POST");});
  IdleServerTest::asleep(server);
  test_require(call(server,"/v1/chat/completions","POST").status==503,"refused at once");
  ApiTestResponse skipped;
  server.handle({"POST","/v1/chat/completions/control","","application/json","localhost",
      R"({"action":"reasoning_end","id":")"+id+"\"}"},skipped);
  test_require(skipped.body==R"({"success":true})","the thinking can still be skipped");
  running.resume.release();
  reply.join();
  sleep.join();
  test_require(running.ended && slept.status==200,"the reply finished, then the model was released");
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
// A sleep that cannot save the prompt cache is refused, and the server goes on answering.
void sleep_keeps_unsaved() {
  bool fail=true;
  int saves=0;
  auto engine=fake_engine();
  engine.model=std::make_unique<Saving>(fail,saves);
  engine.cache.file="test";
  IdleServer server(std::make_unique<ServeApi>(std::move(engine),ApiOptions{}),[]() -> Result<Api> {
    return failure("unexpected reload");
  },0s);
  test_require(call(server,"/v1/chat/completions","POST").status==200,"created a checkpointable conversation");
  test_require(call(server,"/sleep","POST").status==503 && call(server,"/v1/chat/completions","POST").status==200,
      "a failed save leaves the server awake");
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
  zero::serve::exclusive(true);
  zero::serve::exclusive(false);
  zero::serve::exclusive_given_up();
  zero::serve::sleep_and_wake();
  zero::serve::sleep_waits();
  zero::serve::sleep_keeps_unsaved();
}
