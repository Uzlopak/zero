// Records the whole decoder as one batch and runs it.
#include "qwen-image/vae_gpu_state.hpp"
#include <array>
#include <cstring>

namespace zero::qwen_image {
Status VaeGpu::State::record(const VaeDecoder& v) {
  Planes shape{v.latent_channels,latent_height,latent_width};
  ZERO_ASSIGN(mean,upload("mean",v.mean.data(),v.mean.size()*4));
  ZERO_ASSIGN(deviation,upload("deviation",v.deviation.data(),v.deviation.size()*4));
  ZERO_ASSIGN(z,tensor("half",shape,2));
  ZERO_CHECK(recording->add("vae_latent",loaded[latent].kernel,{(shape.width+7)/8,shape.height,shape.channels},
      {8,1,1},{noise,*mean,*deviation,*z,ZeArg::u32(shape.width),ZeArg::u32(shape.height),ZeArg::u32(shape.stride()),
               ZeArg::u32(uint32_t(shape.plane()))}));
  const Planes quantized_shape{v.post_quant.outputs,shape.height,shape.width};
  ZERO_ASSIGN(quantized,tensor("quantized",quantized_shape,4));
  ZERO_CHECK(convolve("post_quant",v.post_quant,*z,shape,*quantized,false));
  ZERO_ASSIGN(entry,prepare("input",Prep::copy,*quantized,quantized_shape,{}));
  shape={v.input.outputs,shape.height,shape.width};
  ZERO_ASSIGN(x,tensor("stream",shape,4));
  ZERO_CHECK(convolve("input",v.input,*entry,quantized_shape,*x,false));
  ZERO_ASSIGN(before,residual("middle.0",v.middle_first,*x,shape));
  ZERO_CHECK(attend(v,*before,shape));
  ZERO_ASSIGN(stream,residual("middle.2",v.middle_second,*before,shape));

  for (size_t i=0;i<v.up.size();++i) {
    const UpBlock& up=v.up[i];
    const std::string name="up."+std::to_string(i);
    const Planes start=shape;
    ZeBuffer* larger=nullptr;
    Planes doubled;
    // The shortcut reads the block's input, which the residual blocks overwrite: it goes first.
    if (up.resample.outputs) {
      const uint32_t outputs=up.resample.outputs;
      const size_t grid=size_t(outputs)*up.temporal*4;
      if (outputs%16 || grid%start.channels) return failure("Qwen-Image VAE: bad upsampling shortcut");
      doubled={outputs,start.height*2,start.width*2};
      ZERO_ASSIGN(made,tensor("stream",doubled,4));
      larger=made;
      ZERO_CHECK(recording->add("vae_dup",loaded[dup].kernel,{doubled.width,doubled.height,doubled.groups()},{8,1,1},
          {*stream,*larger,ZeArg::u32(start.stride()),ZeArg::u32(uint32_t(start.plane())),ZeArg::u32(doubled.stride()),
           ZeArg::u32(uint32_t(doubled.plane())),ZeArg::u32(up.temporal),
           ZeArg::u32(static_cast<uint32_t>(grid/start.channels))}));
    }
    for (size_t j=0;j<up.residual.size();++j) {
      ZERO_ASSIGN(next,residual(name+'.'+std::to_string(j),up.residual[j],*stream,shape));
      stream=next;
    }
    if (!larger) continue;
    ZERO_ASSIGN(nearest,prepare(name+".nearest",Prep::nearest,*stream,shape,{}));
    const Planes resampled{shape.channels,doubled.height,doubled.width};
    ZERO_CHECK(convolve(name+".resample",up.resample,*nearest,resampled,*larger,true));
    stream=larger;
    shape=doubled;
  }
  ZERO_ASSIGN(head_in,prepare("head",Prep::norm_silu,*stream,shape,v.head_gamma));
  output={v.head.outputs,shape.height,shape.width};
  ZERO_ASSIGN(image,tensor("image",output,4));
  output_buffer="image:"+std::to_string(output.channels)+'x'+std::to_string(output.height)+'x'+
                std::to_string(output.width);
  ZERO_CHECK(convolve("head",v.head,*head_in,shape,*image,false));
  ZERO_ASSIGN(host,ZeBuffer::create(*context,size_t(output.height)*output.width*4));
  pixels=std::move(host);
  return recording->add("vae_rgba",loaded[rgba].kernel,{(output.width+7)/8,output.height,1},{8,1,1},
      {*image,pixels,ZeArg::u32(output.width),ZeArg::u32(output.stride())});
}

VaeGpu::VaeGpu() : state_(std::make_unique<State>()) {}
VaeGpu::~VaeGpu()=default;

Result<std::unique_ptr<VaeGpu>> VaeGpu::create(ZeContext& context, const std::string& directory, const VaeDecoder& v,
                                               uint32_t latent_height, uint32_t latent_width) {
  if (!latent_height || !latent_width || latent_height>512 || latent_width>512 || v.image_channels!=4 ||
      !v.latent_channels || v.latent_channels%16 || v.mean.size()!=v.latent_channels ||
      v.deviation.size()!=v.latent_channels)
    return failure("Qwen-Image VAE: unsupported decoder or size",ErrorCode::unsupported);
  std::unique_ptr<VaeGpu> gpu(new VaeGpu);
  State& s=*gpu->state_;
  s.context=&context;
  s.latent_height=latent_height; s.latent_width=latent_width; s.latent_channels=v.latent_channels;
  constexpr std::array<const char*,State::kernels> names{"vae_conv","vae_prep","vae_dup","vae_latent","vae_rgba",
      "vae_attn_pack","vae_attn_scores","vae_softmax","vae_attn_values"};
  for (const char* name:names) {
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,name));
    s.loaded.push_back(std::move(kernel));
  }
  ZERO_ASSIGN(noise,ZeBuffer::create(context,size_t(v.latent_channels)*latent_height*latent_width*4));
  s.noise=std::move(noise);
  ZERO_ASSIGN(batch,ZeBatch::create(context,512));
  s.recording.emplace(std::move(batch));
  ZERO_CHECK(s.record(v));
  ZERO_CHECK(s.recording->prepare());
  return gpu;
}

Result<std::vector<uint8_t>> VaeGpu::decode(std::span<const float> values, bool profile) {
  State& s=*state_;
  if (values.size_bytes()!=s.noise.size())
    return failure("Qwen-Image VAE: latent size differs from the recording",ErrorCode::validation);
  std::memcpy(s.noise.mapped(),values.data(),values.size_bytes());
  ZERO_CHECK(s.recording->run(profile));
  const auto* bytes=s.pixels.data<uint8_t>();
  return std::vector<uint8_t>(bytes,bytes+s.pixels.size());
}

Result<std::vector<float>> VaeGpu::values() const {
  State& s=*state_;
  const auto found=s.buffers.find(s.output_buffer);
  if (found==s.buffers.end()) return failure("Qwen-Image VAE: nothing was recorded");
  std::vector<float> blocked(s.output.values());
  ZERO_CHECK(s.context->copy(blocked.data(),found->second.mapped(),blocked.size()*4));
  return from_planes(s.output,blocked);
}

uint32_t VaeGpu::height() const { return state_->output.height; }
uint32_t VaeGpu::width() const { return state_->output.width; }
size_t VaeGpu::device_bytes() const {
  size_t total=0;
  for (const auto& [name,buffer]:state_->buffers) total+=buffer.size();
  return total;
}
Result<ZeBatch::Times> VaeGpu::timings() const { return state_->recording->timings(); }
const ZeBatch& VaeGpu::batch() const { return *state_->recording; }
}
