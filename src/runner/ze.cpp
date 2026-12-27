// Creation, the memory check and per-token execution of the Level Zero Qwen4.
#include "runner/ze.hpp"
#include "speculation/gdn_pending.hpp"
#include "runner/identity.hpp"
#include "runner/expert_file.hpp"
#include "model/ple_hash.hpp"
#include "core/memory.hpp"
#include "model/tensors.hpp"
#include "dflash2/model.hpp"
#include "core/loading_progress.hpp"
#include "runner/model_sampler.hpp"
#include "runner/shared.hpp"

#include <algorithm>
#include <bit>
#include <charconv>
#include <cstring>
#include <fstream>
#include <iostream>

namespace zero {
namespace {
// Weights of the layers to load plus room for state and activations. The driver
// pins device memory and there may be no swap, so running out kills processes.
// Returns the bytes of weights that will be read. With `draft`, the MTP block after the layers too; `extra`:
// device memory made at load besides the weights (the draft screen, the caches).
[[nodiscard]] Result<uint64_t> fits(const GgufFile& file, uint32_t layers, bool head, bool draft, uint64_t extra, bool stream) {
  constexpr uint64_t headroom=uint64_t(3)<<29;  // state, activations and slack
  uint64_t need=headroom+extra;
  for (const auto& t:file.tensors()) {
    if (t.name.starts_with("blk.")) {
      uint32_t layer=0;
      std::from_chars(t.name.data()+4,t.name.data()+t.name.size(),layer);
      if (stream && layer<layers && t.name.ends_with("_exps.weight")) continue;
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
    // Its path has block - 1 tokens, and a step takes up to options.drafts of them.
    if (options.drafts>=drafter.block)
      return failure("Qwen4: the DFlash 2 drafter drafts at most "+std::to_string(drafter.block?drafter.block-1:0)+
          " tokens a step; lower --spec-draft-n-max",ErrorCode::unsupported);
    options.taps=drafter.targets;
    if (options.draft) return failure("Qwen4: the MTP block and the DFlash 2 drafter are exclusive");
  }
  ZERO_ASSIGN(identity,checkpoint_source_identity(file.descriptor(),engram.file().descriptor(),options.dflash2));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_CHECK(qwen4_check_tensors(file,config));
  ZERO_ASSIGN(ple_bytes,gguf_row_bytes(engram.type(),config.hidden));
  if (size_t(config.ple.heads())*engram.row_bytes()!=ple_bytes || engram.rows()<config.ple.rows())
    return failure("Qwen4: engram rows do not match the model");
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
  model->source_identity_=identity;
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
  uint64_t streaming=0;
  if (options.max_expert_cache) {
    ZERO_CHECK(check_expert_read_threads(options.expert_cache_read_threads));
    ZERO_CHECK(ExpertCache::startup_bytes(model->c_,model->layers_,options.max_expert_cache));
    if (!options.expert_cache_unpacked_path.empty()) {
      ZERO_ASSIGN(packed,open_expert_directory(file,model->c_,options.model_path,
          options.expert_cache_unpacked_path,options.expert_cache_read_threads,std::cerr));
      model->expert_file_=std::move(packed);
    } else {
      model->expert_file_=discover_experts(file,model->c_,options.model_path,options.max_expert_cache,std::cerr);
    }
    ZERO_ASSIGN(memory,ExpertCache::startup_bytes(model->c_,model->layers_,options.max_expert_cache,bool(model->expert_file_)));
    // Packed direct I/O shares a single aligned record across the pool.
    const uint64_t reader=model->expert_file_?model->expert_file_->scratch_bytes():
                          (uint64_t(options.expert_cache_read_threads)<<21);
    streaming=memory+reader;
  }
  ZERO_ASSIGN(bytes,fits(file,model->layers_,model->layers_==model->c_.layers,options.draft,
                         screen+(options.paged_state?0:cache)+streaming,options.max_expert_cache!=0));
  LoadingProgress::begin(bytes);
  if (options.expert_activity) {
    ZERO_ASSIGN(activity,ExpertActivity::create(model->layers_,model->c_.experts,model->c_.experts_used));
    model->activity_=std::move(activity);
  }
  if (options.trace) model->residuals_.resize(model->layers_);
  ZERO_CHECK(model->initialize(directory));
  ZERO_ASSIGN(layout,model->state_identity());
  model->checkpoint_layout_=layout;
  model->keep_checkpoints_in_host_memory();
  LoadingProgress::ready();
  return model;
}

std::string Qwen4Ze::expert_cache_file() const {
  return expert_file_?expert_file_->path():std::string{};
}

Result<ZeBatch*> Qwen4Ze::batch(uint32_t capacity) {
  ZERO_ASSIGN(made,ZeBatch::create(*context_,capacity,options_.max_expert_cache!=0));
  trunk_.push_back(std::move(made));
  return &trunk_.back();
}

void Qwen4Ze::reset() {
  // A new sequence writes its rows from the start.
  if (const Status kept=rewind(0);!kept) failed_=true;
  adjacent_refused_=false;
  bind_prefix({});
  clear_sequence_metadata();
  // Reset and checkpoint restore use the same whole-state classification.
  // Only a fresh sequence needs zeros. Position rows are written on append.
  bool cleared=bool(release_abandoned(0));
  for (const auto& [name,buffer]:weights_->states())
    if (!state_rows(name,buffer->size()).row)
      cleared=bool(context_->fill_zero(buffer->mapped(),buffer->size())) && cleared;
  failed_=!cleared;
}

void Qwen4Ze::clear_sequence_metadata() {
  visual_backup_={};
  visual_charge_.reset();
  // Recorded lists capture device addresses. Keep at most one chunk of
  // image storage across requests and discard failed submissions.
  if (vision_ && (failed_ || options_.max_expert_cache ||
      vision_inputs_.embeddings.size()>size_t(chunks_.front()->capacity())*c_.hidden*sizeof(float))) {
    clear_vision_graphs();
    vision_inputs_={};
  }
  vision_=false;
  if (auto* pending=weights_->pending_gdn()) pending->discard();
  tokens_.clear();
  if (penalty_state_) penalty_state_->rewind(0);
  selected_=false;
  draft_position_=0;
  drafted_=false;
  if (dflash_) dflash_->reset();
  threshold_.reset();
}

Status Qwen4Ze::set_sampling(double temperature, double top_p, uint64_t seed, PenaltyParams p) {
  ZERO_CHECK(PenaltyParams::create(p.repeat_penalty,p.repeat_last_n,p.presence_penalty,p.frequency_penalty));
  if (temperature!=0) {
    const auto checked=sample_params(temperature,top_p,0.0);
    if (!checked) return std::unexpected(checked.error());
  }
  if (p.enabled() && !penalty_state_) {
    const uint32_t rows=uint32_t(verify_.size())+1;
    ZERO_ASSIGN(state,Qwen4Penalties::create(*context_,kernel_directory_,c_.vocab,positions_,rows));
    penalty_state_=std::move(state);
  }
  penalties_=p;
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

Status Qwen4Ze::settle() {
  if (!weights_->gdn_owed()) return {};
  auto& pending=*weights_->pending_gdn();
  if (Status done=pending.settle(profiling_);!done) { failed_=true; return done; }
  return collect(*pending.batch(),"settle ");
}

Status Qwen4Ze::step(uint32_t token, bool last, bool decode) {
  // The trunk's gdn_decode applies what is owed by itself; without it gdn needs a settled state.
  if (!gdn_lazy_) ZERO_CHECK(settle());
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
  if (gdn_lazy_) gdn_lazy_->before_decode(position);
  if (options_.trace) {
    ZERO_CHECK(engram_.read(rows,{rows_.data<uint8_t>(),rows_.size()}));
    for (size_t b=0;b<trunk_.size();++b) {
      ZERO_CHECK(submit(trunk_[b]));
      if (b) ZERO_CHECK(keep_residual(uint32_t(b-1)));
    }
    if (gdn_lazy_) gdn_lazy_->decoded();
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
    if (gdn_lazy_) gdn_lazy_->decoded();
    ZERO_CHECK(read);
    ZERO_CHECK(collect(trunk));
  }
  if (activity_) ZERO_CHECK(collect_experts(1,decode?0u:1u));
  if(!last)return {};
  return decode_head_gate_?select_logits():select();
}

Status Qwen4Ze::select() {
  if (!tail_) return {};
  ZERO_CHECK(submit(*tail_));
  return select_logits();
}

Result<Qwen4Penalties*> Qwen4Ze::penalty_history(uint32_t rows) {
  if (grammar_) ZERO_CHECK(grammar_->advanced_history(tokens_,rows));
  if (!penalties_.enabled()) return nullptr;
  ZERO_CHECK(penalty_state_->update(tokens_,rows,penalties_));
  return penalty_state_.get();
}

Status Qwen4Ze::select_logits() {
  if(!tail_)return {};
  ZERO_ASSIGN(penalty,penalty_history(1));
  penalized_=penalty!=nullptr;
  if (penalty) {
    ZERO_CHECK(penalty->prepare(penalty_batch_,*s_->vocab_logits,*s_->vocab_partials,state_,1));
    ZERO_CHECK(submit(*penalty_batch_));
  }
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

Result<int32_t> Qwen4Ze::selected() const {
  if (!selected_) return failure("Qwen4: no selected token");
  const int32_t token=sampled_?*token_.data<int32_t>():*state_.data<int32_t>();
  if (token<0) return failure("Qwen4: invalid or empty logits",ErrorCode::validation);
  return token;
}
}
