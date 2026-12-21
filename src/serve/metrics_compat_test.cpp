// Functional adaptations of llama.cpp test_metrics.py; no performance thresholds.
#include "serve/fake.hpp"
#include "serve/metrics.hpp"
#include "serve/response_test_fixture.hpp"
#include "core/test_support.hpp"
#include <charconv>
#include <cmath>
#include <iostream>
#include <simdjson.h>

using namespace zero;
using namespace zero::serve;
namespace {
double metric(std::string_view text,std::string_view name) {
  const std::string prefix=std::string(name)+" ";
  for(size_t begin=0;begin<text.size();) {
    const auto end=text.find('\n',begin);const auto line=text.substr(begin,end==text.npos?text.size()-begin:end-begin);
    if(line.starts_with(prefix)) {
      double value=0;const auto number=line.substr(prefix.size());
      const auto parsed=std::from_chars(number.data(),number.data()+number.size(),value);
      test_require(parsed.ec==std::errc{}&&parsed.ptr==number.data()+number.size()&&std::isfinite(value)&&value>=0,
          "metric must be finite and nonnegative: "+std::string(name));return value;
    }
    begin=end==text.npos?text.size():end+1;
  }
  test_require(false,"missing metric: "+std::string(name));return 0;
}
void interval_buckets() {
  ReplyContents reply;
  for (const double elapsed_ms : {120.,121.,122.,126.,1127.}) reply.timing.observe(elapsed_ms);
  Metrics metrics;
  Generation generation;
  generation.completion_tokens = 5;
  metrics.finished("stop",generation,0,2,reply);
  const auto text=metrics.render("fixture",4096,{});
  test_require(metric(text,"zero_time_to_first_token_seconds_sum")==0.12 &&
      metric(text,R"(zero_inter_token_latency_seconds_bucket{le="0.001"})")==2 &&
      metric(text,R"(zero_inter_token_latency_seconds_bucket{le="0.005"})")==3 &&
      metric(text,R"(zero_inter_token_latency_seconds_bucket{le="1"})")==3 &&
      metric(text,"zero_inter_token_latency_seconds_count")==4 &&
      metric(text,"zero_inter_token_latency_seconds_sum")==1.007, "inclusive, cumulative intervals with overflow");
}
void analytics() {
  Metrics metrics;
  Generation reply;
  reply.completion_tokens = 4;
  reply.drafts.proposed = 5;
  reply.drafts.accepted = 3;
  reply.drafts.proposed_at = {3,2};
  reply.drafts.accepted_at = {2,1};
  reply.drafts.mtp_threshold = 0.3125f;
  ReplyContents measurements{0,0,"cmpl-timing"};
  for (const double elapsed : {500.,500.,701.,725.}) measurements.timing.observe(elapsed);
  metrics.finished("stop",reply,0,1,measurements);
  const auto json = metrics.requests_json();
  simdjson::dom::parser parser;
  simdjson::dom::element row;
  double last = 0, longest = 0, threshold = 0;
  uint64_t drafts = 0, accepted = 0, rounds = 0;
  test_require(!parser.parse(json).at(0).get(row) &&
      !row["draft_tokens"].get(drafts) && drafts == 5 &&
      !row["draft_accepted"].get(accepted) && accepted == 3 &&
      !row["draft_rounds"].get(rounds) && rounds == 3 &&
      !row["mtp_threshold"].get(threshold) && threshold == 0.3125 &&
      !row["last_gap_ms"].get(last) && last == 24 &&
      !row["max_gap_ms"].get(longest) && longest == 201, "per-reply counters and gaps exclude prefill");
  test_require(metric(metrics.render("test",8,{}),"zero_mtp_threshold")==0.3125,"latest gate");
  ReplyContents single{0,0,"cmpl-single"};
  single.timing.observe(42);
  Generation plain;
  plain.completion_tokens = 1;
  metrics.finished("stop",plain,0,0.042,single);
  const auto next = metrics.requests_json();
  test_require(!parser.parse(next).at(0).get(row) && row["mtp_threshold"].is_null() &&
      row["last_gap_ms"].is_null() && row["max_gap_ms"].is_null() &&
      !metrics.render("test",8,{}).contains("zero_mtp_threshold"),"no invented gap or stale threshold");
}
void fixed_rates() {
  Metrics metrics;Generation reply;reply.prompt_tokens=100;reply.cached_tokens=40;reply.prompt_ms=250;
  reply.completion_tokens=10;reply.predicted_ms=500;
  const auto finish=[&] {metrics.queued();metrics.started();metrics.finished("stop",reply,0,1);return metrics.render("fixture",4096,{});};
  auto text=finish();
  test_require(metric(text,"zero_decode_tokens_per_second")==18,"10 outputs in 500ms contain nine decode steps, not ten");
  test_require(metric(text,"zero_prefill_tokens_per_second")==240,"prefill rate excludes cached tokens");
  reply.completion_tokens=1;reply.prompt_tokens=10;reply.cached_tokens=9;reply.predicted_ms=50;
  text=finish();test_require(metric(text,"zero_decode_tokens_per_second")==0,"one-token reply resets latest decode rate");
  reply.completion_tokens=0;reply.predicted_ms=25;reply.prompt_ms=0;reply.cached_tokens=10;
  text=finish();
  test_require(metric(text,"zero_decode_tokens_per_second")==0&&metric(text,"zero_prefill_tokens_per_second")==0,
      "zero-output/zero-read request clears stale latest rates");
  reply.completion_tokens=2;reply.predicted_ms=0;
  text=finish();test_require(metric(text,"zero_decode_tokens_per_second")==0,"zero measured duration yields a finite zero rate");
  test_require(metric(text,"zero_generation_tokens_total")==13&&metric(text,"zero_prompt_tokens_total")==61&&
      metric(text,"zero_prefix_cache_hit_tokens_total")==69&&metric(text,"zero_prefix_cache_query_tokens_total")==130,
      "latest gauges do not change cumulative token accounting");
}
ApiTestResponse post(ServeApi& api,bool chat,bool stream,std::string_view prompt,uint32_t limit) {
  ApiTestResponse response;
  const std::string input=chat?"\"messages\":[{\"role\":\"user\",\"content\":\""+std::string(prompt)+"\"}]":"\"prompt\":\""+std::string(prompt)+"\"";
  api.handle({"POST",chat?"/v1/chat/completions":"/v1/completions","","application/json","localhost",
      "{"+input+",\"max_tokens\":"+std::to_string(limit)+",\"stream\":"+(stream?"true":"false")+
      ",\"stream_options\":{\"include_usage\":true}}"},response);return response;
}
std::string metrics(ServeApi& api) {
  ApiTestResponse response;api.handle({"GET","/metrics","","","localhost",""},response);
  test_require(response.status==200,"metrics available after completion");return response.body;
}
void expert_loads() {
  auto engine=fake_engine();
  auto checkpoints=std::make_shared<CheckpointMetrics>();
  engine.checkpoint_metrics=checkpoints;
  auto loads=std::make_shared<ExpertLoadMetrics>();
  engine.expert_loads=loads;
  ServeApi api(std::move(engine),{});
  const auto initial=metrics(api);
  test_require(initial.contains("# TYPE zero_experts_loaded gauge\n") &&
      initial.contains("# TYPE zero_expert_cache_loads_total counter\n") &&
      metric(initial,"zero_experts_loaded")==0 && metric(initial,"zero_expert_cache_loads_total")==0,
      "expert metrics start empty");
  loads->loaded=12;
  checkpoints->shared.record(120,2500000);
  checkpoints->start.record(64,1000000);
  checkpoints->ram_evictions=3;
  loads->cache_loads=21;
  const auto active=metrics(api);
  test_require(metric(active,R"(zero_checkpoint_restores_total{source="shared_ram"})")==1 &&
      metric(active,R"(zero_checkpoint_restore_seconds_total{source="shared_ram"})")==0.0025 &&
      metric(active,R"(zero_checkpoint_restore_bytes_total{source="shared_ram"})")==120 &&
      metric(active,R"(zero_checkpoint_restores_total{source="local_ram"})")==0 &&
      metric(active,R"(zero_checkpoint_restores_total{source="disk"})")==0 &&
      metric(active,R"(zero_checkpoint_restores_total{source="start_cache"})")==1 &&
      metric(active,R"(zero_checkpoint_restore_bytes_total{source="start_cache"})")==64 &&
      metric(active,R"(zero_checkpoint_evictions_total{tier="ram"})")==3,"checkpoint sources and costs");
  test_require(metric(active,"zero_experts_loaded")==12 && metric(active,"zero_expert_cache_loads_total")==21,
      "live expert metrics without activity tracing");
  loads->loaded=0;
  const auto idle=metrics(api);
  test_require(metric(idle,"zero_experts_loaded")==0 && metric(idle,"zero_expert_cache_loads_total")==21,
      "eviction and scrapes preserve cumulative loads");
}
void api_accounting() {
  for(bool chat:{false,true})for(bool stream:{false,true}) {
    ServeApi api(fake_engine(),{});uint64_t total=0;
    // A separate zero-output engine below covers immediate EOS.
    for(const uint32_t limit:{1u,4u,16u,1u}) {
      const auto response=post(api,chat,stream,"abcdefghijklmnop",limit);
      test_require(response.status==200&&(!stream||response.ended),"normal metrics request succeeds");
      auto frames=response.events;if(!stream)frames.push_back(response.body);
      size_t found=0;
      for(const auto& frame:frames) {
        if(frame=="[DONE]")continue;
        simdjson::dom::parser parser;simdjson::dom::element root,timing;
        test_require(!parser.parse(frame).get(root),"response JSON");
        if(root["timings"].get(timing))continue;
        ++found;double rate=0,ms=0;uint64_t predicted=0;
        test_require(!timing["predicted_n"].get(predicted)&&predicted==limit&&
            !timing["predicted_ms"].get(ms)&&!timing["predicted_per_second"].get(rate)&&
            std::isfinite(ms)&&ms>=0&&std::isfinite(rate)&&rate>=0,"finite timings and all emitted tokens counted");
        if(limit==1)test_require(rate==0,"first output comes from prompt logits and must not count as a decode step");
        // JSON timings round to six decimals; allow only the resulting serialization error.
        if(limit>1&&ms>0)test_require(std::abs(rate*ms-double(limit-1)*1000)<=rate*0.000001+ms*0.000001,
            "API decode rate uses the steps after the first output");
        for(const auto key:{"prompt_ms","prompt_per_second"}) {
          double value=0;test_require(!timing[key].get(value)&&std::isfinite(value)&&value>=0,"finite prompt timing");
        }
      }
      test_require(found==1,"one final timing object per response");total+=limit;
      const auto text=metrics(api);
      test_require(metric(text,"zero_generation_tokens_total")==double(total)&&metric(text,"zero_requests_running")==0&&
          metric(text,"zero_requests_waiting")==0,"all completed outputs counted and queue drains");
      if(limit==1)test_require(metric(text,"zero_decode_tokens_per_second")==0,"latest one-token gauge must be zero");
    }
    const auto text=metrics(api);
    test_require(metric(text,"zero_inter_token_latency_seconds_count")==18 &&
                 metric(text,"zero_queue_wait_seconds_count")==4 &&
                 metric(text,"zero_queue_wait_seconds_sum")==0, "one interval per subsequent token and no contention");
    test_require(metric(text,"zero_prompt_tokens_total")==20&&metric(text,"zero_prefix_cache_hit_tokens_total")==48&&
        metric(text,"zero_prefix_cache_query_tokens_total")==68,"four identical 17-token prompts: read 17+1+1+1, cached 0+16+16+16");
    const auto rejected=post(api,chat,stream,"bad",0);
    test_require(rejected.status==400&&rejected.events.empty()&&!rejected.ended,"bad request fails before SSE");
    test_require(metric(metrics(api),"zero_generation_tokens_total")==22&&metric(metrics(api),"zero_requests_running")==0,
        "rejection neither counts generated tokens nor leaks active work");
    test_require(post(api,chat,stream,"ok",1).status==200&&metric(metrics(api),"zero_generation_tokens_total")==23,
        "next successful request updates counters after rejection");
  }
  for(bool stream:{false,true}) {
    auto engine=fake_engine();engine.is_stop=[](int32_t){return true;};ServeApi api(std::move(engine),{});
    const auto response=post(api,false,stream,"first",8);const auto reply=test_value(response.reply());
    test_require(response.status==200&&reply.content.empty()&&reply.finish=="stop","immediate EOS emits zero outputs");
    auto frames=response.events;if(!stream)frames.push_back(response.body);size_t found=0;
    for(const auto& frame:frames) {
      if(frame=="[DONE]")continue;
      simdjson::dom::parser parser;simdjson::dom::element root,timing;
      test_require(!parser.parse(frame).get(root),"zero-output response JSON");
      if(root["timings"].get(timing))continue;
      ++found;uint64_t predicted=1;double rate=-1;
      test_require(!timing["predicted_n"].get(predicted)&&predicted==0&&
          !timing["predicted_per_second"].get(rate)&&rate==0,"immediate EOS has zero predicted tokens and decode rate");
      for(const auto key:{"prompt_ms","predicted_ms","prompt_per_second"}) {
        double value=0;test_require(!timing[key].get(value)&&std::isfinite(value)&&value>=0,"finite zero-output timings");
      }
    }
    test_require(found==1,"one timing result for zero-output reply");
    const auto text=metrics(api);
    test_require(metric(text,"zero_time_to_first_token_seconds_count")==0 &&
                 metric(text,"zero_inter_token_latency_seconds_count")==0,"no sample before the first output");
    ApiTestResponse history;
    api.handle({"GET","/requests","","","localhost",""},history);
    test_require(history.body.contains(R"("ttft_ms":null)"), "missing first token is not zero latency");
    test_require(metric(text,"zero_generation_tokens_total")==0&&metric(text,"zero_decode_tokens_per_second")==0&&
        metric(text,"zero_requests_running")==0&&metric(text,"zero_requests_waiting")==0,"zero-output metrics and idle state");
  }
}
}
int main(){analytics();interval_buckets();fixed_rates();expert_loads();api_accounting();std::cout<<"Server timing and accounting cases passed\n";}
