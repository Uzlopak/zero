#include "bench/agent_replay.hpp"
#include "serve/json.hpp"
#include <algorithm>
#include <format>
#include <iostream>
#include <map>

namespace zero::agent {
namespace {
template<class T> std::string array(const std::vector<T>& values) {
  std::string out="[";
  for(auto v:values) {if(out.size()>1) out+=',';out+=std::to_string(v);}
  return out+"]";
}
std::string range(std::vector<double> v) {
  if(v.empty()) return "null";
  std::ranges::sort(v);
  std::string out=std::format(R"({{"n":{},"min":{},"median":{},"max":{})",v.size(),v.front(),
      (v[(v.size()-1)/2]+v[v.size()/2])/2,v.back());
  if(v.size()>=100) out+=std::format(R"(,"p95":{})",v[(v.size()*95-1)/100]);
  if(v.size()>=500) out+=std::format(R"(,"p99":{})",v[(v.size()*99-1)/100]);
  return out+"}";
}
struct Agent {size_t completed=0;double service=0;};
}
Status report(const Trace& trace,const Rows& rows,Time start,bool diagnostics) {
  if(trace.size()!=rows.size() || rows.empty()) return failure("invalid replay report");
  std::map<std::string,Agent> agents;
  std::vector<double> ttft,queue,intervals;
  size_t generated=0,completed=0;
  Time last=start;
  for(size_t i=0;i<rows.size();++i) {
    const auto& r=rows[i];
    const auto& g=r.result;
    auto& agent=agents[trace[i].session];
    if(!r.cancelled && !r.rejected) {++agent.completed;++completed;}
    agent.service+=ms(r.arrival,r.end);
    generated+=g.completion_tokens;last=std::max(last,r.end);
    auto at=[&](Time point){return point==Time{}?"null":std::to_string(ms(start,point));};
    if(r.first!=Time{}) ttft.push_back(ms(r.arrival,r.first));
    if(r.acquired!=Time{}) queue.push_back(ms(r.ready,r.acquired));
    intervals.insert(intervals.end(),r.intervals.begin(),r.intervals.end());
    std::cout<<std::format(R"({{"kind":"turn","turn":{},"session_id":"{}","finish":"{}","arrival_ms":{},"ready_ms":{},"acquired_ms":{},"first_ms":{},"end_ms":{},"cached":{},"evaluated":{},"generated":{})",
        i,trace[i].session,r.finish,at(r.arrival),at(r.ready),at(r.acquired),at(r.first),at(r.end),
        g.cached_tokens,g.prompt_tokens-g.cached_tokens,g.completion_tokens);
    if(diagnostics && !r.rejected) {
      if(r.slot==SIZE_MAX) return failure("missing diagnostic lease");
      auto source=r.source;
      if(source=="none" && g.cached_tokens) source=r.visual?"vision":g.start==serve::Start::file?"file":"live";
      size_t parent_match=0;
      if(trace[i].parent) {
        const auto& parent=rows[*trace[i].parent];
        if(!parent.visual && !r.visual)
          parent_match=size_t(std::ranges::mismatch(r.input,parent.input).in1-r.input.begin());
      }
      const auto matched=std::max(r.matched,parent_match);
      auto miss=r.miss;
      if(miss.empty() && !g.cached_tokens) miss=matched?"missing_boundary":"no_match";
      const auto replayed=matched>g.cached_tokens?matched-g.cached_tokens:0;
      const auto discarded=r.previous-std::min({r.previous,r.matched,size_t(g.cached_tokens)});
      const auto prefill=r.first==Time{}?"null":std::to_string(ms(r.restored,r.first)-r.capture_ms);
      std::cout<<std::format(R"(,"park_attempts":{},"park_ms":{})",r.park_attempts,r.park_ms);
      std::cout<<std::format(R"(,"slot":{},"matched":{},"parent_match":{},"replayed":{},"discarded":{},"source":"{}","miss":"{}","restored_ms":{},"prepare_ms":{},"queue_ms":{},"lookup_ms":{},"apply_ms":{},"capture_ms":{},"prefill_ms":{},"restore_bytes":{},"ids":{},"inter_token_ms":{})",
          r.slot,r.matched,parent_match,replayed,discarded,source,miss,at(r.restored),ms(r.arrival,r.ready),
          ms(r.ready,r.acquired),r.lookup_ms,r.apply_ms,r.capture_ms,prefill,r.copied,array(r.ids),array(r.intervals));
      std::cout<<std::format(R"(,"message_start":{},"disk_staging_bytes":{})",r.message_start,r.disk_staging_bytes);
      std::cout<<std::format(R"(,"conversation_start":{})",r.conversation_start);
      if (r.disk_wait_ms) std::cout<<std::format(R"(,"disk_wait_ms":{})",r.disk_wait_ms);
      std::cout<<std::format(R"(,"matching_kv":{},"fork_at":{},"prefill_feeds":{},"recurrent_bytes":{},"slot_checkpoints":{})",
          r.matching_kv,r.fork_at,r.prefill_feeds,r.recurrent_bytes,g.checkpoints);
      std::cout<<std::format(R"(,"prefill_offer":{},"waited_for":{})",r.prefill_offer,r.waited_for);
      if(r.predicted_ms) std::cout<<std::format(R"(,"predicted_ms":{})",*r.predicted_ms);
      if(r.predicted_cached) std::cout<<std::format(R"(,"predicted_cached":{})",*r.predicted_cached);
      if(r.growth_error) return failure("could not forecast slot growth");
      if(r.growth) {
        const auto& growth=*r.growth;
        std::cout<<std::format(R"(,"growth":{{"committed":{},"shared_rows":{},"peak":{},"failures":{})",
            growth.committed,growth.shared_rows,growth.peak,growth.failures);
        std::cout<<std::format(R"(,"admitted":{},"renewals":{},"consumed":{},"unused":{})",
            growth.admitted,growth.renewals,growth.consumed,growth.unused);
        const auto window=[](const char* name,const GrowthTrace::Window& w) {
          std::cout<<std::format(R"(,"{}":{{"end":{},"predicted":{},"peak":{}}})",name,w.end,w.bytes,w.peak);
        };
        window("step",growth.step);
        window("window",growth.window);
        std::cout<<'}';
      }
      if(r.heap_bytes) std::cout<<std::format(R"(,"heap_bytes":{},"allocation_bytes":{},"maps":{})",
          r.heap_bytes,r.allocation_bytes,r.maps);
    }
    std::cout<<"}\n";
  }
  std::string slowest;double longest=-1;
  for(const auto& [id,a]:agents) {
    if(a.service>longest) {slowest=id;longest=a.service;}
    std::cout<<std::format(R"({{"kind":"agent","session_id":"{}","completed":{},"request_ms":{}}})",id,a.completed,a.service)<<'\n';
  }
  const auto elapsed=ms(start,last);
  std::cout<<std::format(R"({{"kind":"summary","workflow_ms":{},"completed":{},"generated":{},"tokens_s":{},"turns_s":{},"slowest_agent":"{}","ttft_ms":{},"queue_ms":{},"inter_token_ms":{}}})",
      elapsed,completed,generated,elapsed?1000.*double(generated)/elapsed:0,elapsed?1000.*double(completed)/elapsed:0,
      slowest,range(ttft),range(queue),range(intervals))<<'\n';
  return {};
}
}
