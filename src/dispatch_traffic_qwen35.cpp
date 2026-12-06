#include "dispatch_traffic_internal.hpp"

namespace zero::traffic_detail {
namespace {
constexpr const char* kProvenance="algorithmic tensor accesses of the shaders/qwen35_* kernel, including repeated "
    "reads and register-pressure reloads; excludes scalar parameters, SLM and compiler word-load duplication";
}
Result<std::optional<ModeledTraffic>> qwen35(const RecordedDispatch& d,TrafficContext context) {
  const auto [m,width,third,extra,flags]=d.specialization;
  const uint64_t w=width, n=third, a=std::min(m,context.active_tokens.value_or(m));
  Model model{d,{0,0,kProvenance}};
  // Byte counts below are in FP32 values unless a factor says otherwise.
  uint64_t read=0, written=0;
  if (d.shader=="qwen35_norm") {
    const bool add=flags&1;
    const uint64_t rows=flags&4?1:a;
    read=rows*w*(add?4:3); written=rows*w*(add?2:1);
    ZERO_CHECK(model.require(3,{rows,w,4})); ZERO_CHECK(model.require(1,{w,4}));
  } else if (d.shader=="qwen35_conv") {
    const uint64_t channels=w*n;
    read=channels*(3+4+a); written=channels*(a+3);
    ZERO_CHECK(model.require(0,{a,channels,4})); ZERO_CHECK(model.require(4,{channels,3,4}));
  } else if (d.shader=="qwen35_gdn") {
    const uint64_t state=n*w*w, rows=a*n*w;
    read=state+rows*(3*w+1); written=state+rows;
    ZERO_CHECK(model.require(4,{state,4})); ZERO_CHECK(model.require(3,{rows,4}));
  } else if (d.shader=="qwen35_gdn_out") {
    const uint64_t values=a*n*w;
    read=3*values; written=values;
    ZERO_CHECK(model.require(0,{values,4})); ZERO_CHECK(model.require(3,{values,4}));
  } else if (d.shader=="qwen35_swiglu") {
    const uint64_t values=a*n;
    read=2*values; written=values;
    ZERO_CHECK(model.require(0,{values,4})); ZERO_CHECK(model.require(3,{values,4}));
  } else if (d.shader=="qwen35_attn_prep") {
    const uint64_t queries=n, keys=extra, rope=flags;
    // Norm pass, then the rotated pass and its partner dimension.
    const uint64_t rotated=2*(w+rope)+w;
    read=a*(queries*rotated+keys*(rotated+w)); written=a*(queries*w+2*keys*w);
    ZERO_CHECK(model.require(0,{a,queries,2*w,4})); ZERO_CHECK(model.require(3,{a,queries,w,4}));
  } else if (d.shader=="qwen35_attn") {
    if (!context.context_begin) return std::optional<ModeledTraffic>{};
    const uint64_t heads=n, kv=extra, segments=d.grid[2];
    // With FLAGS tokens per workgroup the keys are read once per group, for its last token.
    const uint64_t group=std::max<uint64_t>(flags,1), begin=*context.context_begin;
    uint64_t visible=0;
    for (uint64_t first=0;first<a;first+=group) visible+=begin+std::min(first+group,a);
    read=visible*kv*w*2+a*heads*w*segments; written=a*heads*segments*(w+2);
    ZERO_CHECK(model.require(0,{a,heads,w,4})); ZERO_CHECK(model.require(3,{a,heads,segments,w+2,4}));
  } else if (d.shader=="qwen35_attn_merge") {
    const uint64_t heads=n, segments=flags;
    read=a*heads*(segments*(w+2)+w); written=a*heads*w;
    ZERO_CHECK(model.require(0,{a,heads,segments,w+2,4})); ZERO_CHECK(model.require(3,{a,heads,w,4}));
  } else if (d.shader=="qwen35_q8_pack") {
    ZERO_CHECK(model.require(0,{a,w,4})); ZERO_CHECK(model.require(3,{m,w/32+w/4,4}));
    ZERO_CHECK(model.read({2,a,w,4}));
    ZERO_CHECK(model.write({m,w/32,4})); ZERO_CHECK(model.write({m,w}));
    return std::optional{std::move(model.value)};
  } else if (d.shader=="qwen35_q8_xmx") {
    // Binding 0 holds the packed activations; weights are re-read per tile.
    constexpr uint64_t tile=16;
    const uint64_t blocks=w/32, tiles=groups(a,tile);
    ZERO_CHECK(model.require(1,{n,w})); ZERO_CHECK(model.require(3,{a,n,4}));
    ZERO_CHECK(model.read({tiles,n,blocks,34}));
    ZERO_CHECK(model.read({n/8,blocks,2*tiles,8,36}));
    ZERO_CHECK(model.write({a,n,4}));
    return std::optional{std::move(model.value)};
  } else {
    return std::optional<ModeledTraffic>{};
  }
  ZERO_CHECK(model.read({read,4})); ZERO_CHECK(model.write({written,4}));
  return std::optional{std::move(model.value)};
}
}
