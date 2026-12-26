#include "layers/moe.hpp"

#include <array>

namespace zero {
namespace {
enum Kernel { router, route, iq4, q4, q8, swiglu, sum, q5, q5e, router_decode, q4_decode, count };
constexpr std::array<const char*,count> names{"moe_router_block","moe_top","moe_iq4xs","moe_q4k","dense_proj_q8",
    "swiglu","moe_sum","dense_q5k","moe_q5k","moe_router_decode","moe_q4k_decode"};
}

Result<uint32_t> qwen4_router_rows(const ZeBuffer& weights, uint32_t rows, uint32_t width) {
  if (!rows || rows>256 || !width) return failure("Qwen4: unsupported router shape");
  const size_t elements=size_t(rows)*width;
  if (weights.size()==elements*4) return rows;
  if (width%128==0 && weights.size()==elements*2) return rows|0x80000000u;
  return failure("Qwen4: unsupported router size");
}

Result<Qwen4ZeMoe> Qwen4ZeMoe::create(ZeContext& context, const std::string& directory) {
  Qwen4ZeMoe moe;
  for (const char* name:names) {
    ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,name));
    moe.kernels_.push_back(std::move(kernel));
  }
  return moe;
}

Status Qwen4ZeMoe::record(ZeBatch& batch, const Qwen4ZeMoeShape& s, const ZeBuffer& x, const ZeBuffer& y,
                          const Weights& w, const Scratch& t, const ZeBuffer& step) const {
  // Everything is checked here, so a refused call leaves the batch as it was.
  if (!s.used || s.used>s.experts || !s.hidden || s.hidden%256 || !s.width || s.width%256 ||
      s.width>UINT32_MAX/s.used || !s.shared_width || s.shared_width%32 || (w.q5k && s.width>s.hidden))
    return failure("Qwen4: unsupported mixture-of-experts shape");
  if (s.used>16 || s.experts>256) return failure("Qwen4: unsupported expert count");  // moe_top
  ZERO_ASSIGN(router_rows,qwen4_router_rows(w.router,s.experts,s.hidden));
  ZERO_ASSIGN(shared_rows,qwen4_router_rows(w.shared_gate_row,1,s.hidden));
  const uint32_t count=w.slots?w.capacity:s.experts;
  // With cached experts, capacity counts the slots in the planes, which layers may share.
  if (count<s.used || (w.slots && (w.q5k || !w.prepare || w.slots->size()<4*s.used)))
    return failure("Qwen4: invalid expert cache binding");
  for (const ZeBuffer* experts:{&w.gate,&w.up,&w.down})
    if (!experts->size() || experts->size()%count) return failure("Qwen4: an expert tensor is not whole experts");
  const auto add=[&](Kernel k, std::array<uint32_t,3> grid, uint32_t group, std::initializer_list<ZeArg> args,
                     bool wait=true) {
    return batch.add(names[k],kernels_[k].kernel,grid,{group,1,1},args,wait);
  };
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto dense=[&](const ZeBuffer& in, const Matrix& m, const ZeBuffer& out, uint32_t inputs, uint32_t rows,
                       bool wait) {
    if (w.q5k) return add(q5,{(rows+15)/16,1,1},128,{in,m.words,out,u(inputs),u(rows)},wait);
    return add(q8,{(rows+15)/16,1,1},128,{in,m.words,m.scales,out,u(inputs),u(rows)},wait);
  };
  // The expert kernels read the routed experts of each tensor, not all of them.
  const auto routed=[&](const ZeBuffer& experts) { return ZeArg(experts).reads(experts.size()/count*s.used); };
  // Dispatches between two barriers run side by side: each group below reads only what the groups
  // before it wrote. First everything that reads the layer input alone.
  constexpr uint32_t high=0x80000000u;
  if (s.hidden==2048 && router_rows==(high|256u) && shared_rows==(high|1u)) {
    // The last group uses the separate high-word shared gate and its scalar destination.
    ZERO_CHECK(add(router_decode,{17,1,1},128,{x,w.router,w.shared_gate_row,t.logits,t.gate_sum},false));
  } else {
    ZERO_CHECK(add(router,{(s.experts+15)/16,1,1},128,{x,w.router,t.logits,u(s.hidden),u(router_rows)},false));
    ZERO_CHECK(batch.add("shared_gate",kernels_[router].kernel,{1,1,1},{128,1,1},{x,w.shared_gate_row,t.gate_sum,
        u(s.hidden),u(shared_rows)},false));
  }
  ZERO_CHECK(dense(x,w.shared_gate,t.shared_gate,s.hidden,s.shared_width,false));
  ZERO_CHECK(dense(x,w.shared_up,t.shared_up,s.hidden,s.shared_width,true));
  ZERO_CHECK(add(route,{1,1,1},16,{t.logits,t.routes,u(s.experts),u(s.used)},false));
  // swiglu takes four values per work-item.
  ZERO_CHECK(add(swiglu,{(s.shared_width/4+127)/128,1,1},128,
      {t.shared_gate,t.shared_up,t.shared_act,step,u(s.shared_width)}));
  if (w.q5k) {
    // moe_q5k and dense_q5k, sixteen rows per group: gate into act and up into outputs (larger than act), SiLU(gate) * up
    // in place, then down from act.
    const std::array<uint32_t,3> wide{(s.width+15)/16,s.used,1}, narrow{(s.hidden+15)/16,s.used,1};
    ZERO_CHECK(dense(t.shared_act,w.shared_down,t.shared,s.shared_width,s.hidden,false));
    ZERO_CHECK(add(q5e,wide,128,{x,routed(w.gate),t.routes,t.act,u(s.hidden),u(s.width),u(0)},false));
    ZERO_CHECK(add(q5e,wide,128,{x,routed(w.up),t.routes,t.outputs,u(s.hidden),u(s.width),u(0)}));
    ZERO_CHECK(add(swiglu,{(s.used*s.width/4+127)/128,1,1},128,{t.act,t.outputs,t.act,step,u(s.used*s.width)}));
    ZERO_CHECK(add(q5e,narrow,128,{t.act,routed(w.down),t.routes,t.outputs,u(s.width),u(s.hidden),u(s.width)}));
    return add(sum,{(s.hidden+127)/128,1,1},128,{t.shared,t.gate_sum,t.outputs,t.routes,y,u(s.hidden),u(s.used)});
  }
  if (w.slots) ZERO_CHECK(w.prepare());
  const auto& ids=w.slots?*w.slots:t.routes;
  // X walks routed slots. Y selects 128 rows, spread across four strips for 512-row experts.
  ZERO_CHECK(add(iq4,{s.used,(s.width+127)/128,1},128,{x,routed(w.gate),routed(w.up),ids,t.act,u(s.hidden),u(s.width)},false));
  ZERO_CHECK(dense(t.shared_act,w.shared_down,t.shared,s.shared_width,s.hidden,true));
  // Four SIMD8 subgroups per slot project 32 rows. Slot zero folds all eight
  // results in route order, using the original weights even when IDs are remapped.
  if (s.hidden==2048 && s.width==512 && s.used==8 && t.act.size()<=UINT32_MAX && w.down.size()<=UINT32_MAX &&
      ids.size()<=UINT32_MAX && t.outputs.size()<=UINT32_MAX && t.shared.size()<=UINT32_MAX &&
      t.gate_sum.size()<=UINT32_MAX && t.routes.size()<=UINT32_MAX && y.size()<=UINT32_MAX)
    return add(q4_decode,{s.hidden/32,1,1},256,{t.act,routed(w.down),ids,t.outputs,t.shared,t.gate_sum,t.routes,y});
  // moe_q4k: eight rows per subgroup of 8.
  ZERO_CHECK(add(q4,{(s.hidden+127)/128,s.used,1},128,{t.act,routed(w.down),ids,t.outputs,u(s.width),u(s.hidden),u(s.width)}));
  return add(sum,{(s.hidden+127)/128,1,1},128,{t.shared,t.gate_sum,t.outputs,t.routes,y,u(s.hidden),u(s.used)});
}
}
