// Records the whole decoder as one batch and runs it.
#include "qwen-image/vae_gpu_state.hpp"
#include <algorithm>
#include <cstring>

namespace zero::qwen_image {
namespace {
// Output rows for one row of the input of up block `from`.
uint32_t upsampling(const VaeDecoder& v, size_t from) {
  uint32_t factor=1;
  for (size_t i=from;i<v.up.size();++i) factor*=v.up[i].resample.outputs?2u:1u;
  return factor;
}
// Rows that a strip needs on either side at the input of up block `from`, so that its own output rows come out as they
// would from the whole picture: what the convolutions behind it reach, counted back from the output.
uint32_t strip_margin(const VaeDecoder& v, size_t from) {
  uint32_t rows=v.head.kernel/2;
  for (size_t i=v.up.size();i-->from;) {
    const UpBlock& up=v.up[i];
    if (up.resample.outputs) rows=(rows+up.resample.kernel/2+1)/2;
    for (const auto& block:up.residual) rows+=block.first.kernel/2+block.second.kernel/2;
  }
  return rows;
}
// Strips begin at the first up block that narrows: its first residual block only reads its input, which the
// strips share. v.up.size() when there is none.
size_t split_block(const VaeDecoder& v) {
  size_t i=0;
  while (i<v.up.size() && !(v.up[i].residual.size() && v.up[i].residual.front().shortcut.outputs)) ++i;
  return i;
}
// The convolutions' values are nearly all of a decoder's memory.
void release_weights(VaeDecoder& v) {
  const auto drop=[](Conv& c) {
    std::vector<float>().swap(c.weight);
    std::vector<float>().swap(c.bias);
  };
  const auto both=[&](ResidualBlock& b) { drop(b.first); drop(b.second); drop(b.shortcut); };
  for (Conv* c:{&v.post_quant,&v.input,&v.to_qkv,&v.projection,&v.head}) drop(*c);
  both(v.middle_first); both(v.middle_second);
  for (UpBlock& up:v.up) {
    for (ResidualBlock& b:up.residual) both(b);
    drop(up.resample);
  }
}
}

Result<ZeBuffer*> VaeGpu::State::up_block(const VaeDecoder& v, size_t i, ZeBuffer* stream, Planes& shape, bool keep) {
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
    ZERO_ASSIGN(next,residual(name+'.'+std::to_string(j),up.residual[j],*stream,shape,keep && !j));
    stream=next;
  }
  if (!larger) return stream;
  ZERO_ASSIGN(nearest,prepare(name+".nearest",Prep::nearest,*stream,shape,{}));
  const Planes resampled{shape.channels,doubled.height,doubled.width};
  ZERO_CHECK(release(stream));
  ZERO_CHECK(convolve(name+".resample",up.resample,*nearest,resampled,*larger,true));
  ZERO_CHECK(release(nearest));
  shape=doubled;
  return larger;
}

Status VaeGpu::State::finish(const VaeDecoder& v, size_t from, ZeBuffer* stream, Planes shape, bool keep,
                             uint32_t skip, uint32_t rows, uint32_t row) {
  for (size_t i=from;i<v.up.size();++i) {
    ZERO_ASSIGN(next,up_block(v,i,stream,shape,keep && i==from));
    stream=next;
  }
  recording->set_section("head");
  ZERO_ASSIGN(head_in,prepare("head",Prep::norm_silu,*stream,shape,v.head_gamma));
  output={v.head.outputs,shape.height,shape.width};
  ZERO_CHECK(release(stream));
  ZERO_ASSIGN(made,acquire(output,4));
  image=made;
  ZERO_CHECK(convolve("head",v.head,*head_in,shape,*image,false));
  const ZeBuffer* from_rows=image;
  const ZeBuffer* to=&pixels;
  if (strip_count>1) {
    ZERO_ASSIGN(taken,view(*image,size_t(skip)*output.stride()*64,(size_t(rows)+2)*output.stride()*64));
    ZERO_ASSIGN(written,view(pixels,size_t(row)*output.width*4,size_t(rows)*output.width*4));
    from_rows=taken;
    to=written;
  }
  ZERO_CHECK(dispatch("vae_rgba",rgba,{(output.width+7)/8,rows,1},
      {*from_rows,*to,ZeArg::u32(output.width),ZeArg::u32(output.stride())}));
  // The next strip takes the same memory.
  return strip_count>1?release(image):Status{};
}

Status VaeGpu::State::record(const VaeDecoder& v) {
  Planes shape{v.latent_channels,latent_height,latent_width};
  views.clear();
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

  full={v.head.outputs,latent_height*upsampling(v,0),latent_width*upsampling(v,0)};
  ZERO_ASSIGN(host,ZeBuffer::create(*context,size_t(full.height)*full.width*4));
  pixels=std::move(host);
  // Where strips begin, and the rows of that block's input that one keeps.
  size_t split=strip_rows?split_block(v):v.up.size();
  const uint32_t scale=upsampling(v,split), kept=std::max(1u,strip_rows/scale);
  for (size_t i=0;i<split && i<v.up.size();++i) {
    ZERO_ASSIGN(next,up_block(v,i,stream,shape,false));
    stream=next;
  }
  if (split==v.up.size() || kept>=shape.height) {
    strip_count=1;
    return finish(v,split,stream,shape,false,0,full.height,0);
  }
  strip_count=(shape.height+kept-1)/kept;
  const uint32_t margin=strip_margin(v,split);
  for (uint32_t first=0;first<shape.height;first+=kept) {
    const uint32_t rows=std::min(kept,shape.height-first);
    const uint32_t top=std::min(margin,first), bottom=std::min(margin,shape.height-first-rows);
    const Planes window{shape.channels,top+rows+bottom,shape.width};
    // A window of rows is a range of the whole tensor, whose rows around it stand where a border would.
    ZERO_ASSIGN(part,view(*stream,size_t(first-top)*shape.stride()*64,window.values()*4));
    ZERO_CHECK(finish(v,split,part,window,true,top*scale,rows*scale,first*scale));
  }
  return release(stream);
}

Result<ZeBuffer*> VaeGpu::State::view(const ZeBuffer& whole, size_t offset, size_t bytes) {
  ZeBuffer& made=views.emplace_back();
  // A plan has no memory to take a view of.
  if (planning) return &made;
  ZERO_ASSIGN(part,ZeBuffer::view(whole,offset,bytes));
  made=std::move(part);
  return &made;
}

VaeGpu::VaeGpu() : state_(std::make_unique<State>()) {}
VaeGpu::~VaeGpu()=default;

Result<std::unique_ptr<VaeGpu>> VaeGpu::create(ZeContext& context, const std::string& directory, const VaeDecoder& v,
                                               uint32_t latent_height, uint32_t latent_width, uint32_t strip_rows) {
  return make(context,directory,v,nullptr,latent_height,latent_width,strip_rows);
}

Result<std::unique_ptr<VaeGpu>> VaeGpu::create(ZeContext& context, const std::string& directory, VaeDecoder&& v,
                                               uint32_t latent_height, uint32_t latent_width, uint32_t strip_rows) {
  return make(context,directory,v,&v,latent_height,latent_width,strip_rows);
}

Result<std::unique_ptr<VaeGpu>> VaeGpu::make(ZeContext& context, const std::string& directory, const VaeDecoder& v,
                                             VaeDecoder* given_up, uint32_t latent_height, uint32_t latent_width,
                                             uint32_t strip_rows) {
  if (!latent_height || !latent_width || latent_height>512 || latent_width>512 || v.image_channels!=4 ||
      !v.latent_channels || v.latent_channels%16 || v.mean.size()!=v.latent_channels ||
      v.deviation.size()!=v.latent_channels)
    return failure("Qwen-Image VAE: unsupported decoder or size",ErrorCode::unsupported);
  std::unique_ptr<VaeGpu> gpu(new VaeGpu);
  State& s=*gpu->state_;
  ZERO_CHECK(s.load(context,directory));
  s.latent_height=latent_height; s.latent_width=latent_width; s.latent_channels=v.latent_channels;
  s.strip_rows=strip_rows;
  ZERO_ASSIGN(noise,ZeBuffer::create(context,size_t(v.latent_channels)*latent_height*latent_width*4));
  s.noise=std::move(noise);
  // Every strip records the blocks behind the split again.
  const size_t strips=strip_rows?(size_t(latent_height)*upsampling(v,0)+strip_rows-1)/strip_rows:1;
  if (strips>256) return failure("Qwen-Image VAE: too many strips",ErrorCode::validation);
  ZERO_CHECK(s.record_twice([&] { return s.record(v); },static_cast<uint32_t>(512*strips),
                            [&] { if (given_up) release_weights(*given_up); }));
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
  if (state_->strip_count>1) return failure("Qwen-Image VAE: a picture in strips keeps no values",ErrorCode::unsupported);
  return state_->output_values();
}
uint32_t VaeGpu::strips() const { return state_->strip_count; }
uint32_t VaeGpu::height() const { return state_->full.height; }
uint32_t VaeGpu::width() const { return state_->full.width; }
size_t VaeGpu::device_bytes() const { return state_->device_bytes(); }
Result<ZeBatch::Times> VaeGpu::timings() const { return state_->recording->timings(); }
const ZeBatch& VaeGpu::batch() const { return *state_->recording; }
}
