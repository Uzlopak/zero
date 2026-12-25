#include "reference/qwen-image/dit.hpp"
#include "reference/qwen-image/ops.hpp"
#include <cmath>

namespace zero::qwen_image {
namespace {
// Row 0 modulates the generated image at its timestep, row 1 the text prefix at timestep 0.
struct Time { std::vector<float> embedded, modulation; };

Result<Time> time_rows(const DitWeights& w, float sigma) {
  if (w.time_in.columns%2) return failure("Qwen-Image: odd timestep embedding width");
  std::vector<float> sinusoid(w.time_in.columns);
  timestep_embedding(sigma*1000.0f,sinusoid);
  ZERO_ASSIGN(hidden,linear(w.time_in,sinusoid));
  for (float& x:hidden) x=x/(1.0f+std::exp(-x));
  ZERO_ASSIGN(embedded,linear(w.time_out,hidden));
  for (float& x:embedded) x=x/(1.0f+std::exp(-x));
  ZERO_ASSIGN(modulation,linear(w.modulation,embedded));
  return Time{std::move(embedded),std::move(modulation)};
}

// Chunks of the shared modulation: attention scale, attention gate, MLP scale, MLP gate.
void scale_rows(std::span<float> x, std::span<const float> modulation, uint32_t chunk, uint32_t width) {
  for (size_t i=0;i<x.size();++i) x[i]*=1.0f+modulation[size_t(chunk)*width+i%width];
}
void gated_add(std::span<float> residual, std::span<const float> x, std::span<const float> modulation,
               uint32_t chunk, uint32_t width) {
  for (size_t i=0;i<x.size();++i) residual[i]+=std::tanh(modulation[size_t(chunk)*width+i%width])*x[i];
}

// One block. `prefix_keys`/`prefix_values` precede the block's own tokens; keys and values of this block
// are returned through `own_keys`/`own_values`.
Status block_pass(const DitWeights& w, const DitBlock& block, std::span<float> x, std::span<const float> modulation,
    std::span<const std::array<float,3>> positions, std::span<const float> prefix_keys,
    std::span<const float> prefix_values, std::span<const uint32_t> visible, std::vector<float>& own_keys, std::vector<float>& own_values) {
  const DitConfig& c=w.config;
  std::vector<float> h(x.begin(),x.end());
  layer_norm_rows(h,c.hidden,1e-6f);
  scale_rows(h,modulation,0,c.hidden);
  ZERO_ASSIGN(q,linear(block.to_q,h));
  ZERO_ASSIGN(k,linear(block.to_k,h));
  ZERO_ASSIGN(v,linear(block.to_v,h));
  ZERO_ASSIGN(norm_q,decode_vector(block.norm_q));
  ZERO_ASSIGN(norm_k,decode_vector(block.norm_k));
  rms_norm_rows(q,norm_q,1e-6f);
  rms_norm_rows(k,norm_k,1e-6f);
  for (size_t t=0;t<positions.size();++t)
    for (uint32_t head=0;head<c.heads;++head) {
      const size_t at=t*c.hidden+size_t(head)*c.head_dim;
      rope_3d(std::span(q).subspan(at,c.head_dim),c.axes,positions[t]);
      rope_3d(std::span(k).subspan(at,c.head_dim),c.axes,positions[t]);
    }
  own_keys=std::move(k);
  own_values=std::move(v);
  std::vector<float> keys(prefix_keys.begin(),prefix_keys.end());
  std::vector<float> values(prefix_values.begin(),prefix_values.end());
  keys.insert(keys.end(),own_keys.begin(),own_keys.end());
  values.insert(values.end(),own_values.begin(),own_values.end());
  ZERO_ASSIGN(attended,attention(q,keys,values,c.hidden,c.head_dim,visible));
  ZERO_ASSIGN(projected,linear(block.to_out,attended));
  gated_add(x,projected,modulation,1,c.hidden);
  h.assign(x.begin(),x.end());
  layer_norm_rows(h,c.hidden,1e-6f);
  scale_rows(h,modulation,2,c.hidden);
  ZERO_ASSIGN(gate_up,linear(block.gate_up,h));
  // SwiGLU: the first half of each row gates the second.
  const size_t tokens=positions.size();
  std::vector<float> mixed(tokens*c.ffn);
  for (size_t t=0;t<tokens;++t)
    for (size_t i=0;i<c.ffn;++i) {
      const float gate=gate_up[t*2*c.ffn+i];
      mixed[t*c.ffn+i]=gate/(1.0f+std::exp(-gate))*gate_up[t*2*c.ffn+c.ffn+i];
    }
  ZERO_ASSIGN(down,linear(block.out,mixed));
  gated_add(x,down,modulation,3,c.hidden);
  return {};
}
}

void timestep_embedding(float timestep, std::span<float> out) {
  const size_t half=out.size()/2;
  for (size_t j=0;j<half;++j) {
    const float frequency=std::exp(-std::log(10000.0f)*static_cast<float>(j)/static_cast<float>(half));
    out[j]=std::cos(timestep*frequency);
    out[half+j]=std::sin(timestep*frequency);
  }
}

void rope_3d(std::span<float> head, const std::array<uint32_t,3>& axes, const std::array<float,3>& position) {
  size_t at=0;
  for (size_t axis=0;axis<3;++axis)
    for (uint32_t d=0;d+1<axes[axis] && at+1<head.size();d+=2,at+=2) {
      const float angle=position[axis]/std::pow(10000.0f,static_cast<float>(d)/static_cast<float>(axes[axis]));
      const float cosine=std::cos(angle), sine=std::sin(angle), x=head[at], y=head[at+1];
      head[at]=cosine*x-sine*y;
      head[at+1]=sine*x+cosine*y;
    }
}

Result<DitPrefix> dit_prefix(const DitWeights& w, std::span<const float> context) { return dit_prefix(w,context,{},{}); }

Result<DitPrefix> dit_prefix(const DitWeights& w, std::span<const float> context, std::span<const DitImage> images,
                             std::span<const float> latents) {
  const DitConfig& c=w.config;
  if (context.empty() || context.size()%c.context) return failure("Qwen-Image: context width differs from the model");
  ZERO_ASSIGN(layout,dit_layout(static_cast<uint32_t>(context.size()/c.context),images));
  ZERO_ASSIGN(norm,decode_vector(w.text_norm));
  for (float& weight:norm) weight+=1.0f;
  std::vector<float> text(context.begin(),context.end());
  rms_norm_rows(text,norm,1e-6f);
  ZERO_ASSIGN(inner,linear(w.text_in,text));
  // GELU, tanh approximation.
  for (float& x:inner) x=0.5f*x*(1.0f+std::tanh(0.79788456080286535588f*x*(1.0f+0.044715f*x*x)));
  ZERO_ASSIGN(rows,linear(w.text_out,inner));
  std::vector<float> patches;
  for (const DitImage& image:images) {
    const size_t tokens=size_t(image.height)*image.width, at=patches.size();
    if (latents.size()-at<tokens*c.latent_channels) return failure("Qwen-Image: a reference latent is too short");
    for (size_t t=0;t<tokens;++t)
      for (size_t channel=0;channel<c.latent_channels;++channel) patches.push_back(latents[at+channel*tokens+t]);
  }
  if (patches.size()!=latents.size()) return failure("Qwen-Image: more reference latents than pictures");
  ZERO_ASSIGN(pictures,linear(w.img_in,patches));
  std::vector<float> x;
  x.reserve(size_t(layout.tokens())*c.hidden);
  for (size_t t=0;t<layout.tokens();++t) {
    const auto& from=layout.picture[t]?pictures:rows;
    const auto row=std::span(from).subspan(size_t(layout.source[t])*c.hidden,c.hidden);
    x.insert(x.end(),row.begin(),row.end());
  }
  ZERO_ASSIGN(time,time_rows(w,0.0f));
  DitPrefix prefix;
  prefix.tokens=layout.tokens();
  prefix.next=layout.next;
  prefix.keys.resize(c.layers);
  prefix.values.resize(c.layers);
  for (uint32_t i=0;i<c.layers;++i)
    ZERO_CHECK(block_pass(w,w.blocks[i],x,time.modulation,layout.positions,{},{},layout.visible,prefix.keys[i],prefix.values[i]));
  return prefix;
}

Result<std::vector<float>> dit_step(const DitWeights& w, const DitPrefix& prefix, std::span<const float> latent,
    uint32_t height, uint32_t width, float sigma) {
  const DitConfig& c=w.config;
  const size_t tokens=size_t(height)*width;
  if (!tokens || latent.size()!=tokens*c.latent_channels || c.output_channels!=c.latent_channels)
    return failure("Qwen-Image: latent shape differs from the model");
  if (prefix.keys.size()!=c.layers || prefix.values.size()!=c.layers)
    return failure("Qwen-Image: the prefix belongs to another model");
  std::vector<float> patches(latent.size());
  for (size_t t=0;t<tokens;++t)
    for (size_t channel=0;channel<c.latent_channels;++channel)
      patches[t*c.latent_channels+channel]=latent[channel*tokens+t];
  ZERO_ASSIGN(x,linear(w.img_in,patches));
  ZERO_ASSIGN(time,time_rows(w,sigma));
  std::vector<std::array<float,3>> positions;
  append_picture(positions,prefix.next,height,width);
  const std::vector<uint32_t> visible(tokens,static_cast<uint32_t>(prefix.tokens+tokens));
  std::vector<float> keys, values;
  for (uint32_t i=0;i<c.layers;++i)
    ZERO_CHECK(block_pass(w,w.blocks[i],x,time.modulation,positions,prefix.keys[i],prefix.values[i],visible,keys,values));
  ZERO_ASSIGN(scale,linear(w.norm_out,time.embedded));
  layer_norm_rows(x,c.hidden,1e-6f);
  scale_rows(x,scale,0,c.hidden);
  ZERO_ASSIGN(projected,linear(w.proj_out,x));
  std::vector<float> velocity(latent.size());
  for (size_t t=0;t<tokens;++t)
    for (size_t channel=0;channel<c.latent_channels;++channel)
      velocity[channel*tokens+t]=projected[t*c.latent_channels+channel];
  return velocity;
}
}
