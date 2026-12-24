#pragma once
#include "runner/kernel.hpp"
#include "runner/weights.hpp"
#include "ze/batch.hpp"

#include <map>
#include <string>

namespace zero {
// The FP32 product x*w goes into the PLE key scratch after its last read.
// RMS scaling follows the dot.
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

  // With `tiles`, the rank rows go to that buffer in tiles of eight tokens, for hc_up_mix_batch16 and hc_up_mix_gdn.
  // `low` always gets the gates, and without `tiles` the rank rows too.
  [[nodiscard]] Status down(const ZeBuffer& weight,const Qwen4ZeQ8& q8,bool packed,const ZeBuffer* tiles) const {
    if (!packed) ZERO_CHECK(pack(weight,false));
    batch.spread({.axis=1,.per=32});
    return batch.add("hc_down_prefill",kernels.at("hc_down_prefill").kernel,{(rows+7)/8,(tokens+31)/32,1},{128,1,1},
        {buffer("key_normed"),buffer("norms"),*q8.words,*q8.scales,buffer("low"),ZeArg::u32(tokens),
         tiles?*tiles:buffer("low"),ZeArg::u32(tiles!=nullptr)});
  }

  [[nodiscard]] Status combine(Qwen4ZeWeights& weights,const std::string& next) const {
    if (next.empty()) {
      batch.spread({.axis=1,.times=streams});
      return batch.add("hc_combine",kernels.at("hc_combine").kernel,{hidden/128,tokens*streams,1},{128,1,1},
          {buffer("residual"),buffer("block"),ZeArg(buffer("low"),rank*sizeof(float)),
           ZeArg::u32(hidden),ZeArg::u32(streams),ZeArg::u32(rows)});
    }
    ZERO_ASSIGN(weight,weights.plain(next+"_norm.weight",GgufType::F32,1,hidden*streams));
    return pack(*weight,true);
  }

  [[nodiscard]] Status finish_experts(Qwen4ZeWeights& weights,const std::string& next,uint32_t live,uint32_t used,bool fuse,
                                      const ZeBuffer& routes) const {
    // Only a following attention can consume the packed residual. PLE and
    // the final layer need the standalone combination.
    if (fuse && !next.empty() && kernels.contains("moe_hc_pack")) {
      ZERO_ASSIGN(weight,weights.plain(next+"_norm.weight",GgufType::F32,1,hidden*streams));
      batch.spread({.axis=0});
      return batch.add("moe_hc_pack",kernels.at("moe_hc_pack").kernel,{live,1,1},{128,1,1},
          {buffer("residual"),*weight,buffer("key_normed"),buffer("norms"),buffer("shared"),buffer("low"),
           buffer("gate_sum"),buffer("outputs"),routes,ZeArg::f32(epsilon)});
    }
    batch.spread({.axis=1});
    ZERO_CHECK(batch.add("moe_sum",kernels.at("moe_sum").kernel,{hidden/128,live,1},{128,1,1},
        {buffer("shared"),buffer("gate_sum"),buffer("outputs"),routes,buffer("block"),
         ZeArg::u32(hidden),ZeArg::u32(used)}));
    return combine(weights,live==1?"":next);
  }

 private:
  const ZeBuffer& buffer(const char* name) const { return *buffers.at(name); }
  [[nodiscard]] Status pack(const ZeBuffer& weight,bool combine) const {
    batch.spread({.axis=0,.times=streams});
    return batch.add("hc_pack",kernels.at("hc_pack").kernel,{tokens*streams,1,1},{128,1,1},
        {buffer("residual"),weight,buffer("key_normed"),buffer("norms"),buffer("block"),buffer("low"),
         ZeArg::f32(epsilon),ZeArg::u32(combine)});
  }
};
}
