// Creation and the calls of DitGpu.
#include "qwen-image/dit_gpu_state.hpp"
#include <algorithm>
#include <cstring>

namespace zero::qwen_image {
DitGpu::DitGpu() : state_(std::make_unique<State>()) {}
DitGpu::~DitGpu()=default;

Result<std::unique_ptr<DitGpu>> DitGpu::create(ZeContext& context, const std::string& directory,
    const DitWeights& w, uint32_t text_rows, uint32_t latent_height, uint32_t latent_width,
    std::span<const DitImage> images, bool beside_compute) {
  const DitConfig& c=w.config;
  if (c.head_dim!=128 || c.hidden%256 || c.ffn%256 || c.heads*c.head_dim!=c.hidden || !c.layers || w.blocks.size()!=c.layers ||
      c.latent_channels%8 || c.output_channels!=c.latent_channels || c.context%8 || w.time_in.columns%8)
    return failure("Qwen-Image DiT: unsupported model widths",ErrorCode::unsupported);
  ZERO_ASSIGN(layout,dit_layout(text_rows,images));
  if (!text_rows || layout.tokens()>16384 || !latent_height || !latent_width || latent_height>256 || latent_width>256)
    return failure("Qwen-Image DiT: unsupported sizes",ErrorCode::validation);
  std::unique_ptr<DitGpu> gpu(new DitGpu);
  State& s=*gpu->state_;
  s.context=&context;
  s.beside=beside_compute;
  s.config=c;
  s.rows_in=text_rows; s.text=layout.tokens(); s.height=latent_height; s.width=latent_width; s.image=latent_height*latent_width;
  s.references.assign(images.begin(),images.end());
  s.layout=std::move(layout);
  for (const char* name:State::names) {
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,name));
    s.loaded.push_back(std::move(kernel));
  }
  ZERO_CHECK(s.upload_weights(w));
  ZERO_CHECK(s.allocate());
  const size_t latent_bytes=size_t(s.image)*c.latent_channels*4;
  const std::pair<ZeBuffer*,size_t> shared[]={{&s.context_in,size_t(s.rows_in)*c.context*4},{&s.latent_in,latent_bytes},
      {&s.latent_out,latent_bytes},{&s.velocity_out,latent_bytes},{&s.control,12},
      {&s.prefix_positions,size_t(s.text)*12},{&s.image_positions,size_t(s.image)*12},{&s.visible,(size_t(s.text)+15)/16*64}};
  for (const auto& [to,bytes]:shared) {
    ZERO_ASSIGN(buffer,ZeBuffer::create(context,bytes));
    *to=std::move(buffer);
  }
  if (const size_t tokens=s.layout.tokens()-static_cast<size_t>(std::ranges::count(s.layout.picture,uint8_t(0)))) {
    ZERO_ASSIGN(buffer,ZeBuffer::create(context,tokens*c.latent_channels*4));
    s.references_in=std::move(buffer);
    ZERO_ASSIGN(rows,s.device(tokens*c.latent_channels*4));
    s.patches=rows;
  }
  std::vector<std::array<float,3>> positions;
  append_picture(positions,s.layout.next,s.height,s.width);
  std::memcpy(s.image_positions.mapped(),positions.data(),s.image_positions.size());
  std::memcpy(s.prefix_positions.mapped(),s.layout.positions.data(),s.prefix_positions.size());
  // Tokens past the end only fill the last group of 16; their results are not read.
  std::fill_n(s.visible.data<uint32_t>(),s.visible.size()/4,1u);
  std::ranges::copy(s.layout.visible,s.visible.data<uint32_t>());
  const uint32_t capacity=32+c.layers*24+4*static_cast<uint32_t>(images.size());
  for (auto* batch:{&s.prefix_run,&s.step_run,&s.load_run,&s.store_run}) {
    ZERO_ASSIGN(made,ZeBatch::create(context,capacity));
    batch->emplace(std::move(made));
  }
  s.recording=&*s.prefix_run;
  ZERO_CHECK(s.record_prefix());
  s.recording=&*s.step_run;
  ZERO_CHECK(s.record_step());
  s.recording=&*s.load_run;
  ZERO_CHECK(s.row_op(State::Rows::to_rows,s.latent_in,s.latent_in,*s.x,s.image,c.latent_channels));
  s.recording=&*s.store_run;
  ZERO_CHECK(s.row_op(State::Rows::to_planar,*s.x,*s.x,s.latent_out,s.image,c.latent_channels));
  for (auto* batch:{&s.prefix_run,&s.step_run,&s.load_run,&s.store_run}) ZERO_CHECK((*batch)->prepare());
  return gpu;
}

Status DitGpu::prefix(std::span<const float> context, std::span<const float> latents, bool profile) {
  State& s=*state_;
  if (context.size_bytes()!=s.context_in.size() || latents.size_bytes()!=s.references_in.size())
    return failure("Qwen-Image DiT: context or reference latents differ in size from the recording",ErrorCode::validation);
  if (!latents.empty()) std::memcpy(s.references_in.mapped(),latents.data(),latents.size_bytes());
  std::memcpy(s.context_in.mapped(),context.data(),context.size_bytes());
  const float control[3]={0.0f,0.0f,0.0f};
  std::memcpy(s.control.mapped(),control,sizeof control);
  return s.prefix_run->run(profile);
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
  const float control[3]={sigma,next-sigma,0.0f};
  std::memcpy(s.control.mapped(),control,sizeof control);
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
const ZeBatch& DitGpu::prefix_batch() const { return *state_->prefix_run; }
}
