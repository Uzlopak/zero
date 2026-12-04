#include "file_read.hpp"
#include "model_graph_options.hpp"
#include "model_graph_capture.hpp"
#include "model_cli.hpp"
#include "model_weights.hpp"
#include "tokenizer.hpp"
#include "source_identity.hpp"
#include "mermaid_oa_window.hpp"
#include <algorithm>
#include <chrono>
#include <fstream>
#include <iostream>
#include <sstream>

namespace zero {
Result<std::string> capture_mermaid(const ModelGraphOptions& requested) {
  auto options=requested;
  ZERO_ASSIGN(oa,MermaidOaWindow::create());
  if (oa.active() && options.cache_counters)
    return failure("OA replay requires no Vulkan cache queries");
  // The internal replay uses one OA window; ordinary CLI statistics retain
  // their minimum of two timing samples and their original sample count.
  if (oa.active()) options.samples=1;
  std::string text = options.prompt;
  if (!options.prompt_file.empty()) {
    std::ifstream stream(options.prompt_file,std::ios::binary);
    if (!stream) return failure("cannot open prompt file",ErrorCode::io);
    ZERO_ASSIGN(contents,read_text(stream,"prompt file"));
    text = std::move(contents);
  }
  ZERO_ASSIGN(file,GgufFile::open(options.model));
  ZERO_ASSIGN(config,ModelConfig::create(file));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  ZERO_ASSIGN(chat,model_cli_detail::InklingChat::create(file,tokenizer));
  ZERO_ASSIGN(encoded,chat.begin_answer(text));
  const uint64_t needed = encoded.size()+(options.mode == "decode" ? 1u : 0u);
  if (encoded.empty() || needed > std::min(config.context,config.window))
    return failure("profile prompt exceeds one sliding-window context");
  const std::vector<uint32_t> tokens(encoded.begin(),encoded.end());
  ZERO_ASSIGN(runner,ModelRunner::create(file,uint32_t(needed),ModelRunner::Speculation::disabled,
      INKLING_PREFILL_BATCH,ModelRunner::DraftRouting::top_two,uint32_t(tokenizer.size()),options.expert_prefill,
      std::nullopt,nullptr,INKLING_PREFILL_BATCH-1,options.prefill_batch,options.cache_counters));
  CaptureMetadata metadata;
  metadata.revision = ZERO_SOURCE_REVISION; metadata.working_tree = ZERO_SOURCE_TREE;
  metadata.device = runner.device_description(); metadata.mode = options.mode;
  metadata.prompt_tokens = uint32_t(tokens.size()); metadata.warmup_samples = options.warmup;
  metadata.context_begin = options.mode == "decode" ? uint32_t(tokens.size()) : 0;
  metadata.context_end = uint32_t(needed);
  metadata.timing_scope = "instrumented "+options.mode+"; Inkling chat prompt; wall includes submission/readback; GPU pass spans ALL_COMMANDS timestamps; "+
      std::string(options.expert_prefill ? "expert-prefill" : "ordinary graph");
  uint64_t token_hash = 14695981039346656037ull;
  for (auto token : tokens) { token_hash ^= token; token_hash *= 1099511628211ull; }
  metadata.workload_id = options.mode+":"+std::to_string(token_hash);
  if (options.mode=="decode") {
    const auto prelude=options.expert_prefill?"packed"+std::to_string(options.prefill_batch):"ordinary8";
    metadata.workload_id+=":prefill="+prelude;
    metadata.timing_scope+="; prefill prelude="+prelude+" outside measurement";
  }
  DispatchGraph graph;
  std::vector<GraphTimingSample> samples,cache_samples;
  std::vector<float> expected_logits;
  std::optional<uint32_t> fixed_pending;
  const auto groups=runner.cache_counter_groups();
  // Timestamp samples finish first. Each compatible counter group then gets
  // independent resets and identical inputs, without mixing its overhead into
  // timing statistics or replaying recurrent state within a performance query.
  for (uint32_t phase=0;phase<=groups;++phase) {
    ZERO_CHECK(runner.set_cache_counter_group(phase ? std::optional(phase-1) : std::nullopt));
    const auto warmup=phase ? 0u : options.warmup;
    for (uint32_t round = 0; round < warmup+options.samples; ++round) {
      ZERO_CHECK(runner.reset()); runner.enable_profile(false); runner.clear_profile();
      uint32_t pending = 0;
      if (options.mode == "decode") {
        ZERO_CHECK(runner.prefill(tokens));
        const auto selected = runner.greedy_tokens(tokenizer.size());
        if (selected.empty() || selected.back() < 0) return failure("prefill selected no pending token");
        pending = uint32_t(selected.back());
        if (fixed_pending && *fixed_pending != pending) return failure("decode input changed between fixed-context samples");
        if (!fixed_pending) { fixed_pending = pending; metadata.workload_id += ":pending="+std::to_string(pending); }
      }
      // Warm the exact timestamp schedule, discard warmup profiles, then
      // reset state and replay identical context and shapes for each sample.
      runner.enable_profile(); runner.clear_profile();
      using Clock = std::chrono::steady_clock;
      const bool oa_sample=oa.active() && !phase && round==warmup;
      if (oa_sample) { ZERO_CHECK(runner.synchronize()); ZERO_CHECK(oa.signal('S')); }
      const auto start = Clock::now();
      auto execution=options.mode == "decode" ? runner.forward(pending) : runner.prefill(tokens);
      const double wall_ms = std::chrono::duration<double,std::milli>(Clock::now()-start).count();
      if (oa_sample) { ZERO_CHECK(runner.synchronize()); ZERO_CHECK(oa.signal('E')); }
      if (!execution) return std::unexpected(execution.error());
      auto logits=*std::move(execution);
      if (round < warmup) { runner.clear_profile(); continue; }
      if (expected_logits.empty()) expected_logits.assign(logits.begin(),logits.end());
      else if (!std::equal(logits.begin(),logits.end(),expected_logits.begin(),expected_logits.end()))
        return failure("fixed-workload profiling changed logits between samples",ErrorCode::validation);
      const auto profile = runner.profile();
      ZERO_ASSIGN(captured,capture_model_profile(profile,metadata.workload_id,wall_ms,
          options.mode == "decode" ? 1u : uint32_t(tokens.size())));
      if (samples.empty()) {
        graph = std::move(captured.graph);
        for (const auto& submission : profile.submissions) metadata.active_batches.push_back(submission.active_tokens);
      } else {
        ZERO_ASSIGN(identity,graph_identity(graph));
        if (captured.sample.graph_id != identity) return failure("profile graph or active shapes changed between samples");
      }
      if (phase) cache_samples.push_back(std::move(captured.sample));
      else samples.push_back(std::move(captured.sample));
      std::cerr << "Mermaid profile " << options.mode << " cache_group=" << phase << '/' << groups
          << " sample=" << round-warmup+1 << '/' << options.samples
          << " submissions=" << profile.submissions.size() << " dispatches=" << profile.entries.size() << '\n';
    }
  }
  ZERO_CHECK(runner.set_cache_counter_group({}));
  ZERO_ASSIGN(analytics,analyze_dispatches(graph,metadata,samples,options.analytics));
  if (options.cache_counters) ZERO_CHECK(attach_cache_profiles(analytics,graph,cache_samples,options.samples));
  std::vector<uint32_t> details;
  for (uint32_t s = 0; s < graph.scopes.size(); ++s)
    if ((graph.scopes[s].block == 0 || (graph.scopes[s].block == int32_t(config.loop_start) && graph.scopes[s].pass == 1)) &&
        (samples.empty() || std::ranges::any_of(graph.dispatches,[&](const auto& d){return d.scope == s && d.submission == 0;})))
      details.push_back(s);
  return graph.mermaid(details,&analytics);
}
}
