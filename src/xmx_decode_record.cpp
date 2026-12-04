#include "xmx_decode_record.hpp"
#include "specialization_ids.hpp"
#include "model_moe.hpp"

namespace zero {
namespace {
constexpr uint32_t h=2304,n=1152,top=8;
[[nodiscard]] Status validate_buffers(uint32_t experts,const XmxDecodeBuffers& b,uint32_t k_splits,bool device_routes) {
  if (k_splits!=1 && k_splits!=2 && k_splits!=4 && k_splits!=8 && k_splits!=16 && k_splits!=32)
    return failure("M1 XMX K split must be 1, 2, 4, 8, 16 or 32");
  const size_t weight_bytes=size_t(experts)*2*n*(h/64)*36;
  if (experts<top || b.input.size()<h*sizeof(float) || b.weights.size()<weight_bytes ||
      b.parameters.size()<3*sizeof(float) || b.routes.size()<top*sizeof(ModelMoeRoute) ||
      b.gate_scale.size()<size_t(experts)*sizeof(float) || b.step.size()<4*sizeof(uint32_t) ||
      b.planes.size()!=3*h*sizeof(uint16_t) || b.invalid.size()<4*sizeof(uint32_t) ||
      b.handoff.size()<top*n*sizeof(float))
    return failure("invalid M1 XMX screen buffers or expert count");
  if ((!device_routes && !b.routes.mapped()) || !b.step.mapped() || b.step.data<uint32_t>()[1]!=1u)
    return failure("M1 screen requires mapped routes and one active input row");
  for (uint32_t slot=0;!device_routes && slot<top;++slot)
    if (b.routes.data<ModelMoeRoute>()[slot].expert>=experts)
      return failure("M1 screen route is outside its expert bank");
  return {};
}
PipelineSpec specialization(uint32_t experts,uint32_t k_splits,uint32_t workgroup,uint32_t tiles=1) {
  return {1,h,n,experts,INKLING_MOE_PACKED|k_splits|
      (INKLING_MOE_M1_WG_CODE(workgroup)<<INKLING_MOE_M1_WG_SHIFT)|
      (tiles<<INKLING_MOE_M1_TILES_SHIFT),true,16};
}
[[nodiscard]] Status record_pack(KernelBatch& batch,const XmxDecodeBuffers& b) {
  return batch.add("M1 activation planes","inkling_moe_m1_pack",{1,h,n,1,0,true,16},{1,1,1},
      {{0,b.input},{1,b.planes,true},{2,b.invalid,true},{10,b.step}});
}
[[nodiscard]] Status record_fallback(KernelBatch& batch,uint32_t experts,const XmxDecodeBuffers& b) {
  // Both writers read the same freshly published flag. Their uniform predicates
  // are complementary; KernelBatch publishes SituHandoff to the following consumer.
  return batch.add("M1 exact packing fallback","inkling_moe_m1_xmx_fallback",{1,h,n,experts,INKLING_MOE_PACKED,true,16},{},
      {{0,b.input},{1,b.weights},{6,b.handoff,true},{8,b.parameters},{9,b.routes},
       {10,b.gate_scale},{11,b.invalid}},0,&b.invalid,sizeof(uint32_t));
}
}
Status record_xmx_decode_candidate(KernelBatch& batch,uint32_t experts,const XmxDecodeBuffers& b,uint32_t k_splits,bool device_routes,uint32_t workgroup,uint32_t output_tiles,bool activation_ready) {
  ZERO_CHECK(validate_buffers(experts,b,k_splits,device_routes));
  if (!xmx_decode_workgroup_supported(workgroup)) return failure("unsupported M1 XMX workgroup");
  if (output_tiles!=1 && output_tiles!=2) return failure("M1 XMX output tiles must be 1 or 2");
  if ((workgroup/8u)%k_splits || n%(4u*(workgroup/8u/k_splits)*output_tiles))
    return failure("M1 XMX workgroup requires full output tiles and K chains");
  if (!activation_ready) ZERO_CHECK(record_pack(batch,b));
  ZERO_CHECK(batch.add("M1 XMX gate and up","inkling_moe_m1_xmx",
      specialization(experts,k_splits,workgroup,output_tiles),{n/(4u*(workgroup/8u/k_splits)*output_tiles),top,1},
      {{0,b.input},{1,b.weights},{6,b.handoff,true},{8,b.parameters},{9,b.routes},
       {10,b.gate_scale},{11,b.invalid},{12,b.planes}}));
  return record_fallback(batch,experts,b);
}
Status record_xmx_decode_global(KernelBatch& batch,uint32_t experts,const XmxDecodeBuffers& b,
    Buffer& partials,uint32_t k_splits,uint32_t workgroup,bool device_routes) {
  ZERO_CHECK(validate_buffers(experts,b,k_splits,device_routes));
  if (!xmx_decode_workgroup_supported(workgroup) || (n/4u*k_splits)%(workgroup/8u) ||
      partials.size()<size_t(k_splits)*top*n*2u*sizeof(float))
    return failure("invalid M1 global reduction buffers or workgroup");
  ZERO_CHECK(record_pack(batch,b));
  const auto spec=specialization(experts,k_splits,workgroup);
  ZERO_CHECK(batch.add("M1 XMX gate and up","inkling_moe_m1_xmx_global",spec,{(n/4u*k_splits)/(workgroup/8u),top,1},
      {{1,b.weights},{9,b.routes},{11,b.invalid},{12,b.planes},{13,partials,true}}));
  ZERO_CHECK(batch.add("M1 global reduce and SwiGLU","inkling_moe_m1_reduce",spec,{n/128u,top,1},
      {{6,b.handoff,true},{8,b.parameters},{9,b.routes},{10,b.gate_scale},{11,b.invalid},{13,partials}}));
  return record_fallback(batch,experts,b);
}
}
