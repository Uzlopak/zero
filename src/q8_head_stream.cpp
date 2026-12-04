#include "q8_head_stream.hpp"
namespace zero {
Status record_q8_head_stream(KernelBatch& batch,const Buffer& input,uint32_t words,
    const Buffer& sums,uint32_t chunks) {
  if (!words || (chunks!=4 && chunks!=8 && chunks!=16 && chunks!=32) ||
      input.size()<uint64_t(words)*4)
    return failure("invalid head read-stream input or geometry");
  const uint64_t vectors=(uint64_t(words)+3)/4;
  const uint64_t groups=(vectors+128*chunks-1)/(128*chunks);
  if (groups>65535 || sums.size()<groups*8*4)
    return failure("head read-stream grid or checksum extent unsupported");
  return batch.add("Q8 payload read stream","q8_head_stream",{1,words,chunks,1,0,true,2},
      {uint32_t(groups),1,1},{{0,input},{1,sums,true}});
}
}
