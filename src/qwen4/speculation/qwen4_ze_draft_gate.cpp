#include "qwen4/speculation/qwen4_ze_draft_gate.hpp"

#include <algorithm>
#include <cstring>

namespace zero {
Result<Qwen4ZeDraftGate> Qwen4ZeDraftGate::create(ZeContext& context, const std::string& directory, uint32_t rows) {
  if (!rows) return failure("Qwen4 draft gate: no rows");
  ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(context,directory,"mtp_gate"));
  if (kernel.kernel.info().spill_bytes) return failure("Qwen4 draft gate: mtp_gate spills");
  Qwen4ZeDraftGate gate(std::move(kernel));
  gate.rows_=rows;
  // Partials in device memory; the state is host-visible: the host writes the threshold and reads the outcome.
  ZERO_ASSIGN(partials,ZeBuffer::create(context,size_t((rows+1023)/1024)*4,ZeMemory::device));
  ZERO_ASSIGN(state,ZeBuffer::create(context,sizeof(Qwen4DraftGate)));
  ZERO_ASSIGN(spare,ZeGate::create(context,true));
  gate.partials_=std::move(partials);
  gate.state_=std::move(state);
  gate.spare_=std::move(spare);
  std::memset(gate.state_.mapped(),0,sizeof(Qwen4DraftGate));
  std::ranges::copy(qwen4_draft_rates,gate.state().rate);
  return gate;
}

Status Qwen4ZeDraftGate::record(ZeBatch& batch, uint32_t draft, const ZeBuffer& screen,
                                const ZeBuffer& exact, const ZeBuffer& token, const ZeGate* next) const {
  if (draft>=max_drafts) return failure("Qwen4 draft gate: too many drafts");
  const ZeGate& opens=next?*next:spare_;
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  // mtp_gate's modes: 0 sums a tile of 1024 rows, 1 decides.
  const auto add=[&](const char* name, uint32_t groups, uint32_t mode) {
    return batch.add(name,kernel_.kernel,{groups,1,1},{128,1,1},{screen,exact,token,partials_,state_,opens.args,
        opens.grids,u(draft),u(rows_),u(mode)});
  };
  ZERO_CHECK(add("draft probability",(rows_+1023)/1024,0));
  batch.set_gate(nullptr);
  return add("draft decide",1,1);
}
}
