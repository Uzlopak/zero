#include "dispatch_analytics.hpp"

namespace zero {
Result<uint64_t> graph_identity(const DispatchGraph& g) {
  ZERO_CHECK(g.dependencies());
  uint64_t hash = 14695981039346656037ull;
  const auto number = [&](uint64_t value) {
    for (unsigned i = 0; i < 8; ++i) { hash ^= (value >> (8*i)) & 255; hash *= 1099511628211ull; }
  };
  const auto text = [&](std::string_view value) {
    number(value.size());
    for (char c : value) { hash ^= static_cast<unsigned char>(c); hash *= 1099511628211ull; }
  };
  number(g.scopes.size()); number(g.dispatches.size()); number(g.commands.size());
  // Signed scope sentinels retain their modulo-2^64 representation in the hash.
  for (const auto& s : g.scopes) { text(s.label); number(uint64_t(s.block)); number(uint64_t(s.pass)); number(uint64_t(s.logical)); }
  for (const auto& d : g.dispatches) {
    text(d.name); text(d.shader); number(d.scope); number(d.registers);
    for (auto n : d.grid) number(n);
    for (auto n : d.workgroup) number(n);
    for (auto n : d.specialization) number(n);
    for (auto n : d.tensor_shape.auxiliary_rows) number(n);
    number(d.tensor_shape.moe_top_k); number(d.tensor_shape.moe_experts);
    number(d.tensor_shape.head_visible_vocab);
    number(d.shader_hash); number(d.submission);
    number(d.subgroup.has_value()); number(d.subgroup.value_or(0));
    number(d.requested_subgroup.has_value()); number(d.requested_subgroup.value_or(0));
    number(d.indirect_buffer); number(d.indirect_offset); number(d.buffers.size());
    for (const auto& b : d.buffers) { number(b.buffer); number(b.binding); number(b.bytes); number(b.writes); }
  }
  for (const auto& c : g.commands) {
    number(c.is_barrier); number(c.dispatch); text(c.purpose);
    if (c.is_barrier) {
      number(c.barrier.srcStageMask); number(c.barrier.dstStageMask);
      number(c.barrier.srcAccessMask); number(c.barrier.dstAccessMask);
    }
  }
  return hash;
}
}
