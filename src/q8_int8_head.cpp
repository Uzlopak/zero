#include "q8_int8_head.hpp"
#include "int8_activation_planes.hpp"
#include "specialization_ids.hpp"
#include "xmx_decode_record.hpp"
#include <cmath>
namespace zero {
Result<Q8Int8Input> upload_q8_int8_input(VkDeviceContext& ctx,std::span<const float> input) {
  ZERO_ASSIGN(split,split_int8_activations(input,4));
  std::vector<uint32_t> words(split.exponent.size()*64,0);
  std::vector<float> scales(split.exponent.size());
  for (size_t group=0;group<scales.size();++group) {
    if (split.exponent[group]<-80 || split.exponent[group]>80)
      return failure("Q8 INT8 numerical prototype needs normal activation scales",ErrorCode::unsupported);
    scales[group]=std::ldexp(1.f,split.exponent[group]);
    for (uint32_t p=0;p<4;++p) for (uint32_t j=0;j<32;++j)
      words[group*64+p*8+j/4]|=uint32_t(uint8_t(split.values[(group*4+p)*32+j]))<<(8*(j%4));
  }
  ZERO_ASSIGN(coefficients,kernel_upload<uint32_t>(ctx,words));
  ZERO_ASSIGN(scale,kernel_upload<float>(ctx,scales));
  return Q8Int8Input{std::move(coefficients),std::move(scale)};
}
Status record_q8_int8_head(KernelBatch& batch,const Q8Int8Input& x,ModelMatrix w,
                            const Buffer& parameters,const Buffer& logits,uint32_t splits,uint32_t workgroup,
                            const Buffer* tiled_weights,uint32_t planes) {
  if ((splits!=1 && splits!=2 && splits!=4 && splits!=8 && splits!=12 && splits!=16 &&
       splits!=24 && splits!=32 && splits!=64) ||
      (planes!=3 && planes!=4) || !xmx_decode_workgroup_supported(workgroup) || (workgroup/8)%splits ||
      !w.k || w.k%32 || w.k>65536 || !w.n || w.n%8 || uint64_t(w.k)*w.n>UINT32_MAX ||
      w.type!=GgufType::Q8_0 || !w.payload || !w.scales ||
      w.payload->size()<uint64_t(w.k)*w.n || w.scales->size()<((uint64_t(w.k)*w.n/32+1)/2)*4 ||
      x.coefficients.size()!=uint64_t(w.k/32)*64*4 || x.scale.size()!=uint64_t(w.k/32)*4 ||
      parameters.size()<4 || logits.size()<uint64_t(w.n)*4 ||
      (tiled_weights && (w.k%64 || tiled_weights->size()<uint64_t(w.k)*w.n/32*34)))
    return failure("invalid Q8 INT8 head shape, partition or buffers");
  const uint32_t rows_per_group=8*(workgroup/8/splits);
  return batch.add("Q8 INT8 XMX head","q8_int8_head",
      {planes,w.k,w.n,splits,(INKLING_MOE_M1_WG_CODE(workgroup)<<INKLING_MOE_M1_WG_SHIFT)|
          (tiled_weights?Q8_INT8_HEAD_TILED:0),true,8},
      {(w.n+rows_per_group-1)/rows_per_group,1,1},
      {{0,x.coefficients},{1,x.scale},{2,tiled_weights?*tiled_weights:*w.payload},
       {3,tiled_weights?*tiled_weights:*w.scales},{4,logits,true},{5,parameters}});
}
}
