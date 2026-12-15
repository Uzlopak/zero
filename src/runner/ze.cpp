// Creation, the memory check and per-token execution of the Level Zero Qwen4.
#include "runner/ze.hpp"
#include "model/ple_hash.hpp"
#include "core/memory.hpp"
#include "model/tensors.hpp"
#include "dflash2/model.hpp"
#include "core/loading_progress.hpp"
#include "cli/model_sampler.hpp"
#include "runner/shared.hpp"

#include <algorithm>
#include <bit>
#include <charconv>
#include <cstring>
#include <fstream>

namespace zero {
namespace {
// Weights of the layers to load plus room for state and activations. The driver
// pins device memory and there may be no swap, so running out kills processes.
// Returns the bytes of weights that will be read. With `draft`, the MTP block after the layers too; `extra`:
// device memory made at load besides the weights (the draft screen, the caches).
[[nodiscard]] Result<uint64_t> fits(const GgufFile& file, uint32_t layers, bool head, bool draft, uint64_t extra) {
  constexpr uint64_t headroom=uint64_t(3)<<29;  // state, activations and slack
  uint64_t need=headroom+extra;
  for (const auto& t:file.tensors()) {
    if (t.name.starts_with("blk.")) {
      uint32_t layer=0;
      std::from_chars(t.name.data()+4,t.name.data()+t.name.size(),layer);
      // The MTP block follows the trunk's layers.
      if (layer>layers || (layer==layers && !draft)) continue;
    } else if (!head && t.name!="token_embd.weight") continue;
    need+=t.byte_size;
  }
  ZERO_ASSIGN(free,available_memory());
  if (free>=need) return need-headroom-extra;
  const auto gib=[](uint64_t bytes) { return std::to_string(bytes>>30)+"."+std::to_string((bytes>>20)%1024*10/1024); };
  return failure("Qwen4 needs about "+gib(need)+" GiB of free memory and "+gib(free)+
      " GiB is available; close other programs",ErrorCode::unsupported);
}
}

Qwen4Ze::Qwen4Ze(const GgufFile& file, const Qwen4Engram& engram, Qwen4Config config, const Qwen4ZeOptions& options)
    : file_(file), engram_(engram), c_(std::move(config)), options_(options), checkpoints_(options.checkpoints) {}

Result<std::unique_ptr<Qwen4Ze>> Qwen4Ze::create(const GgufFile& file, const Qwen4Engram& engram,
    const std::string& directory, const Qwen4ZeOptions& requested) {
  Qwen4ZeOptions options=requested;
  if (!options.dflash2.empty()) {   // the drafter names the layers whose taps it reads
    Dflash2Config drafter;
    ZERO_CHECK(dflash2_read_config(options.dflash2+"/config.json",drafter));
    options.taps=drafter.targets;
    if (options.draft) return failure("Qwen4: the MTP block and the DFlash 2 drafter are exclusive");
  }
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_CHECK(qwen4_check_tensors(file,config));
  // The kernels' lane mappings assume these shapes.
  if (config.state_size!=128 || config.head_dim!=256 || config.conv_taps!=4 || config.hidden%256 ||
      config.heads!=8*config.kv_heads || config.expert_width%256 || config.hc_rank%256)
    return failure("Qwen4 geometry is not supported by the Level Zero kernels",ErrorCode::unsupported);
  // Sparse attention's kernels assume this indexer; a check may keep fewer positions than the model does.
  if (config.indexer_heads!=qwen4_qsa_heads || config.indexer_dim!=qwen4_qsa_width || config.pool!=qwen4_qsa_block ||
      !config.indexer_top_k)
    return failure("Qwen4 indexer geometry is not supported by the Level Zero kernels",ErrorCode::unsupported);
  if (options.qsa) {
    if (options.qsa%config.pool) return failure("Qwen4: sparse attention keeps whole blocks of 4 positions");
    config.indexer_top_k=options.qsa;
  }
  auto model=std::unique_ptr<Qwen4Ze>(new Qwen4Ze(file,engram,std::move(config),options));
  model->positions_=std::min(options.positions?options.positions:default_positions,model->c_.context);
  model->layers_=options.layers?options.layers:model->c_.layers;
  if (model->layers_>model->c_.layers) return failure("Qwen4: too many layers requested");
  if ((options.draft || !options.dflash2.empty() || options.ngram) && model->layers_!=model->c_.layers)
    return failure("Qwen4: drafting needs every layer");
  const uint64_t screen=options.draft && options.screen?Qwen4ZeScreen::device_bytes(model->c_.vocab,model->c_.hidden):0;
  // Per position and attention layer: its key and value, its raw indexer key, a quarter of a pooled key.
  uint64_t attention=options.draft;
  for (uint32_t i=0;i<model->layers_;++i) attention+=!model->c_.recurrent[i];
  const uint64_t cache=attention*model->positions_*
      (2*uint64_t(model->c_.kv_heads)*qwen4_kv_row_bytes(options.nvfp4_kv)+qwen4_qsa_width*4+
       qwen4_qsa_width*qwen4_qsa_pooled_bytes(options.nvfp4_kv)/qwen4_qsa_block);
  ZERO_ASSIGN(bytes,fits(file,model->layers_,model->layers_==model->c_.layers,options.draft,screen+(options.paged_state?0:cache)));
  LoadingProgress::begin(bytes);
  if (options.trace) model->residuals_.resize(model->layers_);
  ZERO_CHECK(model->initialize(directory));
  model->keep_checkpoints_in_host_memory();
  LoadingProgress::ready();
  return model;
}

Result<ZeBatch*> Qwen4Ze::batch(uint32_t capacity) {
  ZERO_ASSIGN(made,ZeBatch::create(*context_,capacity));
  trunk_.push_back(std::move(made));
  return &trunk_.back();
}

void Qwen4Ze::reset() {
  // A new sequence writes its rows from the start.
  if (const Status kept=rewind(0);!kept) failed_=true;
  clear_sequence();
}

void Qwen4Ze::clear_sequence() {
  bool cleared=true;
  for (const ZeBuffer* buffer:recurrent_)
    cleared=bool(context_->fill_zero(buffer->mapped(),buffer->size())) && cleared;
  tokens_.clear();
  selected_=false;
  draft_position_=0;
  drafted_=false;
  if (dflash_) dflash_->reset();
  threshold_.reset();
  failed_=!cleared;
}

Status Qwen4Ze::set_sampling(double temperature, double top_p, uint64_t seed) {
  if (temperature!=0) {
    const auto checked=sample_params(temperature,top_p,0.0);
    if (!checked) return std::unexpected(checked.error());
  }
  temperature_=temperature;
  top_p_=top_p;
  rng_.seed(seed);
  draft_rng_.seed(seed^0x9e3779b97f4a7c15ull);
  pending_draws_.clear();
  return {};
}

double Qwen4Ze::draw() {
  if (!pending_draws_.empty()) {
    const double kept=pending_draws_.front();
    pending_draws_.pop_front();
    return kept;
  }
  return double(rng_()>>11)*0x1.0p-53;
}

Status Qwen4Ze::submit(ZeBatch& batch) {
  ZERO_CHECK(batch.run(profiling_));
  return collect(batch);
}

Status Qwen4Ze::collect(const ZeBatch& batch, const std::string& prefix) {
  if (!profiling_) return {};
  ZERO_ASSIGN(times,batch.timings());
  double busy=0;
  for (size_t i=0;i<times.dispatch_ms.size();++i) {
    ZeCost& cost=profile_[prefix+batch.name(i)];
    cost.ms+=times.dispatch_ms[i];
    cost.weight_bytes+=times.dispatch_weight_bytes[i];
    busy+=times.dispatch_ms[i];
  }
  // The rest of the batch's span: the GPU between dispatches (barriers, launches, the host-held wait).
  profile_[prefix+"(between dispatches)"].ms+=times.total_ms-busy;
  return {};
}

Status Qwen4Ze::step(uint32_t token, bool last) {
  // The trunk's embedding replaces the residual the block reads.
  ZERO_CHECK(follow(token,tokens_.size()));
  tokens_.push_back(token);
  const uint32_t position=uint32_t(tokens_.size()-1);
  *ids_.data<uint32_t>()=token;
  const uint32_t values[4]{position,1,std::bit_cast<uint32_t>(c_.epsilon),std::bit_cast<uint32_t>(c_.rope_base)};
  std::memcpy(step_.mapped(),values,sizeof values);
  ZERO_CHECK(qwen4_qsa_open(*dense_gate_,*sparse_gate_,position,qsa_blocks()));
  std::vector<uint32_t> rows;
  ZERO_CHECK(qwen4_ple_rows(c_.ple,tokens_,position,rows));
  if(decode_head_gate_) {
    if(last)ZERO_CHECK(decode_head_gate_->open());else ZERO_CHECK(decode_head_gate_->close());
  }
  if (options_.trace) {
    ZERO_CHECK(engram_.read(rows,{rows_.data<uint8_t>(),rows_.size()}));
    for (size_t b=0;b<trunk_.size();++b) {
      ZERO_CHECK(submit(trunk_[b]));
      if (b) ZERO_CHECK(keep_residual(uint32_t(b-1)));
    }
  } else {
    // Start I/O before queue submission, overlapping both its CPU setup and the layers before PLE.
    // Always drain the borrowed spans; an I/O failure still releases and finishes a submitted GPU batch.
    ZeBatch& trunk=trunk_.front();
    ZERO_CHECK(engram_reader_->start(rows,{rows_.data<uint8_t>(),rows_.size()}));
    const Status launched=trunk.start(profiling_);
    const Status read=engram_reader_->finish();
    ZERO_CHECK(launched);
    ZERO_CHECK(trunk.release());
    ZERO_CHECK(trunk.finish());
    ZERO_CHECK(read);
    ZERO_CHECK(collect(trunk));
  }
  if(!last)return {};
  return decode_head_gate_?select_logits():select();
}

Status Qwen4Ze::select() {
  if (!tail_) return {};
  ZERO_CHECK(submit(*tail_));
  return select_logits();
}

Status Qwen4Ze::select_logits() {
  if(!tail_)return {};
  if(grammar_select_ && grammar_ && grammar_->enabled())return select_constrained();
  speculated_=false;
  sampled_=temperature_>0;
  if (sampled_) {
    ZERO_ASSIGN(params,sample_params(temperature_,top_p_,draw()));
    *params_.data<SampleParams>()=params;
    // Match the FP32 top-p that the kernel sees, including values rounding to one.
    ZERO_CHECK(submit(params.top_p==1.f?*sample_categorical_:*sample_nucleus_));
  }
  selected_=true;
  return {};
}

Status Qwen4Ze::chunk(Qwen4ZePrefill& graph, std::span<const uint32_t> tokens) {
  const uint32_t start=uint32_t(tokens_.size());
  ZERO_CHECK(follow(tokens[0],start));
  std::vector<uint32_t> rows;
  for (uint32_t t=0;t<tokens.size();++t) {
    tokens_.push_back(tokens[t]);
    rows.clear();
    ZERO_CHECK(qwen4_ple_rows(c_.ple,tokens_,start+t,rows));
    ZERO_CHECK(engram_.read(rows,graph.rows(t)));
  }
  ZERO_CHECK(graph.run(tokens,start,profiling_?&profile_:nullptr));
  if (!draft_block_) return {};
  // The block follows the chunk: token t + 1 with the residual after token t, then the last residual stays
  // for the next token's turn.
  const size_t bytes=size_t(c_.hidden)*c_.hc_count*4;
  uint32_t first=0;
  if(!draft_prefill_.empty()) {
    const auto index=std::ranges::find_if(chunks_,[&](const auto& candidate){return candidate.get()==&graph;});
    if(index==chunks_.end()) return failure("Qwen4: unknown MTP prefill chunk",ErrorCode::internal);
    const size_t at=size_t(index-chunks_.begin());
    if(at>=draft_prefill_.size()) return failure("Qwen4: missing MTP prefill graph",ErrorCode::internal);
    ZERO_CHECK(draft_prefill_[at]->run(tokens,start,profiling_?&profile_:nullptr));
    draft_position_+=uint32_t(tokens.size())-2;
    first=uint32_t(tokens.size())-2;
  }
  // The interior only builds caches. Keep the final full block so its residual and the shared scratch
  // match scalar follow(), including checkpoints and the first chained draft after this prompt.
  for (uint32_t t=first;t+1<tokens.size();++t) {
    ZERO_CHECK(context_->copy(s_->residual->mapped(),graph.residual(t),bytes));
    ZERO_CHECK(follow(tokens[t+1],start+t+1));
  }
  return adopt(graph);
}

Status Qwen4Ze::prefill(std::span<const uint32_t> tokens, size_t following) {
  if (failed_) return failure("Qwen4: an earlier step failed; recreate the model");
  // Validate the whole request first so a rejected call leaves the sequence intact.
  if (tokens.empty() || tokens.size()>positions_-tokens_.size() ||
      std::ranges::any_of(tokens,[&](uint32_t id) { return id>=c_.vocab; }))
    return failure("Qwen4: tokens or positions out of range");
  ZERO_CHECK(weights_->commit_state(tokens_.size()+tokens.size()));
  const auto failed=[&](Status status) { failed_=!status; return status; };
  // DFlash 2 reads the taps of the positions before it: the prompt's last tokens run one at a time, the rest in chunks.
  const size_t exact=dflash_ && options_.batched?
      Qwen4ZePrefill::exact_tokens(options_.dflash2_exact_tail,tokens.size(),following):0;
  if (exact) {
    const size_t head=tokens.size()-exact;
    if (head) ZERO_CHECK(prefill(tokens.first(head),following+exact));
    selected_=false;
    for (size_t j=head;j<tokens.size();++j)
      if (const Status status=step(tokens[j],j+1==tokens.size());!status) return failed(status);
    return {};
  }
  selected_=false;
  size_t i=0;
  // The chunks end at the prompt's end, so the head reads the last token's residual from a chunk;
  // only the tokens before them, fewer than the narrowest chunk, run one at a time.
  const uint32_t narrowest=chunks_.empty()?0:chunks_.back()->width;
  if (options_.batched && narrowest && tokens.size()>=narrowest) {
    for (;i<tokens.size()%narrowest;++i)
      if (const Status status=step(tokens[i],false);!status) return failed(status);
    const Qwen4ZePrefill* last=nullptr;
    for (const auto& graph:chunks_)
      for (;tokens.size()-i>=graph->width;i+=graph->width) {
        if (const Status status=chunk(*graph,tokens.subspan(i,graph->width));!status) return failed(status);
        last=graph.get();
      }
    if (const Status status=adopt(*last);!status) return failed(status);
    return failed(select());
  }
  for (;i<tokens.size();++i)
    if (const Status status=step(tokens[i],i+1==tokens.size());!status) return failed(status);
  return {};
}

Result<int32_t> Qwen4Ze::selected() const {
  if (!selected_) return failure("Qwen4: no selected token");
  const int32_t token=sampled_?*token_.data<int32_t>():*state_.data<int32_t>();
  if (token<0) return failure("Qwen4: invalid or empty logits",ErrorCode::validation);
  return token;
}
}
