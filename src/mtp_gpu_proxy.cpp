#include "mtp_gpu.hpp"
#include "q2_head_gpu.hpp"
#include "q2_head_select.hpp"

namespace zero {
Result<ModelHeadResult> MtpDrafter::record_proxy_head(KernelBatch& batch,const Buffer& input,
    ModelMatrix head,float cap) {
  ZERO_ASSIGN(coarse,make(size_t(vocab_)*sizeof(float)));
  ZERO_ASSIGN(selected,make(64*8));
  ZERO_ASSIGN(logits,make(size_t(head.n)*sizeof(float)));
  ZERO_ASSIGN(partials,make(64*8));
  ZERO_ASSIGN(coarse_cap,make(sizeof(float))); // Uncapped coarse order avoids saturated ties.
  ZERO_ASSIGN(exact_cap,make(sizeof(float)));
  exact_cap->data<float>()[0]=cap>0?cap:0;
  ZERO_CHECK(record_q2_head_scores(batch,{proxy_payload_,proxy_scales_,head.k,head.n},
      input,*coarse_cap,*coarse,vocab_));
  ZERO_ASSIGN(scratch,record_q2_head_shortlist(ctx_,batch,*coarse,vocab_,*selected));
  for (auto& owner:scratch) storage_.push_back(std::move(owner));
  ZERO_CHECK(record_q8_head_rescore(batch,head,input,*selected,*exact_cap,*logits,*partials,vocab_));
  return ModelHeadResult{logits,partials,64};
}
}
