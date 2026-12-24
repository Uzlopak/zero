// Buffers, per-layer weight loading and the encoder's run.
#include "format/qwen4_decode.hpp"
#include "qwen-image/dit_tiles.hpp"
#include "qwen-image/text_gpu_state.hpp"
#include <algorithm>
#include <array>
#include <cstring>

namespace zero::qwen_image {
Result<ZeBuffer*> TextGpu::State::device(size_t bytes) {
  ZERO_ASSIGN(buffer,ZeBuffer::create(*context,bytes,ZeMemory::device));
  device_total+=bytes;
  buffers.push_back(std::move(buffer));
  return &buffers.back();
}

Status TextGpu::State::allocate() {
  const TextConfig& c=weights->config;
  const size_t t=tokens, m16=(t+15)/16*16, hidden=c.hidden, ffn=c.ffn, kv=size_t(c.kv_heads)*c.head_dim;
  const size_t query=size_t(c.heads)*c.head_dim, widest=std::max({hidden,ffn,query});
  const size_t key_tiles=(t+15)/16*2, query_tiles=(t+7)/8;
  auto weight=[](size_t count, size_t columns) { return count/8*(columns/32)*72*4; };
  const std::pair<ZeBuffer**,size_t> sizes[]={{&wq,weight(query,hidden)},{&wk,weight(kv,hidden)},
      {&wv,weight(kv,hidden)},{&wo,weight(hidden,query)},{&wup,weight(2*ffn,hidden)},{&wdown,weight(hidden,ffn)},
      {&attn_norm,hidden*4},{&ffn_norm,hidden*4},{&q_norm,c.head_dim*size_t(4)},{&k_norm,c.head_dim*size_t(4)},
      {&table,weights->embedding.raw.size()},{&x,t*hidden*4},{&normed,t*hidden*4},{&words,m16*(widest/32)*(8+64)*4},
      {&wide,t*std::max(2*ffn,query)*4},{&keys,t*kv*4},{&values,t*kv*4},{&mixed,t*query*4},
      {&operand_q,c.heads*query_tiles*2048},{&operand_k,c.kv_heads*key_tiles*2048},
      {&operand_v,c.kv_heads*(key_tiles/2)*4096}};
  for (const auto& [to,bytes]:sizes) {
    ZERO_ASSIGN(buffer,device(bytes));
    *to=buffer;
  }
  return context->copy(table->mapped(),weights->embedding.raw.data(),table->size());
}

Status TextGpu::State::load_layer(const TextBlock& block) {
  auto copy=[&](ZeBuffer& to, const void* from, size_t bytes) -> Status {
    if (bytes!=to.size()) return failure("Qwen-Image text: a layer's weight differs in size",ErrorCode::validation);
    return context->copy(to.mapped(),from,bytes);
  };
  const std::pair<ZeBuffer*,const Matrix*> single[]={{wq,&block.q},{wk,&block.k},{wv,&block.v},{wo,&block.output},
      {wdown,&block.down}};
  for (const auto& [to,matrix]:single) {
    ZERO_ASSIGN(tiled,tile_q8(*matrix,std::move(staging)));
    staging=std::move(tiled);
    ZERO_CHECK(copy(*to,staging.data(),staging.size()*4));
  }
  // Gate above up, as one weight.
  size_t at=0;
  for (const Matrix* part:{&block.gate,&block.up}) {
    ZERO_ASSIGN(tiled,tile_q8(*part,std::move(staging)));
    staging=std::move(tiled);
    const size_t bytes=staging.size()*4;
    if (bytes>wup->size()-at) return failure("Qwen-Image text: a layer's weight differs in size",ErrorCode::validation);
    ZERO_CHECK(context->copy(wup->data<char>()+at,staging.data(),bytes));
    at+=bytes;
  }
  if (at!=wup->size()) return failure("Qwen-Image text: a layer's weight differs in size",ErrorCode::validation);
  const std::pair<ZeBuffer*,const Matrix*> vectors[]={{attn_norm,&block.attn_norm},{ffn_norm,&block.ffn_norm},
      {q_norm,&block.q_norm},{k_norm,&block.k_norm}};
  for (const auto& [to,matrix]:vectors) {
    std::vector<float> decoded(matrix->columns);
    ZERO_CHECK(qwen4_decode_row(matrix->type,matrix->raw,decoded));
    ZERO_CHECK(copy(*to,decoded.data(),decoded.size()*4));
  }
  return {};
}

TextGpu::TextGpu() : state_(std::make_unique<State>()) {}
TextGpu::~TextGpu()=default;

Result<std::unique_ptr<TextGpu>> TextGpu::create(ZeContext& context, const std::string& directory,
                                                 const TextWeights& w, uint32_t tokens) {
  const TextConfig& c=w.config;
  if (c.head_dim!=128 || !c.kv_heads || c.heads%c.kv_heads || c.hidden%128 || c.ffn%32 ||
      (size_t(c.kv_heads)*c.head_dim)%128 || w.blocks.size()!=c.layers || !c.layers ||
      w.embedding.type!=GgufType::Q8_0 || w.embedding.raw.size()!=size_t(c.vocabulary)*(c.hidden/32)*34)
    return failure("Qwen-Image text: unsupported model widths or embedding",ErrorCode::unsupported);
  if (!tokens || tokens>8192) return failure("Qwen-Image text: unsupported prompt length",ErrorCode::validation);
  std::unique_ptr<TextGpu> gpu(new TextGpu);
  State& s=*gpu->state_;
  s.context=&context; s.weights=&w; s.tokens=tokens;
  constexpr std::array<const char*,State::kernels> names{"text_embed","text_pack","text_gemm","dit_rows","text_qkv",
      "dit_attn"};
  for (const char* name:names) {
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,name));
    s.loaded.push_back(std::move(kernel));
  }
  ZERO_CHECK(s.allocate());
  ZERO_ASSIGN(ids,ZeBuffer::create(context,size_t(tokens)*4));
  s.ids=std::move(ids);
  for (auto* batch:{&s.embed_run,&s.layer_run}) {
    ZERO_ASSIGN(made,ZeBatch::create(context,32));
    batch->emplace(std::move(made));
  }
  ZERO_CHECK(s.record());
  ZERO_CHECK(s.embed_run->prepare());
  ZERO_CHECK(s.layer_run->prepare());
  return gpu;
}

Result<std::vector<float>> TextGpu::encode(std::span<const uint32_t> tokens, uint32_t drop, bool profile) {
  State& s=*state_;
  const TextConfig& c=s.weights->config;
  if (tokens.size()!=s.tokens || drop>=s.tokens)
    return failure("Qwen-Image text: prompt length differs from the recording",ErrorCode::validation);
  if (std::ranges::any_of(tokens,[&](uint32_t id) { return id>=c.vocabulary; }))
    return failure("Qwen-Image text: token outside the vocabulary",ErrorCode::validation);
  std::memcpy(s.ids.mapped(),tokens.data(),tokens.size_bytes());
  ZERO_CHECK(s.embed_run->run(profile));
  for (const TextBlock& block:s.weights->blocks) {
    ZERO_CHECK(s.load_layer(block));
    ZERO_CHECK(s.layer_run->run(profile));
  }
  std::vector<float> out(size_t(s.tokens-drop)*c.hidden);
  const auto* from=s.x->data<uint8_t>()+size_t(drop)*c.hidden*4;
  ZERO_CHECK(s.context->copy(out.data(),from,out.size()*4));
  return out;
}

size_t TextGpu::device_bytes() const { return state_->device_total; }
}
