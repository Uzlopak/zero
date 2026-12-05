// Draft stopping: after each proposal the GPU computes its probability and
// clears the next step's dispatch arguments when it falls below draft_p_min.
#include "qwen35_gpu.hpp"
#include "qwen35_step.hpp"

#include <algorithm>

namespace zero {
// Modes of qwen35_draft_gate.comp: 0 sums a tile, 1 decides, 2 finishes.
// `draft` counts from 1; the last decision writes arguments nothing reads.
Status Qwen35Gpu::append_gate(Graph& g, uint32_t draft, const Buffer& proposal, uint32_t mode) {
  const uint32_t visible=options_.visible?std::min(options_.visible,c_.vocab):c_.vocab;
  const uint32_t tiles=(visible+1023)/1024;
  const Buffer& exact=*g.logits;
  const Buffer& screen=g.screen?*g.screen:*g.logits;
  const KernelGate& next=gates_[std::min<size_t>(draft,gates_.size()-1)];
  const char* names[]={"draft probability","draft decide next","draft finish"};
  return g.batch->add(names[mode],"qwen35_draft_gate",{draft,KernelGate::kSlots,visible,1,mode},
      {mode?1:tiles,1,1},{{0,screen},{1,exact},{2,proposal},{3,*gate_partials_,true},{4,*gate_state_,true},
       {5,next.args,true},{6,next.grids},{7,*verify_.step,true},{8,*verify_.ids,true}});
}
}
