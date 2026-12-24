#pragma once
// A tiny in-memory F32 DiT for the loader and reference tests. Every weight starts at zero.
#include "qwen-image/config.hpp"
#include <cstring>
#include <string>
#include <vector>

namespace zero::qwen_image {
struct TestModel {
  static constexpr uint32_t hidden=16, head=16, ffn=4, channels=16, context=16, layers=1;
  std::vector<GgufTensor> tensors;
  std::vector<uint8_t> file;

  TestModel() {
    add("img_in.weight",hidden,channels);
    add("txt_in.in_layer.weight",hidden,context);
    add("txt_in.out_layer.weight",hidden,hidden);
    add("txt_in.text_norm.weight",1,context);
    add("time_text_embed.timestep_embedder.linear_1.weight",hidden,8);
    add("time_text_embed.timestep_embedder.linear_2.weight",hidden,hidden);
    add("modulation.1.weight",4*hidden,hidden);
    add("norm_out.linear.weight",hidden,hidden);
    add("proj_out.weight",channels,hidden);
    for (uint32_t i=0;i<layers;++i) {
      const std::string block="transformer_blocks."+std::to_string(i)+".";
      for (const char* name:{"attn.to_q","attn.to_k","attn.to_v","attn.to_out.0"})
        add(block+name+".weight",hidden,hidden);
      add(block+"img_mlp.gate_up.weight",2*ffn,hidden);
      add(block+"img_mlp.out.weight",hidden,ffn);
      add(block+"attn.norm_q.weight",1,head);
      add(block+"attn.norm_k.weight",1,head);
    }
  }
  void add(const std::string& name, uint32_t rows, uint32_t columns) {
    GgufTensor t;
    t.name="model.diffusion_model."+name;
    t.shape={columns};
    if (rows>1) t.shape.push_back(rows);
    t.type=GgufType::F32;
    t.byte_offset=file.size();
    t.byte_size=uint64_t(rows)*columns*4;
    file.resize(file.size()+t.byte_size);
    tensors.push_back(t);
  }
  // Ignores names and elements the model does not have.
  void set(const std::string& name, uint32_t row, uint32_t column, float value) {
    for (const auto& t:tensors)
      if (t.name=="model.diffusion_model."+name) {
        const size_t at=(row*t.shape[0]+column)*4;
        if (column<t.shape[0] && at<t.byte_size) std::memcpy(file.data()+t.byte_offset+at,&value,4);
      }
  }
  void identity(const std::string& name) { for (uint32_t i=0;i<hidden;++i) set(name,i,i,1.0f); }
  Result<DitWeights> load() const { return load_dit(tensors,file); }
};
}
