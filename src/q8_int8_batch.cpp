#include "q8_int8_batch.hpp"
#include "int8_activation_planes.hpp"
#include "specialization_ids.hpp"
#include "xmx_decode_record.hpp"
#include <cmath>
namespace zero {
Result<Q8Int8BatchInput> upload_q8_int8_batch(VkDeviceContext& ctx,std::span<const float> x,
    uint32_t rows,uint32_t k) {
  if ((rows!=4 && rows!=8) || !k || k%64 || k>65536 || x.size()!=uint64_t(rows)*k)
    return failure("Q8 batch prototype requires four/eight complete K64 rows");
  const uint32_t groups=k/32;
  std::vector<uint32_t> words(size_t(rows/2)*groups*64,0);
  std::vector<float> scales(size_t(rows)*groups);
  for (uint32_t r=0;r<rows;++r) {
    ZERO_ASSIGN(split,split_int8_activations(x.subspan(size_t(r)*k,k),3));
    for (uint32_t g=0;g<groups;++g) {
      if (split.exponent[g]<-80 || split.exponent[g]>80)
        return failure("Q8 batch prototype needs normal activation scales",ErrorCode::unsupported);
      scales[r*groups+g]=std::ldexp(1.f,split.exponent[g]);
      for (uint32_t p=0;p<3;++p) for (uint32_t j=0;j<32;++j)
        words[(size_t(r/2)*groups+g)*64+(r%2)*32+p*8+j/4]|=
            uint32_t(uint8_t(split.values[(g*3+p)*32+j]))<<(8*(j%4));
    }
  }
  ZERO_ASSIGN(coefficients,kernel_upload<uint32_t>(ctx,words));
  ZERO_ASSIGN(scale,kernel_upload<float>(ctx,scales));
  return Q8Int8BatchInput{std::move(coefficients),std::move(scale),rows,k};
}
Status record_q8_int8_batch(KernelBatch& batch,Q8Int8BatchView x,const Buffer& weights,
    uint32_t n,const Buffer& parameters,const Buffer& logits,const Buffer& step,
    uint32_t splits,uint32_t workgroup,const Buffer* plain_scales) {
  if ((x.rows!=4 && x.rows!=8) || !x.k || x.k%64 || x.k>65536 || !n || n%8 ||
      uint64_t(x.k)*n>UINT32_MAX || (splits!=1 && splits!=2 && splits!=4 && splits!=8 && splits!=16) ||
      !xmx_decode_workgroup_supported(workgroup) || (workgroup/8)%splits ||
      weights.size()<(plain_scales?uint64_t(n)*x.k:uint64_t(n)*x.k/32*34) ||
      (plain_scales && plain_scales->size()<((uint64_t(n)*x.k/32+1)/2)*4) ||
      step.size()<16 || parameters.size()<4 ||
      logits.size()<uint64_t(x.rows)*n*4 || x.coefficients.size()!=uint64_t(x.rows/2)*(x.k/32)*64*4 ||
      x.scale.size()!=uint64_t(x.rows)*(x.k/32)*4)
    return failure("invalid batched Q8 INT8 shape, partition or buffers");
  const uint32_t columns=8*(workgroup/8/splits);
  return batch.add("Q8 batched INT8 XMX head","q8_int8_batch",
      {x.rows,x.k,n,splits,(INKLING_MOE_M1_WG_CODE(workgroup)<<INKLING_MOE_M1_WG_SHIFT)|
          (plain_scales?0:Q8_INT8_HEAD_TILED),true,7},
      {(n+columns-1)/columns,1,1},{{0,x.coefficients},{1,x.scale},{2,weights},
       {3,parameters},{4,logits,true},{5,step},{6,plain_scales?*plain_scales:weights}});
}
}
