// Ownership, weights and execution. Graph recording is in qwen35_gpu_record.cpp.
#include "qwen35_gpu.hpp"
#include "draft_length.hpp"
#include "q8_codec.hpp"
#include "qwen35_step.hpp"

#include <algorithm>
#include <cstring>

namespace zero {

Qwen35Gpu::Qwen35Gpu(const GgufFile& file, Qwen35Config config, uint32_t positions, Qwen35Options options)
    : file_(file), c_(std::move(config)), positions_(positions), options_(options) {
  for (const auto& t:file.tensors()) tensors_.emplace(t.name,&t);
}

Result<std::unique_ptr<Qwen35Gpu>> Qwen35Gpu::create(const GgufFile& file, uint32_t max_positions,
    Qwen35Options options) {
  ZERO_ASSIGN(config,Qwen35Config::create(file));
  // Kernel row mappings assume these widths.
  if (config.state_size!=128 || config.head_dim!=256 || config.conv_taps!=4 || config.hidden%128 ||
      config.heads>4*config.kv_heads ||
      config.intermediate%128)
    return failure("Qwen3.5 geometry is not supported by the Vulkan kernels",ErrorCode::unsupported);
  if (!max_positions || max_positions>config.context) return failure("invalid context size");
  if (options.draft>kMaxDraftLength) return failure("at most seven drafted tokens");
  if (options.draft_min>options.draft || !(options.draft_p_min>=0.f && options.draft_p_min<=1.f))
    return failure("draft minimum or probability out of range");
  if (!options.prefill_width || (options.prefill_width%16 && options.prefill_width!=1) || options.prefill_width>256)
    return failure("prefill width must be 1 or a multiple of 16 up to 256");
  auto runner=std::unique_ptr<Qwen35Gpu>(new Qwen35Gpu(file,std::move(config),max_positions,options));
  ZERO_CHECK(runner->initialize());
  return runner;
}

std::string Qwen35Gpu::device_description() const {
  const auto p=ctx_->properties();
  return std::string(p.deviceName)+" vendorID="+std::to_string(p.vendorID)+" deviceID="+std::to_string(p.deviceID)+
      " driverVersion="+std::to_string(p.driverVersion)+" apiVersion="+std::to_string(p.apiVersion);
}

Status Qwen35Gpu::initialize() {
  ZERO_ASSIGN(device,VkDeviceContext::create(false,options_.cache_counters));
  ctx_=std::make_unique<VkDeviceContext>(std::move(device));
  options_.int8=options_.int8 && ctx_->xmx_int8_supported() && ctx_->xmx_anv_accumulator_layout();
  options_.screen=options_.screen && options_.draft && ctx_->integer_dot_supported();
  ZERO_ASSIGN(repack,WeightRepack::create(*ctx_,file_));
  repack_=std::move(repack);
  if (options_.draft && !c_.draft_block) return failure("Qwen3.5: the model has no draft block",ErrorCode::unsupported);
  // Prompt graphs also bring the draft block up to date.
  prompt_.every_row=options_.draft>0;
  decode_.every_row=options_.draft>0;
  const uint32_t extra=options_.draft?32:0;
  ZERO_CHECK(open(decode_,1,48*c_.blocks+32+extra));
  ZERO_CHECK(record(decode_,1));
  if (options_.draft) ZERO_CHECK(append_follow(decode_));
  ZERO_CHECK(close(decode_));
  if (options_.prefill_width>1) {
    ZERO_CHECK(open(prompt_,options_.prefill_width,48*c_.blocks+32+extra));
    ZERO_CHECK(record(prompt_,options_.prefill_width));
    if (options_.draft) ZERO_CHECK(append_follow(prompt_));
    ZERO_CHECK(close(prompt_));
  }
  if (options_.draft) ZERO_CHECK(record_drafting());
  return {};
}

Result<const GgufTensor*> Qwen35Gpu::tensor(const std::string& name, GgufType type, size_t values) const {
  const auto found=tensors_.find(name);
  if (found==tensors_.end()) return failure("Qwen3.5: missing tensor "+name);
  const auto& t=*found->second;
  const size_t bytes=type==GgufType::Q8_0?values/32*34:values*4;
  if (t.type!=type || t.byte_size!=bytes || t.byte_offset>file_.mapped_size() ||
      bytes>file_.mapped_size()-t.byte_offset)
    return failure("Qwen3.5: invalid tensor "+name);
  return &t;
}

Result<const Buffer*> Qwen35Gpu::keep(Result<Buffer> buffer) {
  if (!buffer) return std::unexpected(std::move(buffer.error()));
  buffers_.push_back(std::move(*buffer));
  return &buffers_.back();
}

Result<const Buffer*> Qwen35Gpu::zeros(size_t values) {
  ZERO_ASSIGN(buffer,keep(kernel_buffer(*ctx_,values*4)));
  std::memset(buffer->mapped(),0,buffer->size());
  return buffer;
}

Result<const Buffer*> Qwen35Gpu::state(const std::string& name, size_t values) {
  if (const auto found=shared_.find(name); found!=shared_.end()) return found->second;
  ZERO_ASSIGN(buffer,zeros(values));
  shared_.emplace(name,buffer);
  return buffer;
}

Result<const Buffer*> Qwen35Gpu::floats(const std::string& name, size_t count) {
  if (const auto found=shared_.find(name); found!=shared_.end()) return found->second;
  ZERO_ASSIGN(t,tensor(name,GgufType::F32,count));
  ZERO_ASSIGN(buffer,state(name,count));
  std::memcpy(buffer->mapped(),file_.data()+t->byte_offset,count*4);
  return buffer;
}

Result<Qwen35Gpu::Matrix> Qwen35Gpu::matrix(const std::string& name, uint32_t k, uint32_t n) {
  if (const auto found=matrices_.find(name); found!=matrices_.end()) return found->second;
  ZERO_ASSIGN(t,tensor(name,GgufType::Q8_0,size_t(k)*n));
  const size_t blocks=size_t(n)*(k/32);
  ZERO_ASSIGN(payload,keep(Buffer::device_local(*ctx_,blocks*32,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT)));
  ZERO_ASSIGN(scales,keep(Buffer::device_local(*ctx_,(blocks+1)/2*4,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT)));
  ZERO_CHECK(repack_->split({file_.data()+t->byte_offset,size_t(t->byte_size)},*payload,*scales,0,blocks));
  const Matrix m{payload,scales,k,n};
  matrices_.emplace(name,m);
  return m;
}

Result<std::span<const float>> Qwen35Gpu::advance(Graph& graph, std::span<const uint32_t> tokens, bool last) {
  if (graph.head_gate) { if (last) graph.head_gate->open(); else graph.head_gate->close(); }
  uint32_t* ids=graph.ids->data<uint32_t>();
  ids[1]=uint32_t(tokens.size());
  std::ranges::copy(tokens,ids+4);
  selection_=nullptr;
  if (graph.sampler) {
    const bool greedy=temperature_==0;
    const double uniform=double(rng_()>>11)*0x1.0p-53;
    ZERO_ASSIGN(draw,sample_params(greedy?1.0:temperature_,greedy?kGreedyTopP:top_p_,uniform));
    *graph.draw->data<SampleParams>()=draw;
  }
  *graph.step->data<Qwen35Step>()={position_,uint32_t(tokens.size()),c_.epsilon,c_.rope_base};
  ZERO_CHECK(submit(graph,uint32_t(tokens.size()),position_));
  if (graph.sampler) selection_=&graph;
  position_+=uint32_t(tokens.size());
  return std::span<const float>{graph.logits->data<float>(),c_.vocab};
}

Status Qwen35Gpu::set_sampling(double temperature, double top_p, uint64_t seed) {
  if (!options_.select) return failure("Qwen3.5: token selection is disabled");
  if (temperature!=0) {
    const auto checked=sample_params(temperature,top_p,0.0);
    if (!checked) return std::unexpected(checked.error());
  }
  temperature_=temperature; top_p_=top_p;
  rng_.seed(seed);
  return {};
}

Result<int32_t> Qwen35Gpu::selected() const {
  if (!selection_) return failure("Qwen3.5: no selected token");
  const int32_t token=*selection_->token->data<int32_t>();
  if (token<0) return failure("Qwen3.5: invalid or empty logits",ErrorCode::validation);
  return token;
}

Result<std::span<const float>> Qwen35Gpu::prefill(std::span<const uint32_t> tokens) {
  if (failed_) return failure("Qwen3.5: an earlier step failed; recreate the runner");
  // Validate the whole request first so a rejected call leaves the cursor intact.
  if (tokens.empty() || tokens.size()>positions_-position_ ||
      std::ranges::any_of(tokens,[&](uint32_t id) { return id>=c_.vocab; }))
    return failure("Qwen3.5: tokens or positions out of range");
  std::span<const float> logits;
  while (!tokens.empty()) {
    const bool batched=prompt_.batch && tokens.size()>1;
    const size_t count=batched?std::min<size_t>(tokens.size(),prompt_.width):1;
    Graph& graph=batched?prompt_:decode_;
    ZERO_ASSIGN(out,advance(graph,tokens.first(count),tokens.size()==count));
    logits=out;
    tokens=tokens.subspan(count);
  }
  return logits;
}

Result<std::span<const float>> Qwen35Gpu::forward(uint32_t token) {
  return prefill(std::span<const uint32_t>(&token,1));
}

// A failed submission may have partly updated the recurrent state.
Status Qwen35Gpu::submit(Graph& graph, uint32_t active, uint32_t begin) {
  failed_=true;
  ZERO_CHECK(graph.batch->run(profiling_));
  if (profiling_) ZERO_CHECK(append_profile(*graph.batch,active,begin));
  failed_=false;
  return {};
}

Status Qwen35Gpu::append_profile(KernelBatch& batch, uint32_t active, uint32_t begin) {
  ZERO_ASSIGN(measured,batch.profile());
  const size_t first=profile_.entries.size();
  for (auto& e:measured.entries)
    profile_.entries.push_back({e.name,e.gpu_ms,e.modeled_bytes,e.start_ms,e.dispatch,e.runtime_grid,
        std::move(e.cache_counters)});
  profile_.submissions.push_back({measured.graph,first,measured.entries.size(),measured.total_ms,
      measured.timestamp_resolution_us,active,begin});
  profile_.total_ms+=measured.total_ms;
  return {};
}

void Qwen35Gpu::reset() {
  // Attention rows are overwritten before they are read; recurrences are not.
  for (const auto& [name,buffer]:shared_)
    if (name.ends_with(".history") || name.ends_with(".state")) std::memset(buffer->mapped(),0,buffer->size());
  position_=0;
  selection_=nullptr;
  drafted_=accepted_=0;
  failed_=false;
}

uint32_t Qwen35Gpu::cache_counter_groups() const {
  return uint32_t(ctx_->cache_counter_catalog().groups.size());
}
Status Qwen35Gpu::set_cache_counter_group(std::optional<uint32_t> group) {
  return ctx_->set_cache_counter_group(group);
}
Result<const DispatchGraph*> Qwen35Gpu::recorded_graph(bool batched) const {
  const auto& graph=batched?prompt_:decode_;
  if (!graph.batch) return failure("no batched graph");
  return graph.batch->recorded_graph();
}
}
