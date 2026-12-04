#include "q2_head_gpu.hpp"
#include "specialization_ids.hpp"
#include <array>
namespace zero {
Status record_q2_head_scores(KernelBatch& batch,Q2HeadGpuView w,const Buffer& input,
    const Buffer& cap,const Buffer& output,uint32_t visible) {
  if (!w.k || w.k%32 || w.k>4096 || !w.n || !visible || visible>w.n ||
      visible>65535u*Q2_HEAD_SCORE_ROWS)
    return failure("unsupported Q2 GPU head geometry",ErrorCode::unsupported);
  const uint64_t blocks=uint64_t(w.n)*(w.k/32);
  if (input.size()<uint64_t(w.k)*4 || w.payload.size()<blocks*8 ||
      w.scales.size()<((blocks+1)/2)*4 || cap.size()<4 || output.size()<uint64_t(visible)*4)
    return failure("Q2 GPU head buffer is truncated");
  for (const Buffer* source:std::array{&input,&w.payload,&w.scales,&cap})
    if (&output==source || (output.handle() && output.handle()==source->handle()))
      return failure("Q2 GPU output must not alias an input");
  // specialization_ids.hpp also defines the shader's K/N declarations and tile size.
  return batch.add("Q2 draft head scores","q2_head_score",{1,w.k,visible,1,0,true,5},
      {(visible+Q2_HEAD_SCORE_ROWS-1)/Q2_HEAD_SCORE_ROWS,1,1},
      {{0,input},{1,w.payload},{2,w.scales},{3,cap},{4,output,true}});
}
}
