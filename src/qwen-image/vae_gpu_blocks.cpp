// The dispatches of the decoder's building blocks.
#include "qwen-image/vae_gpu_state.hpp"
#include <cmath>

namespace zero::qwen_image {
Result<ZeBuffer*> VaeGpu::State::device(const std::string& name, size_t bytes) {
  if (const auto found=buffers.find(name);found!=buffers.end()) return &found->second;
  ZERO_ASSIGN(buffer,ZeBuffer::create(*context,bytes,ZeMemory::device));
  return &buffers.emplace(name,std::move(buffer)).first->second;
}

Result<ZeBuffer*> VaeGpu::State::tensor(const char* role, const Planes& p, uint32_t bytes_per_value) {
  return device(std::string(role)+':'+std::to_string(p.channels)+'x'+std::to_string(p.height)+'x'+
                std::to_string(p.width),p.values()*bytes_per_value);
}

Result<ZeBuffer*> VaeGpu::State::upload(const std::string& name, const void* source, size_t bytes) {
  const bool present=buffers.contains(name);
  ZERO_ASSIGN(buffer,device(name,bytes));
  if (!present) ZERO_CHECK(context->copy(buffer->mapped(),source,bytes));
  return buffer;
}

Status VaeGpu::State::convolve(const std::string& name, const Conv& c, const ZeBuffer& x, const Planes& in,
                               ZeBuffer& y, bool add) {
  if (c.inputs!=in.channels) return failure("Qwen-Image VAE: block input width differs",ErrorCode::validation);
  ZERO_ASSIGN(packed,pack_conv(c));
  ZERO_ASSIGN(weights,upload(name+".weight",packed.weights.data(),packed.weights.size()*sizeof(_Float16)));
  ZERO_ASSIGN(bias,upload(name+".bias",packed.bias.data(),packed.bias.size()*sizeof(float)));
  return recording->add("vae_conv",loaded[conv].kernel,{(in.width+31)/32,in.height,(c.outputs+15)/16},{8,1,1},
      {x,*weights,*bias,y,ZeArg::u32(in.width),ZeArg::u32(in.stride()),ZeArg::u32(uint32_t(in.plane())),
       ZeArg::u32(in.groups()),ZeArg::u32(c.kernel),ZeArg::u32(add)});
}

Result<ZeBuffer*> VaeGpu::State::prepare(const std::string& name, Prep mode, const ZeBuffer& x, const Planes& in,
                                         std::span<const float> gamma) {
  const uint32_t scale=mode==Prep::nearest?2:1;
  const Planes out{in.channels,in.height*scale,in.width*scale};
  const bool normed=mode==Prep::norm || mode==Prep::norm_silu;
  if (normed && (gamma.size()!=in.channels || in.channels%16))
    return failure("Qwen-Image VAE: normalization width differs",ErrorCode::validation);
  const ZeBuffer* weights=&x;  // unused without a norm
  if (normed) { ZERO_ASSIGN(uploaded,upload(name+".gamma",gamma.data(),gamma.size_bytes())); weights=uploaded; }
  ZERO_ASSIGN(y,tensor("half",out,2));
  ZERO_CHECK(recording->add("vae_prep",loaded[prep].kernel,{(out.width+7)/8,out.height,1},{8,1,1},
      {x,*weights,*y,ZeArg::u32(out.width),ZeArg::u32(in.stride()),ZeArg::u32(uint32_t(in.plane())),
       ZeArg::u32(out.stride()),ZeArg::u32(uint32_t(out.plane())),ZeArg::u32(in.groups()),
       ZeArg::u32(static_cast<uint32_t>(mode))}));
  return y;
}

Result<ZeBuffer*> VaeGpu::State::residual(const std::string& name, const ResidualBlock& block, ZeBuffer& x,
                                          Planes& shape) {
  const Planes out{block.first.outputs,shape.height,shape.width};
  ZERO_ASSIGN(entry,prepare(name+".in",Prep::norm_silu,x,shape,block.gamma_in));
  ZERO_ASSIGN(middle,tensor("middle",out,4));
  ZERO_CHECK(convolve(name+".first",block.first,*entry,shape,*middle,false));
  ZeBuffer* stream=&x;
  if (block.shortcut.outputs) {
    ZERO_ASSIGN(plain,prepare(name+".plain",Prep::copy,x,shape,{}));
    ZERO_ASSIGN(widened,tensor("stream",out,4));
    ZERO_CHECK(convolve(name+".shortcut",block.shortcut,*plain,shape,*widened,false));
    stream=widened;
  }
  ZERO_ASSIGN(second,prepare(name+".out",Prep::norm_silu,*middle,out,block.gamma_out));
  ZERO_CHECK(convolve(name+".second",block.second,*second,out,*stream,true));
  shape=out;
  return stream;
}

Status VaeGpu::State::attend(const VaeDecoder& v, ZeBuffer& x, const Planes& shape) {
  const uint32_t wide=(shape.width+7)/8*8, tokens=shape.height*wide, tiles=tokens/8, key_groups=(tiles+1)/2;
  const uint32_t groups=shape.groups();
  const Planes qkv_shape{3*shape.channels,shape.height,shape.width};
  ZERO_ASSIGN(normed,prepare("attention",Prep::norm,x,shape,v.attention_gamma));
  ZERO_ASSIGN(qkv,tensor("qkv",qkv_shape,4));
  ZERO_CHECK(convolve("attention.qkv",v.to_qkv,*normed,shape,*qkv,false));
  ZERO_ASSIGN(q,device("q",size_t(tiles)*groups*128*2));
  ZERO_ASSIGN(k,device("k",size_t(tiles)*groups*64*4));
  ZERO_ASSIGN(value,device("v",size_t(key_groups)*groups*256*2));
  ZERO_ASSIGN(score,device("scores",size_t(tokens)*tokens*4));
  ZERO_ASSIGN(p,device("p",size_t(tiles)*key_groups*128*2));
  ZERO_CHECK(recording->add("vae_attn_pack",loaded[pack].kernel,{tiles,groups,1},{8,1,1},
      {*qkv,*q,*k,*value,ZeArg::u32(wide),ZeArg::u32(shape.stride()),ZeArg::u32(uint32_t(shape.plane())),
       ZeArg::u32(groups)}));
  ZERO_CHECK(recording->add("vae_attn_scores",loaded[scores].kernel,{tiles,tiles,1},{8,1,1},
      {*q,*k,*score,ZeArg::u32(tiles),ZeArg::u32(groups),ZeArg::f32(1.0f/std::sqrt(float(shape.channels)))}));
  ZERO_CHECK(recording->add("vae_softmax",loaded[softmax].kernel,{tokens,1,1},{8,1,1},
      {*score,*p,ZeArg::u32(tokens),ZeArg::u32(wide),ZeArg::u32(shape.width)}));
  ZERO_ASSIGN(mixed,tensor("half",shape,2));
  ZERO_CHECK(recording->add("vae_attn_values",loaded[values].kernel,{tiles,groups,1},{8,1,1},
      {*p,*value,*mixed,ZeArg::u32(key_groups),ZeArg::u32(groups),ZeArg::u32(wide),ZeArg::u32(shape.width),
       ZeArg::u32(shape.stride()),ZeArg::u32(uint32_t(shape.plane()))}));
  return convolve("attention.projection",v.projection,*mixed,shape,x,true);
}
}
