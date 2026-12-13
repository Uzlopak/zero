#pragma once
// The activation buffers every Qwen4 layer reuses on Level Zero (internal to qwen4_ze*.cpp). The MTP block
// borrows them too: its batch runs between the trunk's, never beside them.
#include "runner/ze.hpp"

namespace zero {
struct Qwen4Ze::Shared {
  const ZeBuffer *residual=nullptr, *block=nullptr, *normed=nullptr, *low=nullptr, *gate=nullptr, *mixed=nullptr, *norms=nullptr;  // hyper-connections
  const ZeBuffer *projected=nullptr, *rates=nullptr, *conv=nullptr, *delta=nullptr, *gated=nullptr;  // delta net
  const ZeBuffer *qg=nullptr, *k=nullptr, *v=nullptr, *q=nullptr, *partials=nullptr, *attended=nullptr;  // attention
  const ZeBuffer *index_q=nullptr, *index_k=nullptr, *scores=nullptr, *cells=nullptr;  // its indexer (QSA)
  const ZeBuffer *output=nullptr;  // output matrix
  const ZeBuffer *logits=nullptr, *routes=nullptr, *gate_sum=nullptr, *e_act=nullptr, *outputs=nullptr;  // experts
  const ZeBuffer *s_gate=nullptr, *s_up=nullptr, *s_act=nullptr, *shared=nullptr;
  const ZeBuffer *embedding=nullptr, *key=nullptr, *key_normed=nullptr, *value=nullptr, *query=nullptr, *ple_gated=nullptr, *ple_normed=nullptr;
  const ZeBuffer *vocab_logits=nullptr, *vocab_partials=nullptr, *sample_partials=nullptr;
  // The MTP block's own: its residual streams, the token embedding, the joined input, the logits.
  const ZeBuffer *draft_residual=nullptr, *draft_embedding=nullptr, *joined=nullptr, *draft_logits=nullptr,
      *draft_partials=nullptr;
};
}
