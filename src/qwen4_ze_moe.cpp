#include "qwen4_ze_moe.hpp"

#include <array>

namespace zero {
namespace {
enum Kernel { router, route, iq4, q4, q8, swiglu, sum, count };
constexpr std::array<const char*,count> names{"moe_router_block","moe_top","moe_iq4xs","moe_q4k","dense_proj_q8",
    "swiglu","moe_sum"};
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
  if (!s.used || s.used>s.experts || s.hidden%256 || s.width%256 || s.shared_width%32)
    return failure("Qwen4: unsupported mixture-of-experts shape");
  const auto add=[&](Kernel k, std::array<uint32_t,3> grid, uint32_t group, std::initializer_list<ZeArg> args,
                     bool wait=true) {
    return batch.add(names[k],kernels_[k].kernel,grid,{group,1,1},args,wait);
  };
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  if (s.used>16 || s.experts>256) return failure("Qwen4: unsupported expert count");  // moe_top
  const auto dense=[&](const ZeBuffer& in, const Matrix& m, const ZeBuffer& out, uint32_t inputs, uint32_t rows,
                       bool wait) {
    return add(q8,{(rows+15)/16,1,1},128,{in,m.words,m.scales,out,u(inputs),u(rows)},wait);
  };
  // Dispatches between two barriers run side by side: each group below reads only what the groups
  // before it wrote. First everything that reads the layer input alone.
  ZERO_CHECK(add(router,{(s.experts+15)/16,1,1},128,{x,w.router,t.logits,u(s.hidden),u(s.experts)},false));
  ZERO_CHECK(batch.add("shared_gate",kernels_[router].kernel,{1,1,1},{128,1,1},{x,w.shared_gate_row,t.gate_sum,
      u(s.hidden),u(1)},false));
  ZERO_CHECK(dense(x,w.shared_gate,t.shared_gate,s.hidden,s.shared_width,false));
  ZERO_CHECK(dense(x,w.shared_up,t.shared_up,s.hidden,s.shared_width,true));
  ZERO_CHECK(add(route,{1,1,1},16,{t.logits,t.routes,u(s.experts),u(s.used)},false));
  ZERO_CHECK(add(swiglu,{(s.shared_width+127)/128,1,1},128,
      {t.shared_gate,t.shared_up,t.shared_act,step,u(s.shared_width)}));
  // moe_iq4xs: gate, up and SiLU, one row per subgroup of 8, 16 rows per group.
  ZERO_CHECK(add(iq4,{(s.width+15)/16,s.used,1},128,{x,w.gate,w.up,t.routes,t.act,u(s.hidden),u(s.width)},false));
  ZERO_CHECK(dense(t.shared_act,w.shared_down,t.shared,s.shared_width,s.hidden,true));
  // moe_q4k: eight rows per subgroup of 8.
  ZERO_CHECK(add(q4,{(s.hidden+127)/128,s.used,1},128,{t.act,w.down,t.routes,t.outputs,u(s.width),u(s.hidden),u(s.width)}));
  return add(sum,{(s.hidden+127)/128,1,1},128,{t.shared,t.gate_sum,t.outputs,t.routes,y,u(s.hidden),u(s.used)});
}
}
