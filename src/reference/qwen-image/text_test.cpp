#include "core/test_support.hpp"
#include "reference/qwen-image/ops.hpp"
#include "reference/qwen-image/text.hpp"
#include <cmath>
#include <cstring>

using namespace zero;
using namespace zero::qwen_image;

namespace {
struct Model {
  std::vector<GgufTensor> tensors;
  std::vector<uint8_t> file;
  void add(const std::string& name, uint32_t rows, uint32_t columns, const std::vector<float>& values={}) {
    GgufTensor t;
    t.name=name;
    t.shape={columns};
    if (rows>1) t.shape.push_back(rows);
    t.type=GgufType::F32;
    t.byte_offset=file.size();
    t.byte_size=uint64_t(rows)*columns*4;
    file.resize(file.size()+t.byte_size);
    if (!values.empty()) std::memcpy(file.data()+t.byte_offset,values.data(),t.byte_size);
    tensors.push_back(t);
  }
};
}

// One block with two query heads sharing one key head. Zero q and k weights give uniform causal weights.
int main() {
  constexpr uint32_t hidden=8, head=4;
  std::vector<float> identity(hidden*hidden), half(head*hidden), embedding;
  for (uint32_t i=0;i<hidden;++i) identity[i*hidden+i]=1;
  for (uint32_t i=0;i<head;++i) half[i*hidden+i]=1;
  for (uint32_t i=0;i<3*hidden;++i) embedding.push_back(static_cast<float>(i%7)-3);
  const std::vector<float> ones(hidden,1.0f);
  Model model;
  model.add("token_embd.weight",3,hidden,embedding);
  model.add("blk.0.attn_norm.weight",1,hidden,ones);
  model.add("blk.0.attn_q.weight",hidden,hidden);
  model.add("blk.0.attn_k.weight",head,hidden);
  model.add("blk.0.attn_v.weight",head,hidden,half);
  model.add("blk.0.attn_output.weight",hidden,hidden,identity);
  model.add("blk.0.attn_q_norm.weight",1,head);
  model.add("blk.0.attn_k_norm.weight",1,head);
  model.add("blk.0.ffn_norm.weight",1,hidden,ones);
  model.add("blk.0.ffn_gate.weight",hidden,hidden);
  model.add("blk.0.ffn_up.weight",hidden,hidden);
  model.add("blk.0.ffn_down.weight",hidden,hidden);
  const auto weights=test_value(load_text(model.tensors,model.file));
  test_require(weights.config.layers==1 && weights.config.heads==2 && weights.config.kv_heads==1,"config");

  const std::vector<uint32_t> tokens{2,0};
  const auto out=test_value(encode_text(weights,tokens,1));
  test_require(out.size()==hidden,"the dropped row is gone");
  std::vector<float> first(embedding.begin()+16,embedding.end()), second(embedding.begin(),embedding.begin()+8);
  auto a=first, b=second;
  rms_norm_rows(a,ones,1e-6f);
  rms_norm_rows(b,ones,1e-6f);
  for (uint32_t i=0;i<hidden;++i)
    test_require(test_fp32_close(out[i],second[i]+(a[i%head]+b[i%head])/2),"shared value head, causal mean");
  // A picture replaces the first token's embedding, and its addition comes after the layer.
  TextImage image;
  image.height=image.width=1; image.rows=first;
  image.deep={std::vector<float>(hidden,0.5f)};
  const std::vector<uint32_t> other{1,0};
  const auto seen=test_value(encode_text(weights,other,0,{&image,1}));
  const auto plain=test_value(encode_text(weights,tokens,0));
  for (uint32_t i=0;i<2*hidden;++i)
    test_require(test_fp32_close(seen[i],plain[i]+(i<hidden?0.5f:0.0f)),"picture rows and their addition");
  image.start=2;
  test_require(!encode_text(weights,other,0,{&image,1}),"a picture past the prompt is rejected");
  test_require(!encode_text(weights,tokens,2),"dropping every token is rejected");
  test_require(!encode_text(weights,std::vector<uint32_t>{3},0),"a token past the vocabulary is rejected");
  model.tensors.pop_back();
  test_require(!load_text(model.tensors,model.file),"a missing tensor is rejected");
}
