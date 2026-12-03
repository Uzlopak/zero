#include "model_graph_options.hpp"
#include "model_cli.hpp"
#include "model_runner.hpp"
#include "model_weights.hpp"
#include "source_identity.hpp"
#include "startup_trace.hpp"
#include "mermaid_oa_window.hpp"
#include "tokenizer.hpp"
#include <algorithm>

namespace zero {
Result<std::string> capture_startup_mermaid(const ModelGraphOptions& options) {
  ZERO_ASSIGN(oa,MermaidOaWindow::create());
  // The OA replay includes the same mapping/loading/initialization boundary as
  // StartupTrace. START acknowledgement precedes the trace clock, so collector
  // activation does not change the first, uninstrumented startup measurement.
  ZERO_CHECK(oa.signal('S'));
  StartupTrace trace;
  StartupScope startup("Model startup / ready for inference");
  StartupMetadata meta;
  meta.model=options.model;meta.revision=ZERO_SOURCE_REVISION;meta.working_tree=ZERO_SOURCE_TREE;
  ZERO_ASSIGN(file,GgufFile::open(options.model));
  meta.file_bytes=file.mapped_size();meta.tensors=file.tensor_count();
  ZERO_ASSIGN(config,ModelConfig::create(file));
  ZERO_ASSIGN(tokenizer,Tokenizer::create(file));
  meta.vocabulary=tokenizer.size();
  {
    StartupScope phase("Initialize chat template");
    ZERO_CHECK(model_cli_detail::InklingChat::create(file,tokenizer));
  }
  meta.context=std::min(config.context,config.window);
  meta.prefill_batch=options.expert_prefill?options.prefill_batch:INKLING_PREFILL_BATCH;
  meta.expert_prefill=options.expert_prefill;
  ZERO_ASSIGN(runner,ModelRunner::create(file,meta.context,ModelRunner::Speculation::disabled,
      INKLING_PREFILL_BATCH,ModelRunner::DraftRouting::top_two,uint32_t(tokenizer.size()),options.expert_prefill,
      std::nullopt,nullptr,INKLING_PREFILL_BATCH-1,options.prefill_batch));
  meta.device=runner.device_description();
  if (oa.active()) ZERO_CHECK(runner.synchronize());
  // Stop before serialization and RAII teardown; the measured boundary is the
  // same initialized runner that production inference will use. Weight preparation
  // may submit one-shot permutations; no inference dispatch is submitted here.
  startup.finish();
  ZERO_CHECK(oa.signal('E'));
  return trace.mermaid(meta);
}
}
