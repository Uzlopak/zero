#include "q8_int8_batch.hpp"
namespace zero {
Status prepare_q8_int8_batch(KernelBatch& batch,const Buffer& input,Q8Int8BatchView x,
    const Buffer& step,const Buffer& admitted,const Buffer& fallback) {
  if ((x.rows!=4 && x.rows!=8) || !x.k || x.k%64 || x.k>65536 ||
      input.size()<uint64_t(x.rows)*x.k*4 || x.coefficients.size()!=uint64_t(x.rows)*x.k*4 ||
      x.scale.size()!=uint64_t(x.rows)*(x.k/32)*4 || step.size()<16 || admitted.size()<16 || fallback.size()<16 ||
      &admitted==&fallback || &admitted==&step || &fallback==&step ||
      (admitted.handle() && (admitted.handle()==fallback.handle() || admitted.handle()==step.handle())) ||
      (fallback.handle() && fallback.handle()==step.handle()))
    return failure("invalid INT8 preparation shape or buffers");
  return batch.add("Q8 INT8 activation preparation","q8_int8_batch_prepare",{x.rows,x.k,1,1,0,true,6},
      {1,1,1},{{0,input},{1,x.coefficients,true},{2,x.scale,true},{3,step},
       {4,admitted,true},{5,fallback,true}});
}
}
