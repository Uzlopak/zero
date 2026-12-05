// Drafting: propose with the trailing block, check the proposals in one trunk
// batch, then commit the accepted prefix. Pairing follows llama.cpp's driver:
// draft position p takes token p and the trunk's hidden row p-1.
#include "q8_codec.hpp"
#include "qwen35_gpu.hpp"
#include "qwen35_ops.hpp"
#include "qwen35_step.hpp"

#include <algorithm>
#include <cstring>

namespace zero {
Result<std::vector<float>> Qwen35Gpu::normed(const std::string& weight, std::span<const float> x) {
  ZERO_ASSIGN(w,floats(weight,x.size()));
  std::vector<float> y(x.begin(),x.end());
  ZERO_CHECK(qwen35_rms_norm(y,{w->data<float>(),x.size()},c_.epsilon));
  return y;
}

Status Qwen35Gpu::run_draft(Graph& g, std::span<const uint32_t> tokens, std::span<const float> states) {
  ZERO_ASSIGN(embedding,tensor("token_embd.weight",GgufType::Q8_0,size_t(c_.hidden)*c_.vocab));
  const size_t row=size_t(c_.hidden)/32*34, hidden=c_.hidden;
  const auto p="blk."+std::to_string(c_.blocks)+".";
  std::vector<float> embedded(hidden);
  for (size_t i=0;i<tokens.size();++i) {
    ZERO_CHECK(q8_decode_row({file_.data()+embedding->byte_offset+tokens[i]*row,row},embedded));
    ZERO_ASSIGN(e,normed(p+"nextn.enorm.weight",embedded));
    ZERO_ASSIGN(s,normed(p+"nextn.hnorm.weight",states.subspan(i*hidden,hidden)));
    float* joined=g.joined->data<float>()+i*2*hidden;
    std::ranges::copy(e,joined);
    std::ranges::copy(s,joined+hidden);
  }
  *g.step->data<Qwen35Step>()={draft_position_,uint32_t(tokens.size()),c_.epsilon,c_.rope_base};
  failed_=true;
  ZERO_CHECK(g.batch->run(profiling_));
  if (profiling_) ZERO_CHECK(append_profile(*g.batch,uint32_t(tokens.size()),draft_position_));
  failed_=false;
  draft_position_+=uint32_t(tokens.size());
  return {};
}

Status Qwen35Gpu::catch_up(std::span<const uint32_t> tokens, const float* rows) {
  const size_t hidden=c_.hidden;
  // Row i pairs with the token after it, so shift by the carried state.
  std::vector<float> states(draft_state_);
  states.insert(states.end(),rows,rows+(tokens.size()-1)*hidden);
  for (size_t done=0;done<tokens.size();) {
    const bool wide=draft_wide_.batch && tokens.size()-done>1;
    const size_t count=wide?std::min<size_t>(tokens.size()-done,draft_wide_.width):1;
    ZERO_CHECK(run_draft(wide?draft_wide_:draft_step_,tokens.subspan(done,count),
        std::span(states).subspan(done*hidden,count*hidden)));
    done+=count;
  }
  draft_state_.assign(rows+(tokens.size()-1)*hidden,rows+tokens.size()*hidden);
  return {};
}

Result<std::span<const float>> Qwen35Gpu::probe_draft(uint32_t token) {
  if (failed_ || !options_.draft || token>=c_.vocab || position_>=positions_)
    return failure("Qwen3.5: draft probe unavailable");
  ZERO_CHECK(run_draft(draft_one_,std::span<const uint32_t>(&token,1),draft_state_));
  return std::span<const float>{draft_one_.logits->data<float>(),c_.vocab};
}

Result<std::vector<uint32_t>> Qwen35Gpu::speculate(uint32_t pending) {
  if (failed_) return failure("Qwen3.5: an earlier step failed; recreate the runner");
  if (!options_.draft) return failure("Qwen3.5: drafting is disabled");
  if (!position_ || draft_position_!=position_) return failure("Qwen3.5: speculate follows a prefill");
  if (pending>=c_.vocab || position_>=positions_) return failure("Qwen3.5: token or position out of range");
  const auto argmax=[&](const float* logits) {
    return uint32_t(std::max_element(logits,logits+c_.vocab)-logits);
  };
  const uint32_t start=position_, limit=std::min(options_.draft,positions_-position_-1);
  // Propose. The first step reads the real hidden row; later ones their own.
  std::vector<uint32_t> batch{pending};
  std::vector<float> state=draft_state_;
  for (uint32_t i=0;i<limit;++i) {
    ZERO_CHECK(run_draft(draft_one_,std::span(batch).subspan(i,1),state));
    batch.push_back(argmax(draft_one_.logits->data<float>()));
    state.assign(draft_one_.hidden->data<float>(),draft_one_.hidden->data<float>()+c_.hidden);
  }
  // Only the first draft step's cache row used the real state.
  draft_position_=limit?start+1:start;
  // Check, then commit the consumed prefix.
  Graph& graph=limit?verify_:decode_;
  ZERO_CHECK(advance(graph,batch));
  uint32_t good=0;
  while (good<limit && batch[good+1]==argmax(graph.logits->data<float>()+size_t(good)*c_.vocab)) ++good;
  std::vector<uint32_t> out(batch.begin()+1,batch.begin()+1+good);
  out.push_back(argmax(graph.logits->data<float>()+size_t(good)*c_.vocab));
  if (limit) {
    *graph.commit_step->data<Qwen35Step>()={start,good+1,c_.epsilon,c_.rope_base};
    failed_=true;
    ZERO_CHECK(graph.commit->run(profiling_));
    if (profiling_) ZERO_CHECK(append_profile(*graph.commit,good+1,start));
    failed_=false;
  }
  position_=start+good+1;
  drafted_+=limit; accepted_+=good;
  const float* rows=graph.hidden->data<float>();
  if (!limit) {
    ZERO_CHECK(catch_up(std::span(batch).first(1),rows));
  } else {
    // Position `start` is done; redo the accepted drafts with real rows.
    draft_state_.assign(rows,rows+c_.hidden);
    if (good) ZERO_CHECK(catch_up(std::span(batch).subspan(1,good),rows+c_.hidden));
  }
  return out;
}
}
