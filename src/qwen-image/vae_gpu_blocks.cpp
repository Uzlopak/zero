// The dispatches of the building blocks of both directions.
#include "qwen-image/vae_gpu_state.hpp"
#include <algorithm>
#include <array>
#include <cmath>

namespace zero::qwen_image {
Status VaeRecorder::load(ZeContext& in, const std::string& directory) {
  context=&in;
  constexpr std::array<const char*,kernels> names{"vae_conv","vae_prep","vae_dup","vae_latent","vae_rgba",
      "vae_attn_pack","vae_attn_scores","vae_softmax","vae_attn_values","vae_border","vae_conv_prep","vae_down",
      "vae_prep_down","vae_conv_down"};
  for (const char* name:names) {
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(in,directory,name));
    loaded.push_back(std::move(kernel));
  }
  return {};
}

Result<std::vector<float>> VaeRecorder::output_values() const {
  if (!image) return failure("Qwen-Image VAE: nothing was recorded");
  std::vector<float> blocked(output.values());
  ZERO_CHECK(context->copy(blocked.data(),image->mapped(),blocked.size()*4));
  return from_planes(output,blocked);
}

size_t VaeRecorder::device_bytes() const {
  size_t total=activations->reserved();
  for (const auto& [name,buffer]:buffers) total+=buffer.size();
  return total;
}

Result<ZeBuffer*> VaeRecorder::device(const std::string& name, size_t bytes) {
  if (const auto found=buffers.find(name);found!=buffers.end()) return &found->second;
  ZERO_ASSIGN(buffer,ZeBuffer::create(*context,bytes,ZeMemory::device));
  return &buffers.emplace(name,std::move(buffer)).first->second;
}

Result<ZeBuffer*> VaeRecorder::upload(const std::string& name, const void* source, size_t bytes) {
  const bool present=buffers.contains(name);
  ZERO_ASSIGN(buffer,device(name,bytes));
  if (!present) ZERO_CHECK(context->copy(buffer->mapped(),source,bytes));
  return buffer;
}

Result<std::array<ZeBuffer*,2>> VaeRecorder::conv_weights(const std::string& name, const Conv& c) {
  const std::string weight=name+".weight", bias=name+".bias";
  if (const auto found=buffers.find(weight);found!=buffers.end()) return std::array{&found->second,&buffers.at(bias)};
  ZERO_ASSIGN(packed,pack_conv(c));
  ZERO_ASSIGN(weights,upload(weight,packed.weights.data(),packed.weights.size()*sizeof(_Float16)));
  ZERO_ASSIGN(biases,upload(bias,packed.bias.data(),packed.bias.size()*sizeof(float)));
  return std::array{weights,biases};
}

Status VaeRecorder::convolve(const std::string& name, const Conv& c, const ZeBuffer& x, const Planes& in,
                               ZeBuffer& y, bool add) {
  if (c.inputs!=in.channels) return failure("Qwen-Image VAE: block input width differs",ErrorCode::validation);
  ZERO_ASSIGN(packed,conv_weights(name,c));
  const uint32_t tiles=(c.outputs+15)/16;
  const ConvGrid split=conv_grid(in.height,in.width,tiles);
  return dispatch("vae_conv",conv,split.groups,
      {x,*packed[0],*packed[1],y,ZeArg::u32(in.width),ZeArg::u32(in.height),ZeArg::u32(in.plane()),ZeArg::u32(in.groups()),
       ZeArg::u32(tiles),ZeArg::u32(c.kernel),ZeArg::u32(add),ZeArg::u32(split.chunk)},ConvGrid::threads*8);
}

Result<ZeBuffer*> VaeRecorder::prepare(const std::string& name, Prep mode, const ZeBuffer& x, const Planes& in,
                                         std::span<const float> gamma) {
  const uint32_t scale=mode==Prep::nearest?2:1;
  const Planes out{in.channels,in.height*scale,in.width*scale};
  const bool normed=mode==Prep::norm || mode==Prep::norm_silu;
  if (normed && (gamma.size()!=in.channels || in.channels%16))
    return failure("Qwen-Image VAE: normalization width differs",ErrorCode::validation);
  const ZeBuffer* weights=&x;  // unused without a norm
  if (normed) { ZERO_ASSIGN(uploaded,upload(name+".gamma",gamma.data(),gamma.size_bytes())); weights=uploaded; }
  ZERO_ASSIGN(y,acquire(out,2));
  ZERO_CHECK(dispatch("vae_prep",prep,{(out.width+9)/8,out.height+2,1},
      {x,*weights,*y,ZeArg::u32(out.width),ZeArg::u32(out.height),ZeArg::u32(in.groups()),
       ZeArg::u32(static_cast<uint32_t>(mode))}));
  return y;
}

Result<ZeBuffer*> VaeRecorder::convolve_prepared(const std::string& name, const Conv& c, const ZeBuffer& x, const Planes& in,
                                                   const std::string& next, std::span<const float> gamma) {
  const Planes out{c.outputs,in.height,in.width};
  if (!fuses(in,c.outputs)) {
    ZERO_ASSIGN(middle,acquire(out,4));
    ZERO_CHECK(convolve(name,c,x,in,*middle,false));
    ZERO_ASSIGN(y,prepare(next,Prep::norm_silu,*middle,out,gamma));
    ZERO_CHECK(release(middle));
    return y;
  }
  if (c.inputs!=in.channels) return failure("Qwen-Image VAE: block input width differs",ErrorCode::validation);
  if (gamma.size()!=c.outputs) return failure("Qwen-Image VAE: normalization width differs",ErrorCode::validation);
  ZERO_ASSIGN(packed,conv_weights(name,c));
  ZERO_ASSIGN(scale,upload(next+".gamma",gamma.data(),gamma.size_bytes()));
  ZERO_ASSIGN(y,acquire(out,2));
  const FusedGrid split=fused_grid(in.height,in.width,out.groups());
  ZERO_CHECK(dispatch("vae_conv_prep",conv_prep,split.groups,
      {x,*packed[0],*packed[1],*y,*scale,ZeArg::u32(in.width),ZeArg::u32(in.height),ZeArg::u32(in.plane()),ZeArg::u32(in.groups()),
       ZeArg::u32(out.groups()),ZeArg::u32(c.kernel),ZeArg::u32(split.blocks),ZeArg::u32(split.chunk)},ConvGrid::threads*8));
  // vae_conv_prep leaves the border as the buffer's last user left it.
  ZERO_CHECK(dispatch("vae_border",border,
      {(std::max(out.width+2,out.height)+7)/8,out.groups(),1},
      {*y,ZeArg::u32(out.width),ZeArg::u32(out.height),ZeArg::u32(out.stride()),ZeArg::u32(uint32_t(out.plane()))}));
  return y;
}

Result<ZeBuffer*> VaeRecorder::residual(const std::string& name, const ResidualBlock& block, ZeBuffer& x,
                                          Planes& shape, bool keep) {
  const Planes out{block.first.outputs,shape.height,shape.width};
  ZERO_ASSIGN(entry,prepare(name+".in",Prep::norm_silu,x,shape,block.gamma_in));
  ZERO_ASSIGN(second,convolve_prepared(name+".first",block.first,*entry,shape,name+".out",block.gamma_out));
  ZERO_CHECK(release(entry));
  ZeBuffer* stream=&x;
  if (block.shortcut.outputs) {
    ZERO_ASSIGN(plain,prepare(name+".plain",Prep::copy,x,shape,{}));
    ZERO_ASSIGN(widened,acquire(out,4));
    ZERO_CHECK(convolve(name+".shortcut",block.shortcut,*plain,shape,*widened,false));
    ZERO_CHECK(release(plain));
    if (!keep) ZERO_CHECK(release(&x));
    stream=widened;
  }
  ZERO_CHECK(convolve(name+".second",block.second,*second,out,*stream,true));
  ZERO_CHECK(release(second));
  shape=out;
  return stream;
}

Status VaeRecorder::attend(std::span<const float> gamma, const Conv& to_qkv, const Conv& projection, ZeBuffer& x,
                           const Planes& shape) {
  const uint32_t wide=(shape.width+7)/8*8, tokens=shape.height*wide, tiles=tokens/8, key_groups=(tiles+1)/2;
  const uint32_t groups=shape.groups();
  const Planes qkv_shape{3*shape.channels,shape.height,shape.width};
  ZERO_ASSIGN(normed,prepare("attention",Prep::norm,x,shape,gamma));
  // Its padding columns are read and must stay zero, so it is not from the shared buffers.
  ZERO_ASSIGN(qkv,device("qkv",qkv_shape.values()*4));
  ZERO_CHECK(convolve("attention.qkv",to_qkv,*normed,shape,*qkv,false));
  ZERO_CHECK(release(normed));
  ZERO_ASSIGN(q,device("q",size_t(tiles)*groups*128*2));
  ZERO_ASSIGN(k,device("k",size_t(tiles)*groups*64*4));
  ZERO_ASSIGN(value,device("v",size_t(key_groups)*groups*256*2));
  // Every score is written before it is read, so it takes its turn in the shared memory.
  ZERO_ASSIGN(score,activations->take(size_t(tokens)*tokens*4));
  ZERO_ASSIGN(p,device("p",size_t(tiles)*key_groups*128*2));
  ZERO_CHECK(dispatch("vae_attn_pack",pack,{tiles,groups,1},
      {*qkv,*q,*k,*value,ZeArg::u32(wide),ZeArg::u32(qkv_shape.stride()),ZeArg::u32(qkv_shape.plane()),
       ZeArg::u32(groups)}));
  // The query tiles go in blocks, so that the key tiles a block reads stay in the cache: grid x is a block of
  // sixteens, z the pass, and the kernel finds its tiles from x + z * the block width. At most 18 sixteens a pass.
  const uint32_t sixteens=(tiles+15)/16, passes=(sixteens+17)/18;
  ZERO_CHECK(dispatch("vae_attn_scores",scores,{(sixteens+passes-1)/passes,(tiles+7)/8,passes},
      {*q,*k,*score,ZeArg::u32(tiles),ZeArg::u32(groups),ZeArg::f32(1.0f/std::sqrt(float(shape.channels)))},64));
  ZERO_CHECK(dispatch("vae_softmax",softmax,{tokens,1,1},
      {*score,*p,ZeArg::u32(tokens),ZeArg::u32(wide),ZeArg::u32(shape.width)}));
  ZERO_CHECK(release(score));
  ZERO_ASSIGN(mixed,acquire(shape,2));
  // Two threads a group take two channel groups and, each, two query tiles. The kernel counts the tiles as grid x times
  // grid z, so the block width must divide them; 32 keeps a block's weights in the cache.
  uint32_t block=std::min(tiles,32u);
  while (tiles%block) --block;
  ZERO_CHECK(dispatch("vae_attn_values",values,{block,(groups+1)/2,tiles/block},
      {*p,*value,*mixed,ZeArg::u32(key_groups),ZeArg::u32(groups),ZeArg::u32(wide),ZeArg::u32(shape.width),
       ZeArg::u32(shape.stride()),ZeArg::u32(uint32_t(shape.plane()))},16));
  ZERO_CHECK(convolve("attention.projection",projection,*mixed,shape,x,true));
  ZERO_CHECK(release(mixed));
  return {};
}
}
