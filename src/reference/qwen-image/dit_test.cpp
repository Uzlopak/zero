#include "reference/qwen-image/dit.hpp"
#include "reference/qwen-image/ops.hpp"
#include "qwen-image/test_model.hpp"
#include "core/test_support.hpp"
#include <cmath>

using namespace zero;
using namespace zero::qwen_image;

namespace {
constexpr uint32_t width=TestModel::hidden;

float silu(float x) { return x/(1.0f+std::exp(-x)); }

void embeddings() {
  std::array<float,8> e{};
  timestep_embedding(0,e);
  test_require(e[0]==1 && e[3]==1 && e[4]==0 && e[7]==0,"cosines precede sines");
  std::array<float,16> head{};
  head.fill(1);
  rope_3d(head,{2,8,6},{1,0,0});
  test_require(test_fp32_close(head[0],std::cos(1.0f)-std::sin(1.0f)) &&
               test_fp32_close(head[1],std::sin(1.0f)+std::cos(1.0f)),"the first pair turns by the position");
  for (size_t i=2;i<head.size();++i) test_require(head[i]==1,"other axes stay at position zero");
}

// With zero block weights the step is proj_out(layer_norm(img_in(latent))).
void skeleton() {
  TestModel model;
  model.identity("img_in.weight");
  model.identity("proj_out.weight");
  const auto weights=test_value(model.load());
  const std::vector<float> context(width,1.0f);
  const auto prefix=test_value(dit_prefix(weights,context));
  std::vector<float> latent(width*2);
  for (size_t i=0;i<latent.size();++i) latent[i]=static_cast<float>(i*i%11);
  const auto velocity=test_value(dit_step(weights,prefix,latent,1,2,0.5f));
  for (size_t token=0;token<2;++token) {
    std::vector<float> row(width);
    for (size_t channel=0;channel<width;++channel) row[channel]=latent[channel*2+token];
    layer_norm_rows(row,width,1e-6f);
    for (size_t channel=0;channel<width;++channel)
      test_require(test_fp32_close(velocity[channel*2+token],row[channel]),"planar latent, row tokens");
  }
  test_require(!dit_step(weights,prefix,latent,2,2,0.5f),"a wrong latent size is rejected");
  test_require(!dit_prefix(weights,std::span(context).first(3)),"a wrong context width is rejected");
}

// One block, one text and one image token, every chunk of the modulation distinct. With q = 0 the image token
// averages the values of the prefix and itself.
void one_block() {
  TestModel model;
  for (const char* name:{"img_in.weight","proj_out.weight","txt_in.in_layer.weight","txt_in.out_layer.weight",
       "transformer_blocks.0.attn.to_v.weight","transformer_blocks.0.attn.to_out.0.weight",
       "transformer_blocks.0.img_mlp.out.weight"}) model.identity(name);
  // gate_up: gate rows copy inputs 0..3, up rows copy inputs 4..7.
  for (uint32_t i=0;i<8;++i) model.set("transformer_blocks.0.img_mlp.gate_up.weight",i,i,1.0f);
  // Both time rows are cos(0)-independent only at column 0 of the embedding, which is 1 at t = 0.
  for (uint32_t i=0;i<width;++i) model.set("time_text_embed.timestep_embedder.linear_1.weight",i,0,2.0f);
  for (uint32_t i=0;i<width;++i) model.set("time_text_embed.timestep_embedder.linear_2.weight",i,i,1.0f);
  const float embedded=silu(silu(2.0f));
  const std::array<float,4> chunks{0.5f,0.25f,-0.5f,1.5f};
  for (uint32_t chunk=0;chunk<4;++chunk)
    for (uint32_t i=0;i<width;++i) model.set("modulation.1.weight",chunk*width+i,0,chunks[chunk]/embedded);
  const auto weights=test_value(model.load());

  std::vector<float> context(width), latent(width);
  for (uint32_t i=0;i<width;++i) { context[i]=static_cast<float>(i%5)-2; latent[i]=static_cast<float>(i%3); }
  const auto block=[&](std::vector<float> x, const std::vector<float>& other_value) {
    auto h=x;
    layer_norm_rows(h,width,1e-6f);
    for (uint32_t i=0;i<width;++i) {
      const float own=h[i]*(1+chunks[0]);
      const float attended=other_value.empty()?own:(own+other_value[i])/2;
      x[i]+=std::tanh(chunks[1])*attended;
    }
    h=x;
    layer_norm_rows(h,width,1e-6f);
    for (float& value:h) value*=1+chunks[2];
    for (uint32_t i=0;i<4;++i) x[i]+=std::tanh(chunks[3])*silu(h[i])*h[4+i];
    return x;
  };
  // The prefix: text_norm weight 0 means scale 1, then GELU, then the block at timestep 0.
  std::vector<float> text=context;
  const std::vector<float> unit(width,1.0f);
  rms_norm_rows(text,unit,1e-6f);
  for (float& x:text) x=0.5f*x*(1+std::tanh(0.79788456080286535588f*x*(1+0.044715f*x*x)));
  const auto prefix=test_value(dit_prefix(weights,context));
  test_require(prefix.tokens==1 && prefix.values.size()==1,"prefix cache shape");
  std::vector<float> text_value=text;
  layer_norm_rows(text_value,width,1e-6f);
  for (float& x:text_value) x*=1+chunks[0];
  for (uint32_t i=0;i<width;++i)
    test_require(test_fp32_close(prefix.values[0][i],text_value[i]),"prefix value");

  // The image is modulated at sigma 0 here, so both time rows agree.
  const auto velocity=test_value(dit_step(weights,prefix,latent,1,1,0.0f));
  auto image=block(latent,text_value);
  layer_norm_rows(image,width,1e-6f);
  for (uint32_t i=0;i<width;++i)
    test_require(test_fp32_close(velocity[i],image[i]),"block with the prefix visible to the image");

  // The prefix is causal: a further text token leaves the first one's K/V as it was.
  auto longer=context;
  longer.insert(longer.end(),latent.begin(),latent.end());
  const auto two=test_value(dit_prefix(weights,longer));
  for (uint32_t i=0;i<width;++i)
    test_require(two.values[0][i]==prefix.values[0][i] && two.keys[0][i]==prefix.keys[0][i],"causal prefix");

  // A 2x2 reference picture in the place of the second row, with another of text behind it. Its tokens average the
  // values of the text before and of all four of its own, so they get the same attention output.
  longer.insert(longer.end(),context.begin(),context.end());
  std::vector<float> latents(width*4);
  for (size_t i=0;i<latents.size();++i) latents[i]=static_cast<float>(i*i%13)-4;
  const DitImage picture{1,2,2};
  const auto edited=test_value(dit_prefix(weights,longer,{&picture,1},latents));
  test_require(edited.tokens==6 && edited.next==4,"the picture's four tokens replace one row");
  for (uint32_t i=0;i<width;++i) {
    test_require(edited.values[0][i]==prefix.values[0][i],"the text before does not see the picture");
    std::vector<float> token(width);
    for (uint32_t channel=0;channel<width;++channel) token[channel]=latents[channel*4+3];
    layer_norm_rows(token,width,1e-6f);
    test_require(test_fp32_close(edited.values[0][4*width+i],token[i]*(1+chunks[0])),"a picture token's value");
  }
  test_require(!dit_prefix(weights,longer,{&picture,1},std::span(latents).first(width)),"a short latent is rejected");
  test_require(!dit_prefix(weights,longer,{},latents),"a latent without a picture is rejected");
}

// What a token sees: uniform weights, so the output is the mean of the visible values.
void visibility() {
  const std::vector<float> q(6,0.0f), values{1,2,3,4,5,6};
  const std::vector<uint32_t> visible{1,3,3};
  const auto out=test_value(attention(q,q,values,2,2,visible));
  test_require(test_fp32_close(out[0],1) && test_fp32_close(out[2],3) && test_fp32_close(out[4],3) &&
               test_fp32_close(out[5],4),"each query averages the values it sees");
  const std::vector<uint32_t> none{0,1,1}, past{1,1,4};
  test_require(!attention(q,q,values,2,2,none) && !attention(q,q,values,2,2,past),"bad limits are rejected");
}
}

int main() {
  embeddings();
  skeleton();
  one_block();
  visibility();
}
