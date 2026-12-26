// The mixture of experts of one layer of the verify trunk.
#include "speculation/verify.hpp"
#include "layers/moe.hpp"

namespace zero {
Status Qwen4ZeVerify::record_experts(ZeBatch& batch, uint32_t i) {
  const auto p="blk."+std::to_string(i)+".";
  const uint32_t m=width, hidden=c_.hidden;
  const auto u=ZeArg::u32;
  const ZeArg run(step_,0);
  const auto add=[&](const char* kernel, std::array<uint32_t,3> grid, std::initializer_list<ZeArg> args,
                     bool wait=true) { return dispatch(batch,kernel,grid,args,wait); };
  const auto q8=[&](const char* name, const ZeArg& x, const ZeArg& words, const ZeArg& scales, const ZeArg& y,
                    uint32_t k, uint32_t n, bool wait=true) { return project(batch,name,x,words,scales,y,k,n,wait); };
  const auto& routes=w_.expert_buffer(i,buffer("routes"));
  const uint32_t n=c_.experts, used=c_.experts_used, width_=c_.expert_width, shared=c_.shared_width;
  ZERO_ASSIGN(router,w_.router(p+"ffn_gate_inp.weight",n,hidden));
  ZERO_ASSIGN(shared_row,w_.router(p+"ffn_gate_inp_shexp.weight",1,hidden));
  ZERO_ASSIGN(router_rows,qwen4_router_rows(*router,n,hidden));
  ZERO_ASSIGN(shared_rows,qwen4_router_rows(*shared_row,1,hidden));
  ZERO_ASSIGN(planes,w_.expert_planes(c_,i,false));
  const auto [gate,up,down]=planes;
  ZERO_ASSIGN(sg,w_.q8_tiled(p+"ffn_gate_shexp.weight",shared,hidden));
  ZERO_ASSIGN(su,w_.q8_tiled(p+"ffn_up_shexp.weight",shared,hidden));
  ZERO_ASSIGN(sd,w_.q8_tiled(p+"ffn_down_shexp.weight",hidden,shared));
  if (used>16 || n>256 || width_%128 || hidden%128) return failure("Qwen4: unsupported mixture-of-experts shape");
  constexpr uint32_t high=0x80000000u;
  if (kernels_.contains("moe_router_decode") && hidden==2048 && router_rows==(high|256u) && shared_rows==(high|1u)) {
    ZERO_CHECK(add("moe_router_decode",{17,m,1},{buffer("mixed"),*router,*shared_row,buffer("logits"),buffer("gate_sum")},false));
  } else {
    ZERO_CHECK(add("moe_router_m8",{(n+15)/16,1,1},{buffer("mixed"),*router,buffer("logits"),u(m),u(hidden),u(router_rows),
        u(n)},false));
    ZERO_CHECK(batch.add("shared_router_m",kernels_.at("moe_router_m8").kernel,{1,1,1},{128,1,1},{buffer("mixed"),
        *shared_row,buffer("gate_sum"),u(m),u(hidden),u(shared_rows),u(16)},false));
  }
  ZERO_CHECK(q8("shared_gate",buffer("mixed"),*sg.words,*sg.scales,buffer("s_gate"),hidden,shared,false));
  ZERO_CHECK(q8("shared_up",buffer("mixed"),*su.words,*su.scales,buffer("s_up"),hidden,shared));
  ZERO_CHECK(batch.add("moe_top",kernels_.at("moe_top").kernel,{m,1,1},{16,1,1},
      {buffer("logits"),routes,u(n),u(used)},false));
  // ZERO_ZE_ROUTES=1: each layer's routes kept in the log (a measurement of the experts a step reads).
  if (route_log_) ZERO_CHECK(add("route_log",{(m*2*used+127)/128,1,1},{routes,*route_log_,u(m*2*used),u(i*m*2*used)},false));
  // swiglu takes four values per work-item.
  if (shared%4) return failure("Qwen4: the shared expert width must be a multiple of 4");
  ZERO_CHECK(add("swiglu",{(m*shared/4+127)/128,1,1},{buffer("s_gate"),buffer("s_up"),buffer("s_act"),run,u(shared)}));
  if (auto* cache=w_.experts()) ZERO_CHECK(cache->record(batch,i,routes,m));
  // Four SIMD8 subgroups share each 32-row IQ4_XS tile. The first token to route
  // to an expert computes all matches, preserving each token's decode order.
  constexpr uint32_t iq_rows=32;
  ZERO_CHECK(batch.add("moe_iq4xs_m8",kernels_.at("moe_iq4xs_m8").kernel,{width_/iq_rows,m*used,1},{iq_rows,1,1},
      {buffer("mixed"),*gate,*up,routes,buffer("e_act"),u(hidden),u(width_),u(used),u(m)},false));
  // The model's 512-wide down matrix has a projection of its own, with the same bits and four rows sharing each load
  // of the activations. On wider inputs it is slower than dense_proj_q8_m8.
  if (shared==512 && hidden==2048)
    ZERO_CHECK(batch.add("shared_down",kernels_.at("shared_down_verify").kernel,{hidden/32,1,1},{64,1,1},
        {buffer("s_act"),*sd.words,*sd.scales,buffer("shared"),u(shared),u(hidden),u(m)},true));
  else ZERO_CHECK(q8("shared_down",buffer("s_act"),*sd.words,*sd.scales,buffer("shared"),shared,hidden));
  ZERO_CHECK(add("moe_q4k_m8",{(hidden+127)/128,m*used,1},{buffer("e_act"),*down,routes,buffer("outputs"),
      u(width_),u(hidden),u(width_),u(used),u(m)}));
  return add("moe_sum",{(hidden+127)/128,m,1},{buffer("shared"),buffer("gate_sum"),buffer("outputs"),routes,
      buffer("block"),u(hidden),u(used)});
}
}
