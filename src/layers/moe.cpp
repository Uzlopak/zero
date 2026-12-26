#include "layers/moe.hpp"

#include <array>

namespace zero {
namespace {
using Format=Qwen4ZeMatrix::Format;
enum Kernel { router, route, iq4, q4, q8, swiglu, sum, q5, q5e, router_decode, q4_decode, count };
constexpr const char* names[]={"moe_router_block","moe_top","moe_iq4xs","moe_q4k","dense_proj_q8",
    "swiglu","moe_sum","dense_q5k","moe_q5k","moe_router_decode","moe_q4k_decode"};
static_assert(std::size(names)==count);
// Bytes of 256 values of an expert matrix, as packed.
constexpr uint32_t iq4_bytes=136, q4_bytes=144, q5_bytes=176;
// moe_router_decode's groups: sixteen of sixteen experts, and one for the shared gate's row.
constexpr uint32_t decode_experts=256, decode_groups=decode_experts/16+1;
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
  ZERO_ASSIGN(kernels,qwen4_load_kernels(context,directory,names));
  moe.kernels_=std::move(kernels);
  return moe;
}

Status Qwen4ZeMoe::record(ZeBatch& batch, const Qwen4ZeMoeShape& s, const ZeBuffer& x, const ZeBuffer& y,
                          const Weights& w, const Scratch& t, const ZeBuffer& step) const {
  // Everything is checked before the first dispatch, so a refused call leaves the batch as it was. The one
  // exception is w.prepare(): it records the expert cache's dispatches behind the routes, and its failure leaves
  // the ones before it.
  if (!s.used || s.used>s.experts || !s.hidden || s.hidden%256 || !s.width || s.width%256 ||
      s.width>UINT32_MAX/s.used || !s.shared_width || s.shared_width%32 ||
      (w.q5k && (s.width>s.hidden || s.shared_width%256)))  // dense_q5k reads shared_down in blocks of 256
    return failure("Qwen4: unsupported mixture-of-experts shape");
  if (s.used>16 || s.experts>256) return failure("Qwen4: unsupported expert count");  // moe_top
  ZERO_ASSIGN(router_rows,qwen4_router_rows(w.router,s.experts,s.hidden));
  ZERO_ASSIGN(shared_rows,qwen4_router_rows(w.shared_gate_row,1,s.hidden));
  const uint32_t count=w.slots?w.capacity:s.experts;
  // With cached experts, capacity counts the slots in the planes, which layers may share.
  if (count<s.used || (w.slots && (w.q5k || !w.prepare || w.slots->size()<4*s.used)))
    return failure("Qwen4: invalid expert cache binding");
  const Format format=w.q5k?Format::q5k:Format::q8;
  if (w.shared_gate.format()!=format || w.shared_up.format()!=format || w.shared_down.format()!=format)
    return failure("Qwen4: the shared expert's matrices must be Q8_0, or Q5_K with the experts");
  const uint64_t h=s.hidden, wide=s.shared_width, expert_blocks=qwen4_ze_bytes(s.width,h/256);
  const uint64_t gate_bytes=qwen4_ze_bytes(expert_blocks,w.q5k?q5_bytes:iq4_bytes);
  const uint64_t down_bytes=qwen4_ze_bytes(expert_blocks,w.q5k?q5_bytes:q4_bytes);
  for (const auto& [experts,bytes]:{std::pair{&w.gate,gate_bytes},{&w.up,gate_bytes},{&w.down,down_bytes}}) {
    if (!experts->size() || experts->size()%count) return failure("Qwen4: an expert tensor is not whole experts");
    ZERO_CHECK(qwen4_ze_need("mixture-of-experts",{{"expert tensor",*experts,qwen4_ze_bytes(bytes,count)}}));
  }
  ZERO_CHECK(w.shared_gate.holds("mixture-of-experts","shared gate",wide,h));
  ZERO_CHECK(w.shared_up.holds("mixture-of-experts","shared up",wide,h));
  ZERO_CHECK(w.shared_down.holds("mixture-of-experts","shared down",h,wide));
  const uint64_t acts=uint64_t(s.used)*s.width, outputs=qwen4_ze_bytes(s.used,h,4);
  ZERO_CHECK(qwen4_ze_need("mixture-of-experts",{{"x",x,h*4},{"y",y,h*4},
      {"logits",t.logits,uint64_t(s.experts)*4},{"routes",t.routes,uint64_t(s.used)*8},{"gate_sum",t.gate_sum,4},
      {"act",t.act,acts*4},{"outputs",t.outputs,outputs},{"shared_gate",t.shared_gate,wide*4},
      {"shared_up",t.shared_up,wide*4},{"shared_act",t.shared_act,wide*4},{"shared",t.shared,h*4},{"step",step,16}}));
  const auto add=[&](Kernel k, std::array<uint32_t,3> grid, uint32_t group, std::initializer_list<ZeArg> args,
                     bool wait=true) {
    return batch.add(names[k],kernels_[k].kernel,grid,{group,1,1},args,wait);
  };
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto dense=[&](const ZeBuffer& in, const Qwen4ZeMatrix& m, const ZeBuffer& out, uint32_t inputs, uint32_t rows,
                       bool wait) {
    if (w.q5k) return add(q5,{(rows+15)/16,1,1},128,{in,m.words(),out,u(inputs),u(rows)},wait);
    return add(q8,{(rows+15)/16,1,1},128,{in,m.words(),*m.scales(),out,u(inputs),u(rows)},wait);
  };
  // The expert kernels read the routed experts of each tensor, not all of them.
  const auto routed=[&](const ZeBuffer& experts) { return ZeArg(experts).reads(experts.size()/count*s.used); };
  // Dispatches between two barriers run side by side: each group below reads only what the groups
  // before it wrote. First everything that reads the layer input alone.
  constexpr uint32_t high=0x80000000u;
  if (s.hidden==2048 && router_rows==(high|decode_experts) && shared_rows==(high|1u)) {
    // The last group uses the separate high-word shared gate and its scalar destination.
    ZERO_CHECK(add(router_decode,{decode_groups,1,1},128,{x,w.router,w.shared_gate_row,t.logits,t.gate_sum},false));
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
    const std::array<uint32_t,3> gates{(s.width+15)/16,s.used,1}, downs{(s.hidden+15)/16,s.used,1};
    ZERO_CHECK(dense(t.shared_act,w.shared_down,t.shared,s.shared_width,s.hidden,false));
    ZERO_CHECK(add(q5e,gates,128,{x,routed(w.gate),t.routes,t.act,u(s.hidden),u(s.width),u(0)},false));
    ZERO_CHECK(add(q5e,gates,128,{x,routed(w.up),t.routes,t.outputs,u(s.hidden),u(s.width),u(0)}));
    ZERO_CHECK(add(swiglu,{(s.used*s.width/4+127)/128,1,1},128,{t.act,t.outputs,t.act,step,u(s.used*s.width)}));
    ZERO_CHECK(add(q5e,downs,128,{t.act,routed(w.down),t.routes,t.outputs,u(s.width),u(s.hidden),u(s.width)}));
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
