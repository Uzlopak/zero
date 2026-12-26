#pragma once

#include "layers/attn_policy.hpp"
#include "model/config.hpp"

#include <algorithm>
#include <array>
#include <string_view>

namespace zero {
// Paged slots submit serially and may switch after a complete layer. Only
// lend owners whose every view is dead there and after verification. Keep
// residuals, HC inputs, pending PLE history and observations per sequence.
constexpr bool shared_prefill_owner(std::string_view name) {
  return name=="qkv" || name=="ple_gated" || name=="value" || name=="embedding" ||
         name=="block" || name=="mixed" || name=="x16" || name=="x16lo" || name=="wide16";
}

// With a cache, `lists` is two arrays of n experts: overflow by expert and the cached lists. counts has two more, the
// cached lengths again by whether the weights are in place or being loaded (expert_lists).
constexpr size_t prefill_count_words(const Qwen4Config& config,size_t lists) {
  return lists>config.experts?2*lists:lists;
}
// How a dispatch label names the array of counts a kernel reads its lengths from, by that array.
inline constexpr const char* expert_list_suffix[]{"",".cached",".hit",".load"};

struct PrefillBuffer {
  const char* name;
  size_t words;
  size_t group=0;
  // Only the first member of a group allocates storage, sized for its largest member.
  size_t owner=0,capacity=0,offset=0;
};

// PLE, GDN or attention, and the FFN run in order with a barrier between
// stages. Simultaneously live views of an allocation must be disjoint.
inline auto prefill_scratch(const Qwen4Config& config,size_t m,size_t stride,size_t lists,size_t count_rows,
                            bool reuse_partials=false) {
  const size_t hidden=config.hidden,wide=hidden*config.hc_count,d=config.head_dim;
  const size_t channels=size_t(2)*config.key_heads*config.state_size+config.inner,vh=config.value_heads;
  // The verifier retains ple_normed through acceptance. Its only predecessor
  // is the raw PLE key, which ple_gate overwrites row by row. Retained GDN inputs use
  // per-layer verifier storage. Counts and selected cells stay observable.
  enum : size_t { separate, attention, gates, queries, shared_expert, ple, groups };
  // On the 1,024-row graph attention consumes the normalized rows before
  // writing partials. PLE and the expert sum still need the start of this
  // allocation while producing normalized rows, so use the last 32 MiB.
  const size_t normalized_at=reuse_partials?3*m*wide:0;
  auto layout=std::to_array<PrefillBuffer>({
      {"ple_gated",m*wide,gates},
      {"value",m*hidden,queries}, {"embedding",m*hidden,shared_expert},
      {"key",m*wide,ple}, {"ple_normed",m*wide,ple},

      {"qkv",m*channels,attention}, {"conv",m*channels,gates},
      {"delta",m*config.inner,queries}, {"z",m*config.inner,shared_expert},

      {"partials",std::min<size_t>(m,qwen4_attn_slice)*config.heads*qwen4_attn_segments*(d+2),attention},
      {"qg",m*2*d*config.heads,gates}, {"q",m*d*config.heads,queries},
      // QSA selection finishes before attention writes partials, including
      // all segments of a joint verifier. Only the selected cells survive.
      {"scores",m*stride,attention},

      {"outputs",m*config.experts_used*hidden,attention},
      // INT16 tiles use 16 words and a scale per 32 channels. Each list pads
      // to eight entries. Later expert layers reuse the tiles for FP16.
      {"x16_tiles",(m*config.experts_used+8*config.experts)*hidden/32*17,gates},
      {"slot_tiles",(m*config.experts_used+8*config.experts)*config.expert_width/2,queries},
      {"shared",m*hidden,shared_expert},

      {"residual",m*wide},{"block",m*hidden},{"norms",m*config.hc_count},{"low",m*(config.hc_rank+16)},
      {"mixed",m*hidden},{"beta",m*vh},{"alpha",m*vh},{"k",m*d*config.kv_heads},{"v",m*d*config.kv_heads},
      {"index_q",m*qwen4_qsa_heads*qwen4_qsa_width},{"index_k",m*qwen4_qsa_width},
      {"cells",m*qwen4_qsa_row(config.indexer_top_k/config.pool)},
      {"logits",m*config.experts},{"routes",m*2*config.experts_used},
      {"gate_sum",m*16},{"counts",prefill_count_words(config,lists)*count_rows},{"order",lists*m},
      {"s_gate",m*config.shared_width},{"s_up",m*config.shared_width},
      {"key_normed",m*wide,reuse_partials?attention:separate,0,0,normalized_at},
      {"x16",m*hidden/2},{"x16lo",m*hidden/2},{"starts",lists},{"wide16",m*wide/2}});
  std::array<size_t,groups> first;
  first.fill(layout.size());
  for (size_t i=0;i<layout.size();++i) {
    auto& buffer=layout[i];
    // Do not bind a large stateless allocation to a 32-bit surface.
    const auto group=buffer.words>UINT32_MAX/4?separate:buffer.group;
    if (group==separate || first[group]==layout.size()) first[group]=i;
    buffer.owner=first[group];
    auto& capacity=layout[buffer.owner].capacity;
    capacity=std::max(capacity,buffer.offset+buffer.words);
  }
  return layout;
}
} // namespace zero
