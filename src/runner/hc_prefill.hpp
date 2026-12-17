#pragma once
#include "runner/kernel.hpp"
#include "runner/weights.hpp"
#include "ze/batch.hpp"

#include <map>
#include <string>

namespace zero {
// Shared by ordinary prefill and exact 16/32-token prompt graphs. The FP32 product
// x*w goes into the PLE key scratch after its last read. RMS scaling follows the dot.
struct HcPrefill {
  static constexpr uint32_t hidden=2048, streams=4, rank=256, rows=rank+streams;

  ZeBatch& batch;
  std::map<std::string,Qwen4ZeKernel>& kernels;
  const std::map<std::string,const ZeBuffer*>& buffers;
  uint32_t tokens;
  float epsilon;
  uint32_t layers, engram;

  // The engram changes the residual between the preceding FFN and this attention.
  bool prepared(uint32_t layer) const { return layer>0 && layer<layers && layer!=engram; }
  std::string next_attention(uint32_t layer) const {
    return prepared(layer+1)?"blk."+std::to_string(layer+1)+".hc_attn":"";
  }

  [[nodiscard]] Status down(const ZeBuffer& weight,const Qwen4ZeQ8& q8,bool packed) const {
    if (!packed) ZERO_CHECK(pack(weight,false));
    return batch.add("hc_down_q8_m32",kernels.at("hc_down_q8_m32").kernel,{(rows+7)/8,(tokens+31)/32,1},{128,1,1},
        {buffer("key_normed"),buffer("norms"),*q8.words,*q8.scales,buffer("low"),ZeArg::u32(tokens)});
  }

  [[nodiscard]] Status combine(Qwen4ZeWeights& weights,const std::string& next) const {
    if (next.empty())
      return batch.add("hc_combine",kernels.at("hc_combine").kernel,{hidden/128,tokens*streams,1},{128,1,1},
          {buffer("residual"),buffer("block"),ZeArg(buffer("low"),rank*sizeof(float)),
           ZeArg::u32(hidden),ZeArg::u32(streams),ZeArg::u32(rows)});
    ZERO_ASSIGN(weight,weights.plain(next+"_norm.weight",GgufType::F32,1,hidden*streams));
    return pack(*weight,true);
  }

 private:
  const ZeBuffer& buffer(const char* name) const { return *buffers.at(name); }
  [[nodiscard]] Status pack(const ZeBuffer& weight,bool combine) const {
    return batch.add("hc_pack_f32",kernels.at("hc_pack_f32").kernel,{tokens*streams,1,1},{128,1,1},
        {buffer("residual"),weight,buffer("key_normed"),buffer("norms"),buffer("block"),buffer("low"),
         ZeArg::f32(epsilon),ZeArg::u32(combine)});
  }
};
}
