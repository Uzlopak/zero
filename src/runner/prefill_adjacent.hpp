#pragma once
#include "layers/attn.hpp"
#include "model/config.hpp"
#include "ze/buffer.hpp"

#include <array>
#include <deque>
#include <map>
#include <string>
#include <vector>

namespace zero {
// Only the routed projection spans both chunks. Keep the two causal
// launches at their original width and never collect rows across calls.
inline constexpr uint32_t adjacent_chunk=1024, adjacent_width=2*adjacent_chunk;
inline constexpr uint32_t adjacent_steps=adjacent_chunk+2;

inline bool adjacent_supported(const Qwen4Config& c,uint32_t positions) {
  return positions>=adjacent_width && c.layers==40 && c.hidden==2048 && c.hc_count==4 &&
         c.experts==256 && c.experts_used==8 && c.expert_width==512 && c.pool==4 &&
         c.heads==16 && c.head_dim==256 && c.indexer_top_k==2048 && c.hc_rank==256 &&
         c.key_heads==16 && c.value_heads==32 && c.state_size==128 && c.inner==4096 &&
         c.recurrent.size()==c.layers && c.recurrent.front();
}

inline bool adjacent_prompt(size_t position,size_t tokens,uint32_t blocks) {
  return !position && tokens>=adjacent_width && tokens%8==0 && !qwen4_qsa_selects_at(adjacent_width-1,blocks);
}

inline constexpr uint32_t adjacent_segments(uint32_t slot) {
  constexpr auto slices=adjacent_chunk/qwen4_attn_slice;
  static_assert(adjacent_chunk%qwen4_attn_slice==0);
  return (slot/slices)%2==0?adjacent_chunk/64:qwen4_attn_segments;
}

// Offsets and lengths are in 32-bit words relative to the original 1,024-row
// allocation. A null owner requests independent storage at graph creation.
enum class AdjacentScope { common, left, right, combined };
struct AdjacentRange {
  AdjacentScope scope;
  const char* name;
  const char* owner;
  size_t offset,words;
};
[[nodiscard]] std::vector<AdjacentRange> adjacent_ranges(const Qwen4Config&);

inline uint64_t adjacent_bytes(const Qwen4Config& c,uint64_t row_bytes) {
  // As in the fit model, allow one MiB per plain and timed command list.
  const uint64_t normalized=uint64_t(adjacent_chunk)*c.hidden*c.hc_count*sizeof(float);
  return normalized+adjacent_width*(row_bytes+20)+64+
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
