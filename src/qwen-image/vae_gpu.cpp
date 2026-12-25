// Records the whole decoder as one batch and runs it.
#include "qwen-image/vae_gpu_state.hpp"
#include <cstring>

namespace zero::qwen_image {
Status VaeGpu::State::record(const VaeDecoder& v) {
  Planes shape{v.latent_channels,latent_height,latent_width};
  recording->set_section("input");
  ZERO_ASSIGN(mean,upload("mean",v.mean.data(),v.mean.size()*4));
  ZERO_ASSIGN(deviation,upload("deviation",v.deviation.data(),v.deviation.size()*4));
  ZERO_ASSIGN(z,acquire(shape,2));
  ZERO_CHECK(dispatch("vae_latent",latent,{(shape.width+7)/8,shape.height,shape.channels},{noise,*mean,*deviation,*z,ZeArg::u32(shape.width),ZeArg::u32(shape.height),ZeArg::u32(shape.stride()),
               ZeArg::u32(uint32_t(shape.plane()))}));
  const Planes quantized_shape{v.post_quant.outputs,shape.height,shape.width};
  ZERO_ASSIGN(quantized,acquire(quantized_shape,4));
  ZERO_CHECK(convolve("post_quant",v.post_quant,*z,shape,*quantized,false));
  ZERO_CHECK(release(z));
  ZERO_ASSIGN(entry,prepare("input",Prep::copy,*quantized,quantized_shape,{}));
  ZERO_CHECK(release(quantized));
  shape={v.input.outputs,shape.height,shape.width};
  ZERO_ASSIGN(x,acquire(shape,4));
  ZERO_CHECK(convolve("input",v.input,*entry,quantized_shape,*x,false));
  ZERO_CHECK(release(entry));
  recording->set_section("middle");
  ZERO_ASSIGN(before,residual("middle.0",v.middle_first,*x,shape));
  ZERO_CHECK(attend(v.attention_gamma,v.to_qkv,v.projection,*before,shape));
  ZERO_ASSIGN(stream,residual("middle.2",v.middle_second,*before,shape));

  for (size_t i=0;i<v.up.size();++i) {
    const UpBlock& up=v.up[i];
    const std::string name="up."+std::to_string(i);
    recording->set_section(name);
    const Planes start=shape;
    ZeBuffer* larger=nullptr;
    Planes doubled;
    // The shortcut reads the block's input, which the residual blocks overwrite: it goes first.
    if (up.resample.outputs) {
      const uint32_t outputs=up.resample.outputs;
      const size_t grid=size_t(outputs)*up.temporal*4;
      if (outputs%16 || grid%start.channels) return failure("Qwen-Image VAE: bad upsampling shortcut");
      doubled={outputs,start.height*2,start.width*2};
      ZERO_ASSIGN(made,acquire(doubled,4));
      larger=made;
      ZERO_CHECK(dispatch("vae_dup",dup,{doubled.width,doubled.height,doubled.groups()},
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
    ZERO_CHECK(release(stream));
    ZERO_CHECK(convolve(name+".resample",up.resample,*nearest,resampled,*larger,true));
    ZERO_CHECK(release(nearest));
    stream=larger;
    shape=doubled;
  }
  recording->set_section("head");
  ZERO_ASSIGN(head_in,prepare("head",Prep::norm_silu,*stream,shape,v.head_gamma));
  output={v.head.outputs,shape.height,shape.width};
  ZERO_CHECK(release(stream));
  ZERO_ASSIGN(made,acquire(output,4));
  image=made;
  ZERO_CHECK(convolve("head",v.head,*head_in,shape,*image,false));
  ZERO_ASSIGN(host,ZeBuffer::create(*context,size_t(output.height)*output.width*4));
  pixels=std::move(host);
  return dispatch("vae_rgba",rgba,{(output.width+7)/8,output.height,1},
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
  ZERO_CHECK(s.load(context,directory));
  s.latent_height=latent_height; s.latent_width=latent_width; s.latent_channels=v.latent_channels;
  ZERO_ASSIGN(noise,ZeBuffer::create(context,size_t(v.latent_channels)*latent_height*latent_width*4));
  s.noise=std::move(noise);
  ZERO_CHECK(s.record_twice([&] { return s.record(v); }));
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

Result<std::vector<float>> VaeGpu::values() const { return state_->output_values(); }
uint32_t VaeGpu::height() const { return state_->output.height; }
uint32_t VaeGpu::width() const { return state_->output.width; }
size_t VaeGpu::device_bytes() const { return state_->device_bytes(); }
Result<ZeBatch::Times> VaeGpu::timings() const { return state_->recording->timings(); }
const ZeBatch& VaeGpu::batch() const { return *state_->recording; }
}
