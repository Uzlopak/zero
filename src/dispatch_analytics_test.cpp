#include "dispatch_analytics.hpp"
#include "dispatch_analytics_mermaid.hpp"
#include "test_support.hpp"
#include "model_graph_capture.hpp"
#include "specialization_ids.hpp"
#include <cmath>
#include <limits>

namespace zero {
namespace {
DispatchGraph graph() {
  DispatchGraph g;
  g.scopes = {{"block A",0,-1,0},{"block B",1,-1,1}};
  g.dispatches = {{"first","repeated",0,20,{2,1,1},{{1,0,32,true}}},
                  {"last","repeated",1,20,{1,1,1},{{1,0,32,false},{2,1,32,false}}},
                  {"middle","other",0,20,{1,1,1},{{2,0,32,true}}}};
  RecordedCommand b; b.is_barrier = true;
  g.commands = {{false,0},b,b,{false,2},b,{false,1}};
  return g;
}
GraphTimingSample sample(const DispatchGraph& g, double a, double b, double c) {
  GraphTimingSample s;
  s.graph_id = test_value(graph_identity(g)); s.workload_id = "fixed";
  s.gpu_pass_us = {100}; s.wall_ms = 0.2; s.completed_tokens = 1;
  s.timestamp_resolution_us = 0.01;
  // Vector order differs from registration order and from replay order.
  s.entries = {{1,0,80,c},{0,0,0,a},{2,0,50,b}};
  return s;
}
void require_near(double actual, double expected) {
  test_require(std::abs(actual-expected) < 1e-8,"incorrect analytic aggregate");
}
void heat() {
  auto g=graph(); CaptureMetadata m; m.mode="decode";m.workload_id="fixed";
  auto s=sample(g,35,145,230);s.gpu_pass_us={10000};
  s.entries[0].start_us=250;s.entries[2].start_us=100;
  auto a=test_value(analyze_dispatches(g,m,std::span(&s,1)));
  const auto text=test_value(g.mermaid(std::array{0u,1u},&a));
  for(auto expected:{"dispatch hot=0.850 warm=0.350","block hot=2.300 warm=1.800",
                     "class v0_d0 timeWarm","class s0 timeWarm","class s1 timeHot",
                     "class logical0 timeWarm","class logical1 timeHot"})
    test_require(text.find(expected)!=text.npos,std::string("decode heat policy missing: ")+expected);
  std::ostringstream cool;
  TimingRow r; r.pct_gpu=0.349;
  timing_color(cool,"tail",r,a.heat.dispatch);
  test_require(cool.str().find("timeCool")!=std::string::npos,"decode cool threshold lost");
  m.mode="prefill";
  auto p=test_value(analyze_dispatches(g,m,std::span(&s,1)));
  const auto prefill=test_value(g.mermaid(std::array{0u},&p));
  test_require(prefill.find("dispatch hot=10.000 warm=2.000")!=prefill.npos &&
      prefill.find("class v0_d0 timeCool")!=prefill.npos,"prefill threshold policy changed");
  AnalyticsOptions o;o.hot_pct=4;o.warm_pct=1;o.block_hot_pct=5;o.block_warm_pct=2;
  auto override=test_value(analyze_dispatches(g,m,std::span(&s,1),o));
  require_near(override.heat.dispatch.hot_pct,4);require_near(override.heat.block.hot_pct,5);
  o.block_hot_pct=1;
  test_require(!analyze_dispatches(g,m,std::span(&s,1),o),"invalid block thresholds accepted");
}
void gap_recording_order() {
  DispatchGraph g;g.scopes={{"gap recording order"}};
  for(uint32_t id=0;id<6;++id)
    g.dispatches.push_back({"dispatch "+std::to_string(id),"copy",0,20,{1,1,1},{}});
  for(auto id:{0u,3u,2u})g.dispatches[id].submission=1;
  RecordedCommand barrier;barrier.is_barrier=true;
  // Leading/trailing barriers do not belong to an adjacent pair. The last
  // barrier strictly between two same-submission dispatches owns their gap.
  g.commands={barrier,{false,4},{false,1},barrier,barrier,{false,5},barrier,
              {false,0},{false,3},barrier,barrier,{false,2},barrier};
  GraphTimingSample s;s.graph_id=test_value(graph_identity(g));s.workload_id="gap-order";
  s.gpu_pass_us={40,50};s.wall_ms=0.2;s.completed_tokens=1;s.timestamp_resolution_us=0.01;
  s.entries={{2,1,30,6},{1,0,7,3},{0,1,10,5},{5,0,15,2},{3,1,19,4},{4,0,0,4}};
  CaptureMetadata metadata;metadata.workload_id=s.workload_id;
  const auto a=test_value(analyze_dispatches(g,metadata,std::span(&s,1)));
  test_require(a.gaps.size()==4,"direct pairs omitted or submission boundary invented a gap");
  const std::array<std::array<uint32_t,3>,4> expected{{
      {4,1,DispatchGraph::no_barrier},{1,5,4},{0,3,DispatchGraph::no_barrier},{3,2,10}}};
  const std::array<double,4> positive{3,5,4,7};
  for(size_t i=0;i<expected.size();++i) {
    const auto& gap=a.gaps[i];
    test_require(gap.producer==expected[i][0] && gap.consumer==expected[i][1] &&
        gap.barrier_command==expected[i][2],"gap was assigned by registration, stale barrier or wrong command position");
    require_near(gap.us.mean,positive[i]);
    test_require(gap.us.samples==1,"one dispatch pair produced multiple observations");
  }
  require_near(a.positive_gaps_us.mean,19);
  require_near(a.overlap_us.mean,0);
}
void check() {
  auto g = graph(); CaptureMetadata metadata; metadata.workload_id = "fixed";
  const std::array details{0u,1u};
  auto disabled = test_value(analyze_dispatches(g,metadata,{}));
  const auto plain = test_value(g.mermaid(details,&disabled));
  test_require(plain.find("pct_gpu") == plain.npos && plain.find("dispatch_us") == plain.npos,
               "disabled profiling fabricated timing");
  std::array samples{sample(g,10,30,5),sample(g,40,5,10),sample(g,20,10,15)};
  samples[0].entries[1].traffic = ModeledTraffic{10000,10000,"exact test tensor accesses"};
  samples[1].entries[1].traffic = samples[2].entries[1].traffic = samples[0].entries[1].traffic;
  auto a = test_value(analyze_dispatches(g,metadata,samples));
  require_near(a.dispatches[0].timing.us.mean,70.0/3);
  require_near(a.dispatches[0].timing.us.median,20);
  require_near(a.dispatches[0].timing.us.p95,40);
  require_near(a.scopes[0].us.median,40); // median of (40,45,30), not sum of medians (30).
  require_near(a.shaders.find("repeated")->second.us.median,35);
  require_near(*a.dispatches[0].timing.pct_gpu,100.0*70/300);
  require_near(a.dispatch_sum_us.median,45);
  require_near(*a.wall_tokens_per_second,5000);
  test_require(a.shaders.find("repeated")->second.invocations == 6,"lost repeated invocations");
  test_require(a.gaps.size() == 2 && a.gaps[0].barrier_command == 2,"gap duplicated across barriers");
  const auto text = test_value(g.mermaid(details,&a));
  const auto first_top=text.find("top0[");
  test_require(first_top!=text.npos,"top consumer missing");
  const auto end_top=text.find("]",first_top);
  test_require(end_top!=text.npos,"top consumer label is unterminated");
  const auto top=text.substr(first_top,end_top-first_top);
  test_require(top.find("modeled_bytes_read=10000")!=top.npos &&
      top.find("not DRAM counter")!=top.npos,"top consumers hide available traffic models");
  for (const auto* field : {"s0[", "v0_d0[", "v0_b2", "no_fusion[", " -->|", " -.-> ",
                           "top_consumers", "shader_totals", "dispatch_us", "pct_gpu", "modeled_effective_gbs"})
    test_require(text.find(field) != text.npos,std::string("analytics lost output contract: ")+field);
  auto fusion = g;
  fusion.commands.erase(fusion.commands.begin()+1);
  fusion.dispatches[2].buffers.push_back({1,1,32,false});
  test_require(test_value(fusion.mermaid(details)).find("f0[") != text.npos,"fusion ID changed");
  auto resources = g;
  resources.dispatches[0].workgroup = {128,1,1}; resources.dispatches[0].subgroup = 8;
  resources.dispatches[0].grfs = 65; resources.dispatches[0].spills = 1;
  resources.dispatches[0].fills = 2; resources.dispatches[0].slm_bytes = 0;
  const auto resource_text = test_value(resources.mermaid(details));
  for (const auto* expected : {"wg=(128,1,1)","subgroup=8 (compiler)","SLM_bytes=0", "spills=1", "budget exceeded"})
    test_require(resource_text.find(expected) != text.npos,"resource diagnostics missing");
  resources.dispatches[0].shader="inkling_moe_gate";
  resources.dispatches[0].specialization={64,2304,1152,128,uint32_t(INKLING_MOE_Q8_FORMAT)};
  test_require(test_value(resources.mermaid(details)).find("expert_weights=Q8_0")!=std::string::npos,
               "profile hides Q8 experts behind a generic direct shader name");
  test_require(text.find("memBound") == text.npos && text.find("latencyBound") == text.npos,
               "unsupported bottleneck diagnosis");
  auto bad = samples;
  bad[0].entries.pop_back(); test_require(!analyze_dispatches(g,metadata,bad),"partial sample accepted");
  bad = samples; ++bad[0].graph_id; test_require(!analyze_dispatches(g,metadata,bad),"wrong graph accepted");
  bad = samples; bad[0].workload_id = "different";
  test_require(!analyze_dispatches(g,metadata,bad),"wrong workload accepted");
  bad = samples; bad[0].entries[0].dispatch = 0;
  test_require(!analyze_dispatches(g,metadata,bad),"duplicate dispatch accepted");
  for (double invalid : {-1.0,std::numeric_limits<double>::infinity(),std::numeric_limits<double>::quiet_NaN()}) {
    bad = samples; bad[0].entries[0].dispatch_us = invalid;
    test_require(!analyze_dispatches(g,metadata,bad),"invalid interval accepted");
  }
  auto zero = sample(g,0,0,0); zero.gpu_pass_us = {0};
  for (auto& e : zero.entries) e.start_us = 0;
  auto z = test_value(analyze_dispatches(g,metadata,std::span(&zero,1)));
  test_require(!z.dispatches[0].timing.pct_gpu && !z.dispatches[0].modeled_effective_gbs,
               "zero pass produced a ratio");
  auto tiny = samples;
  tiny[0].entries[1].dispatch_us = tiny[0].timestamp_resolution_us;
  auto t = test_value(analyze_dispatches(g,metadata,tiny));
  test_require(!t.dispatches[0].modeled_effective_gbs,"sub-tick interval produced modeled bandwidth");
  auto missing = samples; missing[1].entries[1].traffic.reset();
  auto m = test_value(analyze_dispatches(g,metadata,missing));
  test_require(!m.dispatches[0].traffic && !m.dispatches[0].modeled_effective_gbs,"partial traffic model produced bandwidth");
  auto overlap = sample(g,60,40,10);
  overlap.entries[0].start_us = 70;
  auto o = test_value(analyze_dispatches(g,metadata,std::span(&overlap,1)));
  require_near(o.overlap_us.mean,20); require_near(o.positive_gaps_us.mean,0);
  require_near(o.dispatch_sum_us.mean,110);
  AnalyticsOptions invalid; invalid.warm_pct = 20; invalid.hot_pct = 10;
  test_require(!analyze_dispatches(g,metadata,samples,invalid),"invalid thresholds accepted");
  auto changed = g; changed.dispatches[0].grid[0]++;
  test_require(test_value(graph_identity(changed)) != samples[0].graph_id,"geometry absent from identity");
  ModelProfile profile;
  profile.entries = {{"first",0.01,0,0,0},{"middle",0.02,0,0.02,2},{"last",0.01,0,0.06,1}};
  profile.total_ms = 0.1;
  profile.submissions.push_back({std::make_shared<const DispatchGraph>(g),0,3,0.1,0.01,8,0,true,false});
  auto captured = test_value(capture_model_profile(profile,"fixed",0.2,8));
  test_require(captured.sample.entries[1].dispatch == 2,"capture joined by vector position");
  const auto entries = profile.entries;
  profile.entries.insert(profile.entries.end(),entries.begin(),entries.end());
  profile.submissions.push_back({std::make_shared<const DispatchGraph>(g),3,3,0.1,0.01,2,8,true,false});
  profile.total_ms = 0.2;
  auto multi = test_value(capture_model_profile(profile,"fixed",0.4,10));
  test_require(multi.graph.dispatches.size() == 6 && multi.sample.gpu_pass_us.size() == 2,
               "multi-chunk capture omitted a submission");
  auto combined = test_value(analyze_dispatches(multi.graph,metadata,std::span(&multi.sample,1)));
  test_require(combined.gaps.size() == 4,"invented a gap across uncalibrated submissions");
  profile.submissions[1].first_entry = 2;
  test_require(!capture_model_profile(profile,"fixed",0.4,10),"overlapping capture slices accepted");
}
}
}
int main() { zero::check(); zero::heat(); zero::gap_recording_order(); }
