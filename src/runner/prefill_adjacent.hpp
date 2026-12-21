#pragma once
#include "layers/attn.hpp"
#include "model/config.hpp"
#include "ze/buffer.hpp"

#include <array>
#include <deque>
#include <map>
#include <string>

namespace zero {
// Only the routed projection spans both chunks. Keep the two causal
// launches at their original width and never collect rows across calls.
inline constexpr uint32_t adjacent_chunk=1024, adjacent_width=2*adjacent_chunk;
inline constexpr uint32_t adjacent_steps=adjacent_chunk+2;

inline bool adjacent_supported(const Qwen4Config& c,uint32_t positions) {
  return positions>=adjacent_width && c.layers==40 && c.hidden==2048 && c.hc_count==4 &&
         c.experts==256 && c.experts_used==8 && c.expert_width==512 && c.pool==4 &&
         c.heads==16 && c.head_dim==256 && c.indexer_top_k==2048;
}

inline bool adjacent_prompt(size_t position,size_t tokens,uint32_t blocks) {
  return !position && tokens>=adjacent_width && tokens%8==0 && !qwen4_qsa_selects_at(adjacent_width-1,blocks);
}

inline constexpr uint32_t adjacent_segments(uint32_t slot) {
  constexpr auto slices=adjacent_chunk/qwen4_attn_slice;
  static_assert(adjacent_chunk%qwen4_attn_slice==0);
  return (slot/slices)%2==0?adjacent_chunk/64:qwen4_attn_segments;
}

struct AdjacentScratch {
  // Contiguous pairs feed the embedding, grouping, gather and scatter kernels.
  // The other retained values only need an independent copy for one half.
  size_t residual,mixed,routes,outputs,tiles,slots,order,counts,normalized,low,norms,gates,shared;
  size_t bytes() const {
    return residual+mixed+routes+outputs+tiles+slots+order+counts+normalized+low+norms+gates+shared;
  }
};

inline AdjacentScratch adjacent_scratch(const Qwen4Config& c) {
  const size_t m=adjacent_chunk,k=c.hidden,wide=k*c.hc_count;
  const size_t entries=adjacent_width*c.experts_used+8*c.experts;
  const size_t outputs=adjacent_width*c.experts_used*k;
  const size_t partials=size_t(qwen4_attn_slice)*c.heads*qwen4_attn_segments*(c.head_dim+2);
  const size_t slots=entries*c.expert_width/2;
  // Attention partials and the PLE key are dead before routed outputs and down inputs.
  return {8*m*wide,8*m*k,16*m*c.experts_used,outputs<=partials?0:4*outputs,
          4*entries*(k/32)*17,slots<=m*wide?0:4*slots,8*m*c.experts,8*c.experts,
          4*m*wide,4*m*(c.hc_rank+16),4*m*c.hc_count,4*m*16,4*m*k};
}

inline uint64_t adjacent_bytes(const Qwen4Config& c,uint64_t row_bytes) {
  // As in the fit model, allow one MiB per plain and timed command list.
  return adjacent_scratch(c).bytes()+adjacent_width*(row_bytes+20)+64+
         2ull*c.layers*(1u<<20)+2ull*16*(128+2*qwen4_qsa_gate_slots);
}

inline bool adjacent_fits(uint64_t available,uint64_t reserve,uint64_t bytes) {
  return available>=reserve && available-reserve>=bytes;
}

struct PrefillHalf {
  std::map<std::string,const ZeBuffer*> buffers;
  ZeBuffer step,rows;
};

struct AdjacentPrefill {
  std::array<PrefillHalf,2> halves;
  std::deque<ZeBuffer> storage;
  [[nodiscard]] Status bind(ZeContext&,const Qwen4Config&,std::map<std::string,const ZeBuffer*>&,
                            const ZeBuffer& step,const ZeBuffer& rows);
};
}
