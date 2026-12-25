#include "core/parallel.hpp"
#include "format/qwen4_decode.hpp"
#include "qwen-image/vae_config.hpp"
#include <algorithm>
#include <array>
#include <string>
#include <unordered_map>

namespace zero::qwen_image {
namespace {
constexpr std::array<float,64> latent_mean{
  0.5126f,0.7721f,-0.0631f,1.3506f,-0.7855f,-2.1025f,-0.3458f,1.3722f,1.8873f,-1.7177f,-0.6510f,0.2732f,
  0.7562f,-0.6163f,-1.0277f,3.8363f,2.0210f,0.0472f,0.9320f,2.0087f,2.4954f,-0.1391f,-1.4249f,1.8464f,
  -0.5236f,1.2826f,3.7046f,-1.3035f,2.7286f,-1.4518f,-1.9036f,-1.9955f,-0.0342f,-1.0265f,-0.7636f,3.0555f,
  0.0746f,-3.0751f,-0.1076f,1.7376f,-1.0914f,-1.9435f,-0.2784f,-1.3680f,0.4809f,-0.4433f,0.3764f,0.5729f,
  -2.0595f,1.0960f,-1.3260f,-2.0211f,-5.0179f,0.5275f,4.0162f,1.8505f,0.3026f,1.9373f,1.4937f,0.2632f,
  0.5547f,-1.7121f,-0.1562f,0.0304f};
constexpr std::array<float,64> latent_deviation{
  3.2001f,3.2936f,3.4321f,3.0091f,3.1061f,4.0379f,4.0705f,3.7910f,3.0785f,3.6500f,3.9308f,3.0904f,2.8778f,
  3.7675f,3.7320f,5.0756f,3.2864f,4.0397f,3.1317f,4.0443f,2.9249f,3.9454f,3.0988f,4.2489f,3.4896f,3.8513f,
  3.9323f,3.4719f,3.7498f,4.2830f,3.5694f,4.2467f,3.9037f,3.2947f,5.0770f,3.5075f,3.2700f,3.4767f,2.8063f,
  5.1125f,3.5327f,4.7833f,3.1286f,4.1819f,3.8527f,3.8312f,3.5605f,4.3875f,3.9624f,4.0168f,3.5643f,4.0550f,
  5.5614f,4.2963f,4.4080f,3.4959f,3.8747f,3.7608f,3.5735f,3.1490f,3.7662f,3.6746f,3.4563f,3.8161f};

class Source {
 public:
  Source(std::span<const SafeTensor> tensors, TensorReader* file) : file_(file) {
    for (const auto& tensor:tensors) named_.emplace(tensor.name,&tensor);
  }
  bool has(const std::string& name) const { return named_.contains(name); }
  [[nodiscard]] Result<const SafeTensor*> find(const std::string& name) const {
    const auto found=named_.find(name);
    if (found==named_.end()) return failure("Qwen-Image VAE: missing tensor "+name,ErrorCode::validation);
    return found->second;
  }
  // `size` 0 accepts any number of values.
  [[nodiscard]] Result<std::vector<float>> values(const std::string& name, uint64_t size) const {
    ZERO_ASSIGN(t,find(name));
    const bool f32=t->dtype=="F32";
    if (!f32 && t->dtype!="BF16") return failure("Qwen-Image VAE: unsupported dtype of "+name,ErrorCode::unsupported);
    const uint64_t count=t->elements();
    if (!count || (size && count!=size) || t->bytes.size()!=count*(f32?4u:2u))
      return failure("Qwen-Image VAE: bad size of "+name,ErrorCode::validation);
    std::vector<float> out(count);
    const size_t each=f32?4:2;
    ZERO_ASSIGN(bytes,read_tensor(file_,t->bytes));
    // A run of values a thread: a call for every value took 1.6 s for the decoder.
    ZERO_CHECK(parallel_ranges(count,size_t(1)<<16,[&](size_t first,size_t last)->Status {
      return qwen4_decode_row(f32?GgufType::F32:GgufType::BF16,bytes.subspan(first*each,(last-first)*each),
                              std::span(out).subspan(first,last-first));
    }));
    return out;
  }
  // [out, in, k, k], with an optional singleton temporal dimension before the spatial ones.
  [[nodiscard]] Result<Conv> conv(const std::string& name, uint32_t inputs) const {
    ZERO_ASSIGN(t,find(name+".weight"));
    const auto& s=t->shape;
    const bool temporal=s.size()==5 && s[2]==1;
    if ((s.size()!=4 && !temporal) || s[s.size()-1]!=s[s.size()-2] || s.back()%2!=1 || (inputs && s[1]!=inputs) ||
        !s[0] || !s[1] || s[0]>65536 || s[1]>65536 || s.back()>7)
      return failure("Qwen-Image VAE: bad convolution "+name,ErrorCode::validation);
    Conv c{static_cast<uint32_t>(s[0]),static_cast<uint32_t>(s[1]),static_cast<uint32_t>(s.back()),{},{}};
    ZERO_ASSIGN(weight,values(name+".weight",0));
    ZERO_ASSIGN(bias,values(name+".bias",c.outputs));
    c.weight=std::move(weight);
    c.bias=std::move(bias);
    return c;
  }
  [[nodiscard]] Result<ResidualBlock> residual(const std::string& name, uint32_t inputs) const {
    ResidualBlock block;
    ZERO_ASSIGN(first,conv(name+".residual.2",inputs));
    ZERO_ASSIGN(second,conv(name+".residual.6",first.outputs));
    ZERO_ASSIGN(gamma_in,values(name+".residual.0.gamma",inputs));
    ZERO_ASSIGN(gamma_out,values(name+".residual.3.gamma",first.outputs));
    if (second.outputs!=first.outputs) return failure("Qwen-Image VAE: bad block "+name,ErrorCode::validation);
    if (has(name+".shortcut.weight")) {
      ZERO_ASSIGN(shortcut,conv(name+".shortcut",inputs));
      block.shortcut=std::move(shortcut);
    }
    if ((block.shortcut.outputs?block.shortcut.outputs:inputs)!=first.outputs)
      return failure("Qwen-Image VAE: block widths differ in "+name,ErrorCode::validation);
    block.first=std::move(first); block.second=std::move(second);
    block.gamma_in=std::move(gamma_in); block.gamma_out=std::move(gamma_out);
    return block;
  }
 private:
  std::unordered_map<std::string,const SafeTensor*> named_;
  TensorReader* file_{};
};

// The published statistics belong to the 64-channel latent; other widths (tests) stay as they are.
void statistics(auto& v) {
  v.mean.assign(v.latent_channels,0.0f);
  v.deviation.assign(v.latent_channels,1.0f);
  if (v.latent_channels!=latent_mean.size()) return;
  std::copy(latent_mean.begin(),latent_mean.end(),v.mean.begin());
  std::copy(latent_deviation.begin(),latent_deviation.end(),v.deviation.begin());
}

// Two residual blocks with attention between them, in either half.
[[nodiscard]] Status load_middle(const Source& source, const std::string& half, uint32_t width, auto& v) {
  ZERO_ASSIGN(first,source.residual(half+".middle.0",width));
  ZERO_ASSIGN(second,source.residual(half+".middle.2",width));
  ZERO_ASSIGN(gamma,source.values(half+".middle.1.norm.gamma",width));
  ZERO_ASSIGN(to_qkv,source.conv(half+".middle.1.to_qkv",width));
  ZERO_ASSIGN(projection,source.conv(half+".middle.1.proj",width));
  if (to_qkv.outputs!=3ull*width || to_qkv.kernel!=1 || projection.outputs!=width)
    return failure("Qwen-Image VAE: bad attention block",ErrorCode::validation);
  v.middle_first=std::move(first); v.middle_second=std::move(second);
  v.attention_gamma=std::move(gamma); v.to_qkv=std::move(to_qkv); v.projection=std::move(projection);
  return {};
}
}

Result<VaeEncoder> load_vae_encoder(std::span<const SafeTensor> tensors, TensorReader* file) {
  const Source source(tensors,file);
  VaeEncoder v;
  ZERO_ASSIGN(input,source.conv("encoder.conv1",0));
  uint32_t width=input.outputs;
  v.image_channels=input.inputs;
  v.input=std::move(input);
  for (uint32_t i=0;source.has("encoder.downsamples."+std::to_string(i)+".downsamples.0.residual.2.weight");++i) {
    const std::string name="encoder.downsamples."+std::to_string(i)+".downsamples.";
    DownBlock down;
    const uint32_t entry=width;
    uint32_t j=0;
    for (;source.has(name+std::to_string(j)+".residual.2.weight");++j) {
      ZERO_ASSIGN(block,source.residual(name+std::to_string(j),width));
      width=block.first.outputs;
      down.residual.push_back(std::move(block));
    }
    uint32_t factor=1;
    if (source.has(name+std::to_string(j)+".resample.1.weight")) {
      ZERO_ASSIGN(resample,source.conv(name+std::to_string(j)+".resample.1",width));
      if (resample.outputs!=width || resample.kernel!=3)
        return failure("Qwen-Image VAE: bad downsampling convolution",ErrorCode::validation);
      down.temporal=source.has(name+std::to_string(j)+".time_conv.weight")?2:1;
      factor=down.temporal*4;
      down.resample=std::move(resample);
    }
    if ((uint64_t(entry)*factor)%width) return failure("Qwen-Image VAE: bad downsampling shortcut",ErrorCode::validation);
    v.down.push_back(std::move(down));
  }
  if (v.down.empty()) return failure("Qwen-Image VAE: the file has no encoder",ErrorCode::validation);
  ZERO_CHECK(load_middle(source,"encoder",width,v));
  ZERO_ASSIGN(head_gamma,source.values("encoder.head.0.gamma",width));
  ZERO_ASSIGN(head,source.conv("encoder.head.2",width));
  ZERO_ASSIGN(quant,source.conv("conv1",head.outputs));
  if (quant.outputs%2) return failure("Qwen-Image VAE: odd latent width",ErrorCode::validation);
  v.latent_channels=quant.outputs/2;
  v.head_gamma=std::move(head_gamma); v.head=std::move(head); v.quant=std::move(quant);
  statistics(v);
  return v;
}

Result<VaeDecoder> load_vae_decoder(std::span<const SafeTensor> tensors, TensorReader* file) {
  const Source source(tensors,file);
  VaeDecoder v;
  ZERO_ASSIGN(post_quant,source.conv("conv2",0));
  ZERO_ASSIGN(input,source.conv("decoder.conv1",post_quant.outputs));
  v.latent_channels=post_quant.inputs;
  uint32_t width=input.outputs;
  v.post_quant=std::move(post_quant); v.input=std::move(input);
  statistics(v);
  ZERO_CHECK(load_middle(source,"decoder",width,v));

  for (uint32_t i=0;source.has("decoder.upsamples."+std::to_string(i)+".upsamples.0.residual.2.weight");++i) {
    const std::string name="decoder.upsamples."+std::to_string(i)+".upsamples.";
    UpBlock up;
    const uint32_t entry=width;
    uint32_t j=0;
    for (;source.has(name+std::to_string(j)+".residual.2.weight");++j) {
      ZERO_ASSIGN(block,source.residual(name+std::to_string(j),width));
      width=block.first.outputs;
      up.residual.push_back(std::move(block));
    }
    if (source.has(name+std::to_string(j)+".resample.1.weight")) {
      ZERO_ASSIGN(resample,source.conv(name+std::to_string(j)+".resample.1",width));
      up.temporal=source.has(name+std::to_string(j)+".time_conv.weight")?2:1;
      if (resample.outputs!=width || (uint64_t(width)*up.temporal*4)%entry)
        return failure("Qwen-Image VAE: bad upsampling shortcut",ErrorCode::validation);
      up.resample=std::move(resample);
    }
    v.up.push_back(std::move(up));
  }
  ZERO_ASSIGN(head_gamma,source.values("decoder.head.0.gamma",width));
  ZERO_ASSIGN(head,source.conv("decoder.head.2",width));
  v.image_channels=head.outputs;
  v.head_gamma=std::move(head_gamma); v.head=std::move(head);
  return v;
}
}
