#include "mtp_graph_options.hpp"
#include "model_graph_capture.hpp"
#include "model_cli.hpp"
#include "model_weights.hpp"
#include "mtp_model.hpp"
#include "tokenizer.hpp"
#include "file_read.hpp"
#include "source_identity.hpp"
#include <algorithm>
#include <chrono>
#include <filesystem>
#include <fstream>
#include <iostream>

namespace zero {
namespace {
[[nodiscard]] Status capture(ModelRunner& runner,const ModelConfig& config,std::span<const uint32_t> prompt,
    uint32_t vocab,uint32_t rows,const MtpGraphOptions& options) {
  ZERO_ASSIGN(capacity,mtp_graph_capacity(rows));
  CaptureMetadata metadata;
  metadata.revision=ZERO_SOURCE_REVISION;metadata.working_tree=ZERO_SOURCE_TREE;
  metadata.device=runner.device_description();metadata.mode="decode";
  metadata.prompt_tokens=uint32_t(prompt.size());metadata.context_begin=uint32_t(prompt.size());
  metadata.context_end=uint32_t(prompt.size())+rows;metadata.warmup_samples=1;
  metadata.workload_id="mtp-target-active"+std::to_string(rows)+"-capacity"+std::to_string(capacity);
  metadata.hardware_reference="Arc 140T; hardware counters and sustainable bandwidth not measured in this capture";
  metadata.timing_scope="MTP target-only; active_rows="+std::to_string(rows)+" graph_capacity="+std::to_string(capacity)+
      "; fixed greedy proposals; ordinary8 prefill and M8 drafter/M1 Markov heads excluded; MTP context update included; "
      "acceptance and rollback excluded; no emitted-token throughput; cache counters unavailable";
  DispatchGraph graph;
  std::vector<GraphTimingSample> samples;
  std::vector<uint32_t> fixed_input;
  std::vector<float> fixed_logits;
  for (uint32_t round=0;round<options.samples+1;++round) {
    runner.enable_profile(false);runner.clear_profile();ZERO_CHECK(runner.reset());
    ZERO_CHECK(runner.prefill(prompt));
    const auto selected=runner.greedy_tokens(vocab);
    if (selected.empty() || selected.back()<0) return failure("capture prefill selected no pending token");
    std::vector<uint32_t> input{uint32_t(selected.back())};
    if (rows>1) {
      ZERO_ASSIGN(proposals,runner.mtp_draft(input.front()));
      if (proposals.size()<rows-1) return failure("capture drafter returned too few proposals");
      for (uint32_t i=0;i<rows-1;++i) input.push_back(uint32_t(proposals[i]));
    }
    if (fixed_input.empty()) {
      fixed_input=input;
      uint64_t hash=14695981039346656037ull;
      for (auto token:prompt) {hash^=token;hash*=1099511628211ull;}
      for (auto token:input) {hash^=token;hash*=1099511628211ull;}
      metadata.workload_id+=":"+std::to_string(hash);
    } else if (input!=fixed_input) return failure("capture target input changed across reset");
    runner.enable_profile();runner.clear_profile();
    const auto started=std::chrono::steady_clock::now();
    auto execution=rows==1?runner.forward(input.front()):runner.verify(input);
    const double wall=std::chrono::duration<double,std::milli>(std::chrono::steady_clock::now()-started).count();
    if (!execution) return std::unexpected(execution.error());
    if (runner.last_batch_width()!=capacity) return failure("actual verifier capacity differs from capture label");
    const auto logits=*execution;
    if (logits.size()<(rows-1)*runner.logits_stride()+vocab) return failure("capture logits are truncated");
    std::vector<float> visible;
    for (uint32_t row=0;row<rows;++row)
      visible.insert(visible.end(),logits.begin()+ptrdiff_t(row*runner.logits_stride()),
          logits.begin()+ptrdiff_t(row*runner.logits_stride()+vocab));
    if (fixed_logits.empty()) fixed_logits=std::move(visible);
    else if (visible!=fixed_logits) return failure("capture active visible logits changed across reset");
    if (!round) continue;
    const auto profile=runner.profile();
    // Zero completed tokens suppresses the generic wall_tok/s field: these
    // are tentative verification rows, not accepted/emitted model tokens.
    ZERO_ASSIGN(captured,capture_model_profile(profile,metadata.workload_id,wall,0));
    if (samples.empty()) {
      graph=std::move(captured.graph);
      for (const auto& submission:profile.submissions) metadata.active_batches.push_back(submission.active_tokens);
    } else {
      ZERO_ASSIGN(identity,graph_identity(graph));
      if (identity!=captured.sample.graph_id) return failure("capture graph changed across reset");
    }
    samples.push_back(std::move(captured.sample));
  }
  AnalyticsOptions analytics_options;
  analytics_options.threshold_provenance="display thresholds; compiler resource budget 64 GRFs; no fusion is performed by export";
  ZERO_ASSIGN(analytics,analyze_dispatches(graph,metadata,samples,analytics_options));
  std::vector<uint32_t> details;
  for (uint32_t i=0;i<graph.scopes.size();++i)
    if (graph.scopes[i].block==0 || (graph.scopes[i].block==int32_t(config.loop_start) && graph.scopes[i].pass==1))
      details.push_back(i);
  ZERO_ASSIGN(text,graph.mermaid(details,&analytics));
  const auto path=std::filesystem::path(options.output)/("mtp_m"+std::to_string(rows)+".mmd");
  std::ofstream output(path);
  if (!output) return failure("cannot open MTP graph output",ErrorCode::io);
  output<<"%% Actual target graph: active_rows="<<rows<<" capacity="<<capacity<<"; not a full adaptive-round profile.\n"<<text;
  output.close();if (!output) return failure("writing MTP graph failed",ErrorCode::io);
  std::cout<<"file="<<path<<" active_rows="<<rows<<" graph_capacity="<<capacity
      <<" gpu_ms="<<analytics.gpu_pass_us.mean/1000<<" wall_ms="<<analytics.wall_ms.mean
      <<" samples="<<options.samples<<" emitted_tok_s=unavailable\n";
  return {};
}
[[nodiscard]] Status run(const MtpGraphOptions& options) {
  std::ifstream source(options.prompt);ZERO_ASSIGN(text,read_text(source,options.prompt));
  ZERO_ASSIGN(file,GgufFile::open(options.model));ZERO_ASSIGN(config,ModelConfig::create(file));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));ZERO_ASSIGN(chat,model_cli_detail::InklingChat::create(file,tokenizer));
  ZERO_ASSIGN(encoded,chat.begin_answer(text));
  const std::vector<uint32_t> prompt(encoded.begin(),encoded.end());
  if (prompt.empty() || prompt.size()+8>std::min(config.context,config.window))
    return failure("MTP capture prompt exceeds one sliding-window context");
  ZERO_ASSIGN(draft,MtpModel::open(options.draft));
  ZERO_ASSIGN(runner,ModelRunner::create(file,uint32_t(prompt.size()+8),ModelRunner::Speculation::mtp,
      8,ModelRunner::DraftRouting::top_two,uint32_t(tokenizer.size()),false,{},&draft,7));
  std::error_code error;std::filesystem::create_directories(options.output,error);
  if (error) return failure("cannot create MTP graph directory: "+error.message(),ErrorCode::io);
  for (uint32_t rows:{1u,2u,4u,8u}) ZERO_CHECK(capture(runner,config,prompt,uint32_t(tokenizer.size()),rows,options));
  return {};
}
}
}
int main(int argc,char** argv) {
  std::vector<std::string_view> args;
  for (int i=1;i<argc;++i) args.emplace_back(argv[i]);
  const auto options=zero::parse_mtp_graph_options(args);
  if (!options) {std::cerr<<options.error().message<<'\n';return 2;}
  const auto status=zero::run(*options);
  if (!status) {std::cerr<<status.error().message<<'\n';return 1;}
}
