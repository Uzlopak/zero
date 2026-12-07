// Mermaid views of Qwen3.5 through Zero's graph analytics: static, startup,
// decode and prefill, with the same captures as the Inkling export.
#include "cli.hpp"
#include "file_read.hpp"
#include "mermaid_oa_window.hpp"
#include "model_graph_capture.hpp"
#include "qwen35_graph_options.hpp"
#include "qwen35_gpu.hpp"
#include "qwen35_prompt.hpp"
#include "source_identity.hpp"
#include "startup_trace.hpp"

#include <algorithm>
#include <chrono>
#include <fstream>
#include <iostream>

namespace {
using namespace zero;

// Detail the first recurrent and first attention block of the first submission.
Result<std::string> render(const DispatchGraph& graph, const Qwen35Config& config, const GraphAnalytics& analytics) {
  std::vector<uint32_t> details;
  for (bool kind:{true,false}) {
    const auto block=std::ranges::find(config.recurrent,kind)-config.recurrent.begin();
    for (uint32_t s=0;s<graph.scopes.size();++s)
      if (graph.scopes[s].block==int32_t(block) &&
          std::ranges::any_of(graph.dispatches,[&](const auto& d){ return d.scope==s && d.submission==0; }))
        details.push_back(s);
  }
  return graph.mermaid(details,&analytics);
}

Result<std::string> startup(const Qwen35GraphOptions& o) {
  ZERO_ASSIGN(oa,MermaidOaWindow::create());
  ZERO_CHECK(oa.signal('S'));
  StartupTrace trace;
  StartupScope scope("Model startup / ready for inference");
  StartupMetadata meta;
  meta.model=o.model; meta.revision=ZERO_SOURCE_REVISION; meta.working_tree=ZERO_SOURCE_TREE;
  ZERO_ASSIGN(file,GgufFile::open(o.model));
  meta.file_bytes=file.mapped_size(); meta.tensors=file.tensor_count();
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  meta.vocabulary=tokenizer.size();
  Qwen35Options options;
  options.int8=!o.exact;
  meta.context=4096; meta.prefill_batch=options.prefill_width;
  ZERO_ASSIGN(model,Qwen35Gpu::create(file,meta.context,options));
  meta.device=model->device_description();
  scope.finish();
  ZERO_CHECK(oa.signal('E'));
  return trace.mermaid(meta);
}

Result<std::string> capture(const Qwen35GraphOptions& o) {
  ZERO_ASSIGN(oa,MermaidOaWindow::create());
  if (oa.active() && o.cache_counters) return failure("OA replay requires no Vulkan cache queries");
  const uint32_t rounds=oa.active()?1u:o.samples;
  std::string text=o.prompt;
  if (!o.prompt_file.empty()) {
    std::ifstream stream(o.prompt_file,std::ios::binary);
    if (!stream) return failure("cannot open prompt file",ErrorCode::io);
    ZERO_ASSIGN(contents,read_text(stream,"prompt file"));
    text=std::move(contents);
  }
  ZERO_ASSIGN(file,GgufFile::open(o.model));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(tokens,qwen35_prompt(tokenizer,text));
  const bool decode=o.mode=="decode", drafting=o.mode=="draft";
  Qwen35Options options;
  options.int8=!o.exact; options.cache_counters=o.cache_counters;
  options.draft=drafting?3:0;
  options.select=true;  // the pending token is selected on the GPU
  ZERO_ASSIGN(model,Qwen35Gpu::create(file,uint32_t(tokens.size())+(drafting?8:1),options));

  CaptureMetadata metadata;
  metadata.revision=ZERO_SOURCE_REVISION; metadata.working_tree=ZERO_SOURCE_TREE;
  metadata.device=model->device_description();
  metadata.mode=o.mode.empty()?"decode (static)":o.mode;
  const std::string kind=o.exact?"FP32 prompt projections":"int8 prompt projections";
  DispatchGraph graph;
  if (o.mode.empty()) {
    ZERO_ASSIGN(recorded,model->recorded_graph());
    graph=*recorded;
    metadata.active_batches={1};
    metadata.timing_scope="recorded decode graph; no measurements";
    ZERO_ASSIGN(analytics,analyze_dispatches(graph,metadata,{}));
    return render(graph,model->config(),analytics);
  }
  metadata.prompt_tokens=uint32_t(tokens.size()); metadata.warmup_samples=o.warmup;
  metadata.context_begin=decode||drafting?uint32_t(tokens.size()):0;
  metadata.context_end=uint32_t(tokens.size())+(decode?1u:drafting?4u:0u);
  metadata.timing_scope="instrumented "+o.mode+"; Qwen3.5 ChatML prompt; "+kind+
      "; wall includes submission/readback; GPU pass spans ALL_COMMANDS timestamps";
  uint64_t hash=14695981039346656037ull;
  for (auto token:tokens) { hash^=token; hash*=1099511628211ull; }
  metadata.workload_id=o.mode+(o.exact?"-exact:":":")+std::to_string(hash);

  std::vector<GraphTimingSample> samples,cache_samples;
  std::vector<float> expected;
  const uint32_t groups=o.cache_counters?model->cache_counter_groups():0;
  if (o.cache_counters && !groups) return failure("device exposes no byte counters",ErrorCode::unsupported);
  // Timestamp samples first; each counter group then replays identical inputs.
  for (uint32_t phase=0;phase<=groups;++phase) {
    ZERO_CHECK(model->set_cache_counter_group(phase?std::optional(phase-1):std::nullopt));
    const uint32_t warmup=phase?0u:o.warmup;
    for (uint32_t round=0;round<warmup+rounds;++round) {
      model->reset(); model->enable_profile(false); model->clear_profile();
      uint32_t pending=0;
      if (decode || drafting) {
        ZERO_CHECK(model->prefill(tokens));
        ZERO_ASSIGN(selected,model->selected());
        pending=uint32_t(selected);
      }
      model->enable_profile(true);
      const bool oa_sample=oa.active() && !phase && round==warmup;
      if (oa_sample) ZERO_CHECK(oa.signal('S'));
      const auto begin=std::chrono::steady_clock::now();
      // A drafting sample is one step: propose, check, commit and refresh the draft cache.
      std::vector<uint32_t> emitted;
      std::vector<float> logits;
      if (drafting) {
        ZERO_ASSIGN(out,model->speculate(pending));
        emitted=std::move(out);
      } else {
        ZERO_ASSIGN(out,decode?model->forward(pending):model->prefill(tokens));
        logits.assign(out.begin(),out.end());
      }
      const double wall=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-begin).count();
      if (oa_sample) ZERO_CHECK(oa.signal('E'));
      if (round<warmup) continue;
      if (drafting) logits.assign(emitted.begin(),emitted.end());
      if (expected.empty()) expected=logits;
      else if (logits!=expected)
        return failure("fixed-workload profiling changed results between samples",ErrorCode::validation);
      const auto& profile=model->profile();
      ZERO_ASSIGN(captured,capture_model_profile(profile,metadata.workload_id,wall,
          drafting?uint32_t(emitted.size()):decode?1u:uint32_t(tokens.size())));
      if (samples.empty()) {
        graph=std::move(captured.graph);
        for (const auto& s:profile.submissions) metadata.active_batches.push_back(s.active_tokens);
      } else {
        ZERO_ASSIGN(identity,graph_identity(graph));
        if (captured.sample.graph_id!=identity) return failure("profile graph changed between samples");
      }
      (phase?cache_samples:samples).push_back(std::move(captured.sample));
      std::cerr<<"qwen35 "<<o.mode<<" cache_group="<<phase<<'/'<<groups<<" sample="<<round-warmup+1<<'/'<<rounds
          <<" submissions="<<profile.submissions.size()<<'\n';
    }
  }
  ZERO_CHECK(model->set_cache_counter_group({}));
  ZERO_ASSIGN(analytics,analyze_dispatches(graph,metadata,samples));
  if (o.cache_counters) ZERO_CHECK(attach_cache_profiles(analytics,graph,cache_samples,rounds));
  return render(graph,model->config(),analytics);
}

Status run(int argc, char** argv) {
  ZERO_ASSIGN(options,parse_qwen35_graph_options(argc,argv));
  ZERO_ASSIGN(text,options.mode=="startup"?startup(options):capture(options));
  std::ofstream out(options.output,std::ios::binary);
  if (!(out<<text) || !out.flush()) return failure("cannot write output",ErrorCode::io);
  return {};
}
}

int main(int argc, char** argv) {
  zero::CliArguments arguments(argc,argv);
  const auto status=run(argc,arguments.argv());
  if (!status) { std::cerr<<"qwen35_graph: "<<status.error().message<<'\n'; return 1; }
  return 0;
}
