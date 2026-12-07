// Ownership, weights and execution of the Level Zero Qwen3.5 runner. Graph recording is in qwen35_ze_record.cpp.
#include "qwen35_ze.hpp"
#include "loading_progress.hpp"
#include "qwen35_step.hpp"

#include <algorithm>
#include <cstdlib>
#include <cstring>
#include <filesystem>

namespace zero {

Qwen35Ze::Qwen35Ze(const GgufFile& file, Qwen35Config config, uint32_t positions, std::string kernels, Qwen35ZeDraft draft, bool exact_prompt)
    : file_(file), c_(std::move(config)), positions_(positions), dir_(std::move(kernels)), draft_(draft), exact_prompt_(exact_prompt) {
  for (const auto& t:file.tensors()) tensors_.emplace(t.name,&t);
}

Result<std::unique_ptr<Qwen35Ze>> Qwen35Ze::create(const GgufFile& file, uint32_t max_positions,
    const std::string& kernels, uint32_t prefill_width, Qwen35ZeDraft draft, bool exact_prompt) {
  ZERO_ASSIGN(config,Qwen35Config::create(file));
  // The kernels' row mappings assume these widths.
  if (config.state_size!=128 || config.head_dim!=256 || config.conv_taps!=4 || config.hidden%128 ||
      config.heads>4*config.kv_heads || config.intermediate%128)
    return failure("Qwen3.5 geometry is not supported by the Level Zero kernels",ErrorCode::unsupported);
  if (!max_positions || max_positions>config.context) return failure("invalid context size");
  if (!prefill_width || (prefill_width%16 && prefill_width!=1) || prefill_width>256)
    return failure("prefill width must be 1 or a multiple of 16 up to 256");
  auto runner=std::unique_ptr<Qwen35Ze>(new Qwen35Ze(file,std::move(config),max_positions,kernels,draft,exact_prompt));
  uint64_t bytes=0;
  for (const auto& t:file.tensors()) bytes+=t.byte_size;
  LoadingProgress::begin(bytes);
  ZERO_CHECK(runner->initialize(prefill_width));
  LoadingProgress::ready();
  return runner;
}

Result<ZeKernel> Qwen35Ze::load(const std::string& name) {
  ZERO_ASSIGN(module,ZeModule::load(*ctx_,dir_+"/"+name+".bin"));
  modules_.push_back(std::move(module));
  return modules_.back().kernel(name);
}

Status Qwen35Ze::initialize(uint32_t prefill_width) {
  ZERO_ASSIGN(context,ZeContext::create());
  ctx_=std::move(context);
#define ZERO_LOAD(field,name) { ZERO_ASSIGN(loaded,load(name)); k_.field=std::move(loaded); }
  ZERO_LOAD(swiglu,"swiglu") ZERO_LOAD(q8_pack,"q8_pack") ZERO_LOAD(norm,"norm") ZERO_LOAD(conv,"conv")
  ZERO_LOAD(gdn,"gdn") ZERO_LOAD(gdn_out,"gdn_out") ZERO_LOAD(attn_prep,"attn_prep") ZERO_LOAD(attn1,"attn1")
  ZERO_LOAD(attn4,"attn4") ZERO_LOAD(attn_merge,"attn_merge") ZERO_LOAD(q8_xmx,"q8_xmx")
  if (exact_prompt_) { ZERO_LOAD(dense_pack,"dense_pack") ZERO_LOAD(dense_xmx,"dense_xmx") ZERO_LOAD(dense_fallback,"dense_fallback") }
  if (draft_.length) {
    if (draft_.length>8 || draft_.minimum>draft_.length || !(draft_.p_min>=0 && draft_.p_min<=1))
      return failure("invalid draft limits");
    ZERO_LOAD(dense_exact,"dense_exact") ZERO_LOAD(dense_exact8,"dense_exact8") ZERO_LOAD(draft,"draft") ZERO_LOAD(draft_gate,"draft_gate")
    ZERO_LOAD(conv_commit,"conv_commit") ZERO_LOAD(gdn_commit,"gdn_commit")
    if (draft_.screen) { ZERO_LOAD(screen,"screen") ZERO_LOAD(screen_rescore,"screen_rescore") }
    decode_.every_row=prompt_.every_row=true;
  }
  ZERO_LOAD(dense,"dense_proj_q8") ZERO_LOAD(embedding,"embedding") ZERO_LOAD(greedy,"greedy") ZERO_LOAD(sample,"sample")
#undef ZERO_LOAD
  ZERO_CHECK(open(decode_,1));
  ZERO_CHECK(record(decode_));
  if (draft_.length) ZERO_CHECK(append_follow(decode_));
  ZERO_CHECK(decode_.batch->prepare());
  if (prefill_width>1) {
    prompt_.split=exact_prompt_;
    ZERO_CHECK(open(prompt_,prefill_width));
    ZERO_CHECK(record(prompt_));
    if (draft_.length) ZERO_CHECK(append_follow(prompt_));
    ZERO_CHECK(prompt_.batch->prepare());
  }
  if (draft_.length) ZERO_CHECK(record_drafting());
  return {};
}

Result<const GgufTensor*> Qwen35Ze::tensor(const std::string& name, GgufType type, size_t values) const {
  const auto found=tensors_.find(name);
  if (found==tensors_.end()) return failure("Qwen3.5: missing tensor "+name);
  const auto& t=*found->second;
  const size_t bytes=type==GgufType::Q8_0?values/32*34:values*4;
  if (t.type!=type || t.byte_size!=bytes || t.byte_offset>file_.mapped_size() || bytes>file_.mapped_size()-t.byte_offset)
    return failure("Qwen3.5: invalid tensor "+name);
  return &t;
}

Result<const ZeBuffer*> Qwen35Ze::zeros(size_t values) {
  ZERO_ASSIGN(buffer,ZeBuffer::create(*ctx_,values*4,ZeMemory::device));
  buffers_.push_back(std::move(buffer));
  return &buffers_.back();
}

Result<const ZeBuffer*> Qwen35Ze::host(size_t values) {
  ZERO_ASSIGN(buffer,ZeBuffer::create(*ctx_,values*4));
  buffers_.push_back(std::move(buffer));
  return &buffers_.back();
}

Result<const ZeBuffer*> Qwen35Ze::state(const std::string& name, size_t values) {
  if (const auto found=shared_.find(name); found!=shared_.end()) return found->second;
  ZERO_ASSIGN(buffer,zeros(values));
  shared_.emplace(name,buffer);
  return buffer;
}

Result<const ZeBuffer*> Qwen35Ze::floats(const std::string& name, size_t count) {
  if (const auto found=shared_.find(name); found!=shared_.end()) return found->second;
  ZERO_ASSIGN(t,tensor(name,GgufType::F32,count));
  ZERO_ASSIGN(buffer,state(name,count));
  ZERO_CHECK(ctx_->copy(buffer->mapped(),file_.data()+t->byte_offset,count*4));
  LoadingProgress::advance(t->byte_size);
  return buffer;
}

// A Q8_0 matrix is split from its 34-byte blocks (half scale, 32 int8) into the int8 payload and
// the scales, two halves per dword with the even block in the low half.
Result<Qwen35Ze::Matrix> Qwen35Ze::matrix(const std::string& name, uint32_t k, uint32_t n) {
  if (const auto found=matrices_.find(name); found!=matrices_.end()) return found->second;
  ZERO_ASSIGN(t,tensor(name,GgufType::Q8_0,size_t(k)*n));
  const size_t blocks=size_t(n)*(k/32);
  ZERO_ASSIGN(payload,zeros(blocks*32/4));
  ZERO_ASSIGN(scales,zeros((blocks+1)/2));
  const uint8_t* source=file_.data()+t->byte_offset;
  std::vector<uint8_t> bytes(blocks*32);
  std::vector<uint16_t> halves((blocks+1)/2*2);
  for (size_t b=0;b<blocks;++b) {
    std::memcpy(&halves[b],source+b*34,2);
    std::memcpy(bytes.data()+b*32,source+b*34+2,32);
  }
  ZERO_CHECK(ctx_->copy(payload->mapped(),bytes.data(),bytes.size()));
  ZERO_CHECK(ctx_->copy(scales->mapped(),halves.data(),halves.size()*2));
  LoadingProgress::advance(t->byte_size);
  const Matrix m{payload,scales,k,n};
  matrices_.emplace(name,m);
  return m;
}

Status Qwen35Ze::advance(Graph& graph, std::span<const uint32_t> tokens, bool last) {
  if (graph.head_gate) { if (last) graph.head_gate->open(); else graph.head_gate->close(); }
  sampled_=temperature_>0;
  if (sampled_) {
    const double uniform=double(rng_()>>11)*0x1.0p-53;
    ZERO_ASSIGN(draw,sample_params(temperature_,top_p_,uniform));
    *graph.params->data<SampleParams>()=draw;
    graph.sample_gate->open();
  } else {
    graph.sample_gate->close();
  }
  std::ranges::copy(tokens,graph.ids->data<uint32_t>());
  *graph.step->data<Qwen35Step>()={position_,uint32_t(tokens.size()),c_.epsilon,c_.rope_base};
  failed_=true;  // a failed submission may have partly updated the recurrent state
  ZERO_CHECK(graph.batch->run(profiling_));
  if (profiling_) {
    ZERO_ASSIGN(times,graph.batch->timings());
    for (size_t i=0;i<times.dispatch_ms.size();++i) profile_[graph.batch->name(i)]+=times.dispatch_ms[i];
  }
  failed_=false;
  ran_=&graph;
  position_+=uint32_t(tokens.size());
  return {};
}

Status Qwen35Ze::prefill(std::span<const uint32_t> tokens) {
  if (failed_) return failure("Qwen3.5: an earlier step failed; recreate the runner");
  // Validate the whole request first so a rejected call leaves the cursor intact.
  if (tokens.empty() || tokens.size()>positions_-position_ ||
      std::ranges::any_of(tokens,[&](uint32_t id) { return id>=c_.vocab; }))
    return failure("Qwen3.5: tokens or positions out of range");
  while (!tokens.empty()) {
    const bool batched=prompt_.batch && tokens.size()>1;
    const size_t count=batched?std::min<size_t>(tokens.size(),prompt_.width):1;
    ZERO_CHECK(advance(batched?prompt_:decode_,tokens.first(count),tokens.size()==count));
    tokens=tokens.subspan(count);
  }
  return {};
}

Status Qwen35Ze::forward(uint32_t token) { return prefill(std::span<const uint32_t>(&token,1)); }

Result<std::span<const float>> Qwen35Ze::logits() {
  if (!ran_) return failure("Qwen3.5: no logits yet");
  if (!staging_) { ZERO_ASSIGN(staging,host(c_.vocab)); staging_=staging; }
  ZERO_CHECK(ctx_->copy(staging_->mapped(),ran_->logits->mapped(),size_t(c_.vocab)*4));
  return std::span<const float>{staging_->data<float>(),c_.vocab};
}

Status Qwen35Ze::set_sampling(double temperature, double top_p, uint64_t seed) {
  if (temperature!=0) {
    const auto checked=sample_params(temperature,top_p,0.0);
    if (!checked) return std::unexpected(checked.error());
  }
  temperature_=temperature; top_p_=top_p;
  rng_.seed(seed);
  return {};
}

Result<int32_t> Qwen35Ze::selected() const {
  if (!ran_) return failure("Qwen3.5: no selected token");
  const int32_t token=sampled_?*ran_->token->data<int32_t>():*ran_->state->data<int32_t>();
  if (token<0) return failure("Qwen3.5: invalid or empty logits",ErrorCode::validation);
  return token;
}

void Qwen35Ze::reset() {
  // Attention rows are overwritten before they are read; recurrences are not.
  bool cleared=true;
  for (const auto& [name,buffer]:shared_)
    if (name.ends_with(".history") || name.ends_with(".state")) cleared=bool(ctx_->fill_zero(buffer->mapped(),buffer->size()))&&cleared;
  position_=0;
  ran_=nullptr;
  failed_=!cleared;  // a failed clear leaves stale recurrences: the runner must be recreated
}
}

namespace zero {
std::string Qwen35Ze::device_description() const {
  return ctx_->name()+" deviceID="+std::to_string(ctx_->device_id());
}

std::string qwen35_ze_kernel_directory() {
  if (const char* env=std::getenv("ZERO_KERNELS")) return env;
  std::error_code error;
  const auto exe=std::filesystem::read_symlink("/proc/self/exe",error);
  return error?std::string("build/ze"):(exe.parent_path()/"ze").string();
}

bool qwen35_use_level_zero(const std::string& backend) {
  if (backend!="auto") return backend=="level-zero";
  return std::filesystem::exists(qwen35_ze_kernel_directory()+"/sample.bin");
}
}
