// Opt-in measured kernel graphs through the production two-sequence serving path.
#include "serve/backend.hpp"
#include "serve/model_trace.hpp"
#include "serve/response_test_fixture.hpp"
#include "serve/json.hpp"
#include <array>
#include <barrier>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <thread>

using namespace zero;
using namespace zero::serve;
namespace {
[[nodiscard]] Status write(const std::string& path,std::string_view text) {
  std::ofstream out(path,std::ios::binary);
  if(!(out<<text<<std::flush))return failure("cannot write "+path,ErrorCode::io);
  return {};
}
std::string request(unsigned agent,uint32_t tokens,double temperature,bool independent) {
  std::string context;
  if (independent) context=agent?"Botany field notes.\n":"Garden plans.\n";
  const unsigned records=independent?(agent?13u:12u):(agent?48u:8u);
  for(unsigned i=0;i<records;++i)context+="Record "+std::to_string(i)+": a garden contains amber stones, blue ribbons, green leaves and red flowers.\n";
  return "{\"messages\":[{\"role\":\"user\",\"content\":"+json_quote(context)+"},{\"role\":\"assistant\",\"content\":\"I read these records.\"},"
    "{\"role\":\"user\",\"content\":\"Write a very long imaginative garden story of at least 1000 words. Start immediately.\"}],"
    "\"temperature\":"+std::to_string(temperature)+",\"top_p\":0.9,\"seed\":"+std::to_string(42+agent)+
    ",\"max_tokens\":"+std::to_string(tokens)+",\"enable_thinking\":false,\"stream\":true,\"stream_options\":{\"include_usage\":true}}";
}
using Answers=std::array<ApiTestReply,2>;
[[nodiscard]] Result<Answers> run(const BackendOptions& options,const std::array<std::string,2>& requests,
    const std::string& directory,bool instrument) {
  ZERO_ASSIGN(engine,load_engine(options));ModelTrace trace;
  if(instrument) {
    ZERO_ASSIGN(first,trace_model(std::move(engine.model),trace,0));engine.model=std::move(first);
    for(size_t i=0;i<engine.sequences.size();++i) {
      ZERO_ASSIGN(peer,trace_model(std::move(engine.sequences[i]),trace,uint32_t(i+1)));engine.sequences[i]=std::move(peer);
    }
  }
  ServeApi api(std::move(engine),{});std::array<ApiTestResponse,2> responses;std::barrier start(3);
  const auto call=[&](unsigned i) {start.arrive_and_wait();api.handle({"POST","/v1/chat/completions","","application/json","localhost",requests[i]},responses[i]);};
  std::jthread a(call,0),b(call,1);start.arrive_and_wait();a.join();b.join();
  Answers answers;
  for(size_t i=0;i<responses.size();++i) {
    const auto& response=responses[i];std::string raw;
    for(const auto& event:response.events)raw+="data: "+event+"\n\n";
    if(raw.empty())raw=response.body;
    ZERO_CHECK(write(directory+"/agent"+std::to_string(i)+".raw",raw));
    ZERO_ASSIGN(reply,response.reply());
    if(response.status!=200||reply.error||!reply.done||reply.finish.empty()||!reply.calls.empty())return failure("failed or incomplete trace request");
    answers[i]=std::move(reply);
  }
  ApiTestResponse metrics;api.handle({"GET","/metrics","","","localhost",""},metrics);
  ZERO_CHECK(write(directory+"/metrics.prom",metrics.body));
  if(instrument) {
    ZERO_CHECK(trace.save(directory));
    if(trace.graph(ModelTrace::Phase::decode).find("joint slots")==std::string::npos)
      return failure("the trace did not exercise joint decode");
  }
  return answers;
}
[[nodiscard]] Status check(int argc,char** argv) {
  if(argc<4)return failure("usage: qwen4_parallel_trace MODEL PLE OUT [--mtp|--dflash2 DIR] [--tokens N] [--temp T] [--context N] [--independent]");
  BackendOptions options;options.gguf=argv[1];options.parallel=2;options.context=262144;
  options.qwen4={"--ple",argv[2],"--expert-cache-max-slots","0","--cache-type-k","nvfp4","--cache-type-v","nvfp4"};
  uint32_t tokens=64;double temperature=0;bool independent=false;
  for(int i=4;i<argc;++i) {
    const std::string_view flag=argv[i];
    if(flag=="--mtp")options.qwen4.push_back("--draft");
    else if(flag=="--independent")independent=true;
    else if(flag=="--context"&&i+1<argc) {
      ZERO_ASSIGN(n,parse_number<uint32_t>(argv[++i],"context"));
      if(!n)return failure("trace context must be positive");
      options.context=n;
    }
    else if(flag=="--dflash2"&&i+1<argc)options.qwen4.insert(options.qwen4.end(),{"--model-draft",argv[++i],"--spec-draft-n-max","7"});
    else if(flag=="--tokens"&&i+1<argc) {ZERO_ASSIGN(n,parse_number<uint32_t>(argv[++i],"--tokens"));tokens=n;}
    else if(flag=="--temp"&&i+1<argc) {ZERO_ASSIGN(t,parse_number<double>(argv[++i],"--temp"));temperature=t;}
    else return failure("unknown trace option");
  }
  if(tokens<32||tokens>256||!(temperature>=0&&temperature<=2))return failure("trace needs 32..256 outputs and a finite temperature in [0,2]");
  const std::string out=argv[3];std::error_code error;
  const bool exists=std::filesystem::exists(out,error);
  if(error||exists)return failure("trace output must be a new directory",ErrorCode::io);
  for(const char* mode:{"baseline","profiled"}) {
    std::filesystem::create_directories(out+"/"+mode,error);
    if(error)return failure("cannot create trace output: "+error.message(),ErrorCode::io);
  }
  ZERO_CHECK(write(out+"/results.json","{\"passed\":false,\"reason\":\"incomplete\"}\n"));
  const std::array<std::string,2> requests{request(0,tokens,temperature,independent),request(1,tokens,temperature,independent)};
  for(size_t i=0;i<requests.size();++i)ZERO_CHECK(write(out+"/request"+std::to_string(i)+".json",requests[i]));
  std::cerr<<"Unprofiled output control\n";
  ZERO_ASSIGN(baseline,run(options,requests,out+"/baseline",false));
  std::cerr<<"Measured two-sequence prefill and decode\n";
  ZERO_ASSIGN(profiled,run(options,requests,out+"/profiled",true));
  for(size_t i=0;i<baseline.size();++i)if(baseline[i].content!=profiled[i].content||baseline[i].reasoning!=profiled[i].reasoning||baseline[i].finish!=profiled[i].finish)
    return failure("profiling changed a generated answer",ErrorCode::validation);
  ZERO_CHECK(write(out+"/results.json","{\"passed\":true,\"exact_answer_pairs\":2,\"sequences\":2,\"context_capacity\":"+std::to_string(options.context)+",\"independent\":"+(independent?"true":"false")+",\"kv\":\"nvfp4\",\"transport\":\"in-process production API, without HTTP sockets\",\"timing\":\"profiled diagnostic; not throughput\"}\n"));
  std::cout<<out<<"/profiled/{schedule,prefill,decode,mixed}.mmd\n";return {};
}
}
int main(int argc,char** argv) {const auto status=check(argc,argv);if(status)return 0;std::cerr<<status.error().message<<'\n';return 1;}
