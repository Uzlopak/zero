// Records the whole encoder as one batch and runs it.
#include "qwen-image/vae_gpu_state.hpp"
#include <algorithm>

namespace zero::qwen_image {
struct VaeEncoderGpu::State : VaeRecorder {
  uint32_t height{}, width{};
  ZeBuffer picture;  // shared: the first convolution's FP16 input
  [[nodiscard]] Status record(const VaeEncoder&, const Conv& input, const Conv& moments);
  // y = the means of the 2x2 squares of x (vae_down, step 0), the shortcut around a halving block.
  [[nodiscard]] Status halve(const ZeBuffer& x, const Planes& in, ZeBuffer& y, const Planes& out, uint32_t temporal) {
    return dispatch("vae_down",down,{(out.width+7)/8,out.height,out.groups()},
        {x,y,ZeArg::u32(in.stride()),ZeArg::u32(in.plane()),ZeArg::u32(out.stride()),ZeArg::u32(out.plane()),
         ZeArg::u32(temporal),ZeArg::u32(0)});
  }
  [[nodiscard]] Status add_halved(const std::string& name, const Conv&, const ZeBuffer& x, const Planes& in,
                                  ZeBuffer& y, const Planes& out);
};

// y += the 3x3 convolution of x with stride 2, padded below and to the right, x and y FP32. vae_prep_down writes its FP16
// input with the even and the odd columns apart, so that each column tap of vae_conv_down reads neighbouring pixels.
Status VaeEncoderGpu::State::add_halved(const std::string& name, const Conv& c, const ZeBuffer& x, const Planes& in,
                                        ZeBuffer& y, const Planes& out) {
  if (c.kernel!=3 || c.inputs!=in.channels || c.outputs!=out.channels || in.channels%16 ||
      in.height!=out.height*2 || in.width!=out.width*2)
    return failure("Qwen-Image VAE: unsupported downsampling convolution",ErrorCode::unsupported);
  ZERO_ASSIGN(packed,pack_conv(c));
  ZERO_ASSIGN(weights,upload(name+".weight",packed.weights.data(),packed.weights.size()*sizeof(_Float16)));
  ZERO_ASSIGN(bias,upload(name+".bias",packed.bias.data(),packed.bias.size()*sizeof(float)));
  // Columns a row of a group: `odd` even ones, the picture's and at least one zero, then the odd ones; both in eights.
  const uint32_t odd=(out.width/8+1)*8, stride=odd+(out.width+7)/8*8;
  ZERO_ASSIGN(split,activations->take(size_t(in.height+2)*in.groups()*stride*32));
  ZERO_CHECK(dispatch("vae_prep_down",prep_down,{odd/8,in.height+2,in.groups()},
      {x,*split,ZeArg::u32(out.width),ZeArg::u32(in.height),ZeArg::u32(in.groups()),ZeArg::u32(in.plane()),
       ZeArg::u32(odd),ZeArg::u32(stride)}));
  const ConvGrid grid=conv_grid(out.height,out.width,out.groups());
  ZERO_CHECK(dispatch("vae_conv_down",conv_down,grid.groups,
      {*split,*weights,*bias,y,ZeArg::u32(out.width),ZeArg::u32(out.height),ZeArg::u32(stride),ZeArg::u32(in.groups()),
       ZeArg::u32(out.groups()),ZeArg::u32(odd),ZeArg::u32(out.plane()),ZeArg::u32(grid.chunk)},ConvGrid::threads*8));
  return release(split);
}

namespace {
Conv identity(uint32_t channels) {
  Conv c{channels,channels,1,std::vector<float>(size_t(channels)*channels,0.0f),std::vector<float>(channels,0.0f)};
  for (size_t i=0;i<channels;++i) c.weight[i*channels+i]=1.0f;
  return c;
}

// The convolution kernel takes inputs in groups of 16; the picture has four.
Conv widened(const Conv& c) {
  Conv out{c.outputs,(c.inputs+15)/16*16,c.kernel,{},c.bias};
  const size_t taps=size_t(c.kernel)*c.kernel;
  out.weight.assign(size_t(out.outputs)*out.inputs*taps,0.0f);
  for (size_t o=0;o<c.outputs;++o)
    std::copy_n(c.weight.begin()+std::ptrdiff_t(o*c.inputs*taps),c.inputs*taps,out.weight.begin()+std::ptrdiff_t(o*out.inputs*taps));
  return out;
}

// The means alone, with the latent's normalization in the weights.
Conv normalized(const VaeEncoder& v) {
  Conv out{v.latent_channels,v.quant.inputs,v.quant.kernel,{},{}};
  const size_t row=size_t(v.quant.inputs)*v.quant.kernel*v.quant.kernel;
  for (size_t o=0;o<out.outputs;++o) {
    for (size_t i=0;i<row;++i) out.weight.push_back(v.quant.weight[o*row+i]/v.deviation[o]);
    out.bias.push_back((v.quant.bias[o]-v.mean[o])/v.deviation[o]);
  }
  return out;
}
}

Status VaeEncoderGpu::State::record(const VaeEncoder& v, const Conv& input, const Conv& moments) {
  Planes shape{v.input.outputs,height,width};
  recording->set_section("input");
  ZERO_ASSIGN(stream,acquire(shape,4));
  ZERO_CHECK(convolve("input",input,picture,{input.inputs,height,width},*stream,false));
  for (size_t i=0;i<v.down.size();++i) {
    const DownBlock& block=v.down[i];
    const std::string name="down."+std::to_string(i);
    recording->set_section(name);
    const Planes start=shape;
    const uint32_t outputs=block.residual.back().first.outputs;
    const bool halves=block.resample.outputs!=0;
    // The shortcut reads the block's input, which the residual blocks overwrite: it goes first.
    ZeBuffer* shortcut=nullptr;
    const Planes smaller{outputs,start.height/2,start.width/2};
    if (halves) {
      if (start.channels*block.temporal!=outputs || outputs%16)
        return failure("Qwen-Image VAE: unsupported downsampling shortcut",ErrorCode::unsupported);
      ZERO_ASSIGN(made,acquire(smaller,4));
      shortcut=made;
      ZERO_CHECK(halve(*stream,start,*shortcut,smaller,block.temporal));
    } else {
      if (start.channels!=outputs) return failure("Qwen-Image VAE: unsupported shortcut",ErrorCode::unsupported);
      ZERO_ASSIGN(made,prepare(name+".shortcut",Prep::copy,*stream,start,{}));
      shortcut=made;
    }
    for (size_t j=0;j<block.residual.size();++j) {
      ZERO_ASSIGN(next,residual(name+'.'+std::to_string(j),block.residual[j],*stream,shape));
      stream=next;
    }
    if (halves) {
      ZERO_CHECK(add_halved(name+".resample",block.resample,*stream,shape,*shortcut,smaller));
      ZERO_CHECK(release(stream));
      stream=shortcut;
      shape=smaller;
    } else {
      ZERO_CHECK(convolve(name+".identity",identity(outputs),*shortcut,shape,*stream,true));
      ZERO_CHECK(release(shortcut));
    }
  }
  recording->set_section("middle");
  ZERO_ASSIGN(before,residual("middle.0",v.middle_first,*stream,shape));
  ZERO_CHECK(attend(v.attention_gamma,v.to_qkv,v.projection,*before,shape));
  ZERO_ASSIGN(after,residual("middle.2",v.middle_second,*before,shape));
  recording->set_section("head");
  ZERO_ASSIGN(head_in,prepare("head",Prep::norm_silu,*after,shape,v.head_gamma));
  ZERO_CHECK(release(after));
  const Planes head_shape{v.head.outputs,shape.height,shape.width};
  ZERO_ASSIGN(head,acquire(head_shape,4));
  ZERO_CHECK(convolve("head",v.head,*head_in,shape,*head,false));
  ZERO_CHECK(release(head_in));
  ZERO_ASSIGN(quant_in,prepare("quant",Prep::copy,*head,head_shape,{}));
  ZERO_CHECK(release(head));
  output={v.latent_channels,shape.height,shape.width};
  ZERO_ASSIGN(made,acquire(output,4));
  image=made;
  ZERO_CHECK(convolve("quant",moments,*quant_in,head_shape,*image,false));
  return release(quant_in);
}

VaeEncoderGpu::VaeEncoderGpu() : state_(std::make_unique<State>()) {}
VaeEncoderGpu::~VaeEncoderGpu()=default;

Result<std::unique_ptr<VaeEncoderGpu>> VaeEncoderGpu::create(ZeContext& context, const std::string& directory, const VaeEncoder& v,
                                                             uint32_t height, uint32_t width) {
  uint32_t reduction=1;
  for (const DownBlock& block:v.down) {
    if (block.residual.empty()) return failure("Qwen-Image VAE: a downsampling stage without blocks",ErrorCode::validation);
    if (block.resample.outputs) reduction*=2;
  }
  if (!height || !width || height>4096 || width>4096 || height%reduction || width%reduction || v.image_channels!=4 ||
      !v.latent_channels || v.latent_channels%16 || v.mean.size()!=v.latent_channels || v.deviation.size()!=v.latent_channels ||
      v.quant.outputs!=2*v.latent_channels)
    return failure("Qwen-Image VAE: unsupported encoder or size",ErrorCode::unsupported);
  std::unique_ptr<VaeEncoderGpu> gpu(new VaeEncoderGpu);
  State& s=*gpu->state_;
  ZERO_CHECK(s.load(context,directory));
  s.height=height; s.width=width;
  ZERO_ASSIGN(picture,ZeBuffer::create(context,Planes{16,height,width}.values()*2));
  s.picture=std::move(picture);
  const Conv input=widened(v.input), moments=normalized(v);
  ZERO_CHECK(s.record_twice([&] { return s.record(v,input,moments); }));
  return gpu;
}

Result<std::vector<float>> VaeEncoderGpu::encode(std::span<const uint8_t> rgba, bool profile) {
  State& s=*state_;
  const Planes shape{16,s.height,s.width};
  if (rgba.size()!=size_t(s.height)*s.width*4)
    return failure("Qwen-Image VAE: picture size differs from the recording",ErrorCode::validation);
  auto* to=s.picture.data<_Float16>();
  std::fill_n(to,shape.values(),_Float16(0));
  for (uint32_t y=0;y<s.height;++y)
    for (uint32_t x=0;x<s.width;++x)
      for (uint32_t c=0;c<4;++c)
        to[shape.index(c,y,x)]=_Float16(float(rgba[(size_t(y)*s.width+x)*4+c])/127.5f-1.0f);
  ZERO_CHECK(s.recording->run(profile));
  return s.output_values();
}

size_t VaeEncoderGpu::device_bytes() const { return state_->device_bytes(); }
const ZeBatch& VaeEncoderGpu::batch() const { return *state_->recording; }
}
