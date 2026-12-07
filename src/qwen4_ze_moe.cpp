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
  const auto add=[&](Kernel k, std::array<uint32_t,3> grid, uint32_t group, std::initializer_list<ZeArg> args) {
    return batch.add(names[k],kernels_[k].kernel,grid,{group,1,1},args);
  };
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  if (s.used>16 || s.experts>256) return failure("Qwen4: unsupported expert count");  // moe_top
  ZERO_CHECK(add(router,{(s.experts+15)/16,1,1},128,{x,w.router,t.logits,u(s.hidden),u(s.experts)}));
  ZERO_CHECK(batch.add("shared_gate",kernels_[router].kernel,{1,1,1},{128,1,1},{x,w.shared_gate_row,t.gate_sum,u(s.hidden),u(1)}));
  ZERO_CHECK(add(route,{1,1,1},16,{t.logits,t.routes,u(s.experts),u(s.used)}));
  const auto expert=[&](Kernel k, const ZeBuffer& in, const ZeBuffer& weights, const ZeBuffer& out, uint32_t inputs,
                        uint32_t rows, uint32_t stride) {
    // moe_q4k takes eight rows per subgroup of 8, moe_iq4xs one per subgroup of 16.
    const uint32_t group=k==q4?128:8;
    return add(k,{(rows+group-1)/group,s.used,1},128,{in,weights,t.routes,out,u(inputs),u(rows),u(stride)});
  };
  ZERO_CHECK(expert(iq4,x,w.gate,t.gate,s.hidden,s.width,0));
  ZERO_CHECK(expert(iq4,x,w.up,t.up,s.hidden,s.width,0));
  const uint32_t acts=s.used*s.width;
  ZERO_CHECK(add(swiglu,{(acts+127)/128,1,1},128,{t.gate,t.up,t.act,step,u(acts)}));
  ZERO_CHECK(expert(q4,t.act,w.down,t.outputs,s.width,s.hidden,s.width));
  const auto dense=[&](const ZeBuffer& in, const Matrix& m, const ZeBuffer& out, uint32_t inputs, uint32_t rows) {
    return add(q8,{(rows+15)/16,1,1},128,{in,m.words,m.scales,out,u(inputs),u(rows)});
  };
  ZERO_CHECK(dense(x,w.shared_gate,t.shared_gate,s.hidden,s.shared_width));
  ZERO_CHECK(dense(x,w.shared_up,t.shared_up,s.hidden,s.shared_width));
  ZERO_CHECK(add(swiglu,{(s.shared_width+127)/128,1,1},128,
      {t.shared_gate,t.shared_up,t.shared_act,step,u(s.shared_width)}));
  ZERO_CHECK(dense(t.shared_act,w.shared_down,t.shared,s.shared_width,s.hidden));
  return add(sum,{(s.hidden+127)/128,1,1},128,{t.shared,t.gate_sum,t.outputs,t.routes,y,u(s.hidden),u(s.used)});
}
}
