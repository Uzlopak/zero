#pragma once
// The activation buffers every Qwen4 layer reuses on Level Zero (internal to qwen4_ze*.cpp). The MTP block
// borrows them too: its batch runs between the trunk's, never beside them.
#include "qwen4/ze/qwen4_ze.hpp"

namespace zero {
struct Qwen4Ze::Shared {
  const ZeBuffer *residual, *block, *normed, *low, *gate, *mixed, *norms;         // hyper-connections
  const ZeBuffer *projected, *rates, *conv, *delta, *gated;                       // delta net
  const ZeBuffer *qg, *k, *v, *q, *partials, *attended;                           // attention
  const ZeBuffer *index_q, *index_k, *scores, *cells;                             // its indexer (QSA)
  const ZeBuffer *output=nullptr;                                                // output matrix
  const ZeBuffer *logits, *routes, *gate_sum, *e_act, *outputs;   // experts
  const ZeBuffer *s_gate, *s_up, *s_act, *shared;
  const ZeBuffer *embedding, *key, *key_normed, *value, *query, *ple_gated, *ple_normed;
  const ZeBuffer *vocab_logits, *vocab_partials, *sample_partials;
  // The MTP block's own: its residual streams, the token embedding, the joined input, the logits.
  const ZeBuffer *draft_residual=nullptr, *draft_embedding=nullptr, *joined=nullptr, *draft_logits=nullptr,
      *draft_partials=nullptr;
};
}
