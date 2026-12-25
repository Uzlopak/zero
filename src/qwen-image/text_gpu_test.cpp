// The text encoder on the GPU against the CPU reference, on a small random two-layer Q8_0 model with grouped
// key heads. Also tile_q8 and text_embed, through it.
#include "core/test_support.hpp"
#include "qwen-image/file_test_support.hpp"
#include "qwen-image/dit_tiles.hpp"
#include "qwen-image/text_gpu.hpp"
#include "reference/qwen-image/text.hpp"
#include "runner/test_support.hpp"
#include <list>

using namespace zero;
using namespace zero::qwen_image;

namespace {
std::mt19937 rng(29);
struct Model {
  std::list<std::vector<uint8_t>> bytes;
  TextWeights w;
  Matrix f32(uint32_t columns) {
    auto v=qwen4_test_noise(rng,columns,0.3f);
    for (float& x:v) x+=1.0f;
    bytes.emplace_back(v.size()*4);
    std::memcpy(bytes.back().data(),v.data(),bytes.back().size());
    return {GgufType::F32,bytes.back(),1,columns};
  }
  Matrix q8(uint32_t rows, uint32_t columns, float scale) {
    bytes.push_back(qwen4_test_blocks(rng,size_t(rows)*columns/32,34,{0},scale));
    return {GgufType::Q8_0,bytes.back(),rows,columns};
  }
  explicit Model(uint32_t layers=2) {
    TextConfig& c=w.config;
    c={layers,256,4,2,128,256,64};
    w.embedding=q8(c.vocabulary,c.hidden,0.008f);
    for (uint32_t i=0;i<c.layers;++i) {
      TextBlock b;
      b.attn_norm=f32(c.hidden); b.ffn_norm=f32(c.hidden); b.q_norm=f32(c.head_dim); b.k_norm=f32(c.head_dim);
      b.q=q8(c.heads*c.head_dim,c.hidden,0.002f); b.k=q8(c.kv_heads*c.head_dim,c.hidden,0.002f);
      b.v=q8(c.kv_heads*c.head_dim,c.hidden,0.001f); b.output=q8(c.hidden,c.heads*c.head_dim,0.001f);
      b.gate=q8(c.ffn,c.hidden,0.001f); b.up=q8(c.ffn,c.hidden,0.001f); b.down=q8(c.hidden,c.ffn,0.001f);
      w.blocks.push_back(b);
    }
  }
};
double relative(std::span<const float> got, std::span<const float> want) {
  test_require(got.size()==want.size(),"size differs");
  double error=0, norm=0;
  for (size_t i=0;i<got.size();++i) {
    error+=std::pow(double(got[i])-want[i],2);
    norm+=std::pow(double(want[i]),2);
  }
  return std::sqrt(error/norm);
}
}

int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen_image_text_gpu_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const Model model;
  std::vector<uint32_t> short_of(8);
  test_require(!tile_q8(model.w.blocks[0].q,short_of),"tiles that do not fit are rejected");
  for (const uint32_t length:{3u,21u,75u}) {
    auto gpu=test_value(TextGpu::create(*context,argv[1],model.w,length));
    for (int pass=0;pass<2;++pass) {
      std::vector<uint32_t> tokens(length);
      for (auto& t:tokens) t=uint32_t(rng()%model.w.config.vocabulary);
      const auto want=test_value(encode_text(model.w,tokens,1));
      const double error=relative(test_value(gpu->encode(tokens,1)),want);
      // Without attention and MLP the output would be the embedding: how far the layers move it.
      auto plain=model.w;
      plain.blocks.clear(); plain.config.layers=0;
      const double moved=relative(test_value(encode_text(plain,tokens,1)),want);
      std::cout<<length<<" tokens: relative rms "<<error<<", layers move "<<moved<<'\n';
      test_require(moved>0.2,"the random layers barely change the embedding");
      // Attention runs in FP16: 3e-4 to 5e-4 here, 6e-5 without it. A wrong RoPE base moves the output by 0.5.
      test_require(error<2e-3,"hidden states differ from the reference");
    }
    if (length>=21) {
      // Two pictures, with additions after one and after both layers.
      const auto& c=model.w.config;
      std::vector<TextImage> images(2);
      images[0]={2,2,4,qwen4_test_noise(rng,8*c.hidden,0.02f),{qwen4_test_noise(rng,8*c.hidden,0.02f)}};
      images[1]={12,3,2,qwen4_test_noise(rng,6*c.hidden,0.02f),{qwen4_test_noise(rng,6*c.hidden,0.02f),qwen4_test_noise(rng,6*c.hidden,0.02f)}};
      std::vector<uint32_t> tokens(length,5);
      const auto want=test_value(encode_text(model.w,tokens,1,images));
      const double error=relative(test_value(gpu->encode(tokens,1,images)),want);
      // The same pictures laid out as one row have the same values but other positions.
      auto flat=images;
      flat[0].height=1; flat[0].width=8;
      const double moved=relative(test_value(encode_text(model.w,tokens,1,flat)),want);
      std::cout<<length<<" tokens with pictures: relative rms "<<error<<", other positions move "<<moved<<'\n';
      test_require(moved>1e-2,"the positions barely matter");
      test_require(error<2e-3,"hidden states with pictures differ from the reference");
      images[1].start=9;
      test_require(!gpu->encode(tokens,1,images),"pictures over each other are rejected");
    }
    test_require(!gpu->encode(std::vector<uint32_t>(length+1),0),"a wrong prompt length is rejected");
  }
  // text_gemm takes long prompts in passes of 64-token blocks. Passes must not change a bit: 200 tokens are four blocks,
  // the last of them 8 tokens, taken at once, one by one and (with the narrower down projection) two by two.
  std::vector<uint32_t> tokens(200);
  for (auto& t:tokens) t=uint32_t(rng()%model.w.config.vocabulary);
  auto whole=test_value(TextGpu::create(*context,argv[1],model.w,200));
  auto passes=test_value(TextGpu::create(*context,argv[1],model.w,200,size_t(64)*model.w.config.hidden*2));
  test_require(test_value(passes->encode(tokens,1))==test_value(whole->encode(tokens,1)),"passes change the hidden states");
  // Two sets of weight buffers take turns, one tiled while the other is read: five layers use each set again, and a
  // second prompt starts over.
  const Model deep(5);
  auto longer=test_value(TextGpu::create(*context,argv[1],deep.w,21));
  tokens.resize(21);
  const auto want=test_value(encode_text(deep.w,tokens,1));
  const auto got=test_value(longer->encode(tokens,1));
  const double error=relative(got,want);
  std::cout<<"five layers: relative rms "<<error<<'\n';
  test_require(error<2e-3,"hidden states of five layers differ from the reference");
  test_require(test_value(longer->encode(tokens,1))==got,"a second prompt differs");
  // The same weights read from a file, a layer ahead: the same bits, also for a second prompt.
  TextWeights filed=deep.w;
  std::vector<Matrix*> matrices{&filed.embedding};
  for (TextBlock& b:filed.blocks)
    matrices.insert(matrices.end(),{&b.q,&b.k,&b.v,&b.output,&b.gate,&b.up,&b.down,&b.attn_norm,&b.ffn_norm,
        &b.q_norm,&b.k_norm});
  std::vector<uint8_t> unread;
  auto file=put_on_file(matrices,unread);
  filed.file=&file;
  auto read=test_value(TextGpu::create(*context,argv[1],filed,21));
  for (int prompt=0;prompt<2;++prompt)
    test_require(test_value(read->encode(tokens,1))==got,"weights read from a file give other bits");
}
