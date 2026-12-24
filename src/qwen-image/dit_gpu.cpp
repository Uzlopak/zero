// Creation and the calls of DitGpu.
#include "qwen-image/dit_gpu_state.hpp"
#include <cstring>

namespace zero::qwen_image {
DitGpu::DitGpu() : state_(std::make_unique<State>()) {}
DitGpu::~DitGpu()=default;

Result<std::unique_ptr<DitGpu>> DitGpu::create(ZeContext& context, const std::string& directory,
    const DitWeights& w, uint32_t text_tokens, uint32_t latent_height, uint32_t latent_width) {
  const DitConfig& c=w.config;
  if (c.head_dim!=128 || c.hidden%256 || c.ffn%256 || c.heads*c.head_dim!=c.hidden || !c.layers || w.blocks.size()!=c.layers ||
      c.latent_channels%8 || c.output_channels!=c.latent_channels || c.context%8 || w.time_in.columns%8)
    return failure("Qwen-Image DiT: unsupported model widths",ErrorCode::unsupported);
  if (!text_tokens || text_tokens>8192 || !latent_height || !latent_width || latent_height>256 || latent_width>256)
    return failure("Qwen-Image DiT: unsupported sizes",ErrorCode::validation);
  std::unique_ptr<DitGpu> gpu(new DitGpu);
  State& s=*gpu->state_;
  s.context=&context;
  s.config=c;
  s.text=text_tokens; s.height=latent_height; s.width=latent_width; s.image=latent_height*latent_width;
  constexpr std::array<const char*,State::kernels> names{"dit_proj_q4k","dit_proj_q5k","dit_heads_q4k",
      "dit_heads_q5k","dit_swiglu","dit_attn_pack","dit_norm_pack","dit_rope","dit_dense","dit_rows"};
  for (const char* name:names) {
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,name));
    s.loaded.push_back(std::move(kernel));
  }
  ZERO_CHECK(s.upload_weights(w));
  ZERO_CHECK(s.allocate());
  const size_t latent_bytes=size_t(s.image)*c.latent_channels*4;
  const std::pair<ZeBuffer*,size_t> shared[]={{&s.context_in,size_t(s.text)*c.context*4},{&s.latent_in,latent_bytes},
      {&s.latent_out,latent_bytes},{&s.velocity_out,latent_bytes},{&s.control,12}};
  for (const auto& [to,bytes]:shared) {
    ZERO_ASSIGN(buffer,ZeBuffer::create(context,bytes));
    *to=std::move(buffer);
  }
  const uint32_t capacity=32+c.layers*24;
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

Status DitGpu::prefix(std::span<const float> context, bool profile) {
  State& s=*state_;
  if (context.size_bytes()!=s.context_in.size())
    return failure("Qwen-Image DiT: context size differs from the recording",ErrorCode::validation);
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
