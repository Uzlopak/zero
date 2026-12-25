// Creation and the calls of DitGpu.
#include "qwen-image/dit_gpu_state.hpp"
#include <algorithm>
#include <cstring>

namespace zero::qwen_image {
DitGpu::DitGpu() : state_(std::make_unique<State>()) {}
DitGpu::~DitGpu()=default;

Result<std::unique_ptr<DitGpu>> DitGpu::create(ZeContext& context, const std::string& directory,
    const DitWeights& w, uint32_t text_rows, uint32_t latent_height, uint32_t latent_width,
    std::span<const DitImage> images, bool beside_compute, std::optional<DitNegative> negative) {
  const DitConfig& c=w.config;
  if (c.head_dim!=128 || c.hidden%256 || c.ffn%256 || c.heads*c.head_dim!=c.hidden || !c.layers || w.blocks.size()!=c.layers ||
      c.latent_channels%8 || c.output_channels!=c.latent_channels || c.context%8 || w.time_in.columns%8)
    return failure("Qwen-Image DiT: unsupported model widths",ErrorCode::unsupported);
  if (!latent_height || !latent_width || latent_height>256 || latent_width>256)
    return failure("Qwen-Image DiT: unsupported sizes",ErrorCode::validation);
  std::unique_ptr<DitGpu> gpu(new DitGpu);
  State& s=*gpu->state_;
  s.context=&context;
  s.beside=beside_compute;
  s.config=c;
  s.height=latent_height; s.width=latent_width; s.image=latent_height*latent_width;
  const auto add=[&](uint32_t rows, std::span<const DitImage> pictures)->Status {
    ZERO_ASSIGN(layout,dit_layout(rows,pictures));
    if (!rows || layout.tokens()>16384) return failure("Qwen-Image DiT: unsupported sizes",ErrorCode::validation);
    State::Condition& condition=s.conditions.emplace_back();
    condition.rows_in=rows; condition.text=layout.tokens();
    condition.references.assign(pictures.begin(),pictures.end());
    condition.layout=std::move(layout);
    return {};
  };
  ZERO_CHECK(add(text_rows,images));
  if (negative) {
    // Both prompts see the same pictures, which are uploaded once.
    if (!std::ranges::equal(images,negative->images,[](const DitImage& a, const DitImage& b) {
          return a.height==b.height && a.width==b.width; }))
      return failure("Qwen-Image DiT: the negative prompt's pictures differ",ErrorCode::validation);
    ZERO_CHECK(add(negative->text_rows,negative->images));
    s.scale=negative->scale;
  }
  for (const char* name:State::names) {
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,name));
    s.loaded.push_back(std::move(kernel));
  }
  ZERO_CHECK(s.upload_weights(w));
  ZERO_CHECK(s.allocate());
  const size_t latent_bytes=size_t(s.image)*c.latent_channels*4;
  std::vector<std::pair<ZeBuffer*,size_t>> shared={{&s.latent_in,latent_bytes},{&s.latent_out,latent_bytes},
      {&s.velocity_out,latent_bytes},{&s.control,20}};
  for (State::Condition& condition:s.conditions)
    shared.insert(shared.end(),{{&condition.context_in,size_t(condition.rows_in)*c.context*4},
        {&condition.prefix_positions,size_t(condition.text)*12},{&condition.image_positions,size_t(s.image)*12},
        {&condition.visible,(size_t(condition.text)+15)/16*64}});
  for (const auto& [to,bytes]:shared) {
    ZERO_ASSIGN(buffer,ZeBuffer::create(context,bytes));
    *to=std::move(buffer);
  }
  const DitLayout& first=s.conditions.front().layout;
  if (const size_t tokens=first.tokens()-static_cast<size_t>(std::ranges::count(first.picture,uint8_t(0)))) {
    ZERO_ASSIGN(buffer,ZeBuffer::create(context,tokens*c.latent_channels*4));
    s.references_in=std::move(buffer);
    ZERO_ASSIGN(rows,s.device(tokens*c.latent_channels*4));
    s.patches=rows;
  }
  for (State::Condition& condition:s.conditions) {
    std::vector<std::array<float,3>> positions;
    append_picture(positions,condition.layout.next,s.height,s.width);
    std::memcpy(condition.image_positions.mapped(),positions.data(),condition.image_positions.size());
    std::memcpy(condition.prefix_positions.mapped(),condition.layout.positions.data(),condition.prefix_positions.size());
    // Tokens past the end only fill the last group of 16; their results are not read.
    std::fill_n(condition.visible.data<uint32_t>(),condition.visible.size()/4,1u);
    std::ranges::copy(condition.layout.visible,condition.visible.data<uint32_t>());
  }
  const uint32_t capacity=32+static_cast<uint32_t>(s.conditions.size())*(c.layers*24+4*static_cast<uint32_t>(images.size()));
  for (State::Condition& condition:s.conditions) {
    ZERO_ASSIGN(made,ZeBatch::create(context,capacity));
    condition.prefix_run.emplace(std::move(made));
    s.recording=&*condition.prefix_run;
    ZERO_CHECK(s.record_prefix(condition));
    ZERO_CHECK(condition.prefix_run->prepare());
  }
  for (auto* batch:{&s.step_run,&s.load_run,&s.store_run}) {
    ZERO_ASSIGN(made,ZeBatch::create(context,capacity));
    batch->emplace(std::move(made));
  }
  s.recording=&*s.step_run;
  ZERO_CHECK(s.record_step());
  s.recording=&*s.load_run;
  ZERO_CHECK(s.row_op(State::Rows::to_rows,s.latent_in,s.latent_in,*s.x,s.image,c.latent_channels));
  s.recording=&*s.store_run;
  ZERO_CHECK(s.row_op(State::Rows::to_planar,*s.x,*s.x,s.latent_out,s.image,c.latent_channels));
  for (auto* batch:{&s.step_run,&s.load_run,&s.store_run}) ZERO_CHECK((*batch)->prepare());
  return gpu;
}

Status DitGpu::State::run_prefix(Condition& c, std::span<const float> encoded, std::span<const float> latents,
                                 bool profile) {
  if (encoded.size_bytes()!=c.context_in.size() || latents.size_bytes()!=references_in.size())
    return failure("Qwen-Image DiT: context or reference latents differ in size from the recording",ErrorCode::validation);
  if (!latents.empty()) std::memcpy(references_in.mapped(),latents.data(),latents.size_bytes());
  std::memcpy(c.context_in.mapped(),encoded.data(),encoded.size_bytes());
  const float values[5]={0.0f,0.0f,0.0f,-1.0f,scale};
  std::memcpy(control.mapped(),values,sizeof values);
  return c.prefix_run->run(profile);
}

Status DitGpu::prefix(std::span<const float> context, std::span<const float> latents, bool profile) {
  State& s=*state_;
  return s.run_prefix(s.conditions.front(),context,latents,profile);
}

Status DitGpu::negative_prefix(std::span<const float> context, std::span<const float> latents, bool profile) {
  State& s=*state_;
  if (s.conditions.size()<2) return failure("Qwen-Image DiT: made without a negative prompt",ErrorCode::validation);
  return s.run_prefix(s.conditions.back(),context,latents,profile);
}

Status DitGpu::set_latent(std::span<const float> latent) {
  State& s=*state_;
  if (latent.size_bytes()!=s.latent_in.size())
    return failure("Qwen-Image DiT: latent size differs from the recording",ErrorCode::validation);
  std::memcpy(s.latent_in.mapped(),latent.data(),latent.size_bytes());
  return s.load_run->run();
}

Status DitGpu::step(float sigma, float next, bool profile) {
  State& s=*state_;
  const float values[5]={sigma,next-sigma,0.0f,-1.0f,s.scale};
  std::memcpy(s.control.mapped(),values,sizeof values);
  return s.step_run->run(profile);
}

Result<std::vector<float>> DitGpu::latent() {
  State& s=*state_;
  ZERO_CHECK(s.store_run->run());
  const float* from=s.latent_out.data<float>();
  return std::vector<float>(from,from+s.latent_out.size()/4);
}

std::span<const float> DitGpu::velocity() const {
  return {state_->velocity_out.data<float>(),state_->velocity_out.size()/4};
}
size_t DitGpu::device_bytes() const { return state_->device_total; }
const ZeBatch& DitGpu::step_batch() const { return *state_->step_run; }
const ZeBatch& DitGpu::prefix_batch() const { return *state_->conditions.front().prefix_run; }
}
