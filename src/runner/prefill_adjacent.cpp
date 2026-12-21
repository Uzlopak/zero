// A full dense prefix can share expert weights without doubling the causal graph's tiles.
#include "runner/prefill.hpp"
#include "runner/hc_prefill.hpp"
#include "layers/dense.hpp"

namespace zero {
Status AdjacentPrefill::bind(ZeContext& context,const Qwen4Config& c,
    std::map<std::string,const ZeBuffer*>& all,const ZeBuffer& step,const ZeBuffer& rows) {
  const auto plan=adjacent_scratch(c);
  const auto grow=[&](const char* name,size_t bytes)->Status {
    if (!bytes) return {};
    ZERO_ASSIGN(buffer,ZeBuffer::create(context,bytes,ZeMemory::device));
    storage.push_back(std::move(buffer));
    all.at(name)=&storage.back();
    return {};
  };
  ZERO_CHECK(grow("residual",plan.residual));
  ZERO_CHECK(grow("mixed",plan.mixed));
  ZERO_CHECK(grow("routes",plan.routes));
  ZERO_CHECK(grow("outputs",plan.outputs));
  ZERO_CHECK(grow("x16_tiles",plan.tiles));
  ZERO_CHECK(grow("order",plan.order));
  // Layer zero records two separate lists. Keep both counts for the profiler.
  ZERO_CHECK(grow("counts",plan.counts));
  if (plan.slots) ZERO_CHECK(grow("slot_tiles",plan.slots));
  else all.at("slot_tiles")=all.at("key");

  for (size_t i=0;i<halves.size();++i) {
    auto& half=halves[i];
    half.buffers=all;
    ZERO_ASSIGN(header,ZeBuffer::view(step,i*step.size()/2,step.size()/2));
    ZERO_ASSIGN(engram,ZeBuffer::view(rows,i*rows.size()/2,rows.size()/2));
    half.step=std::move(header);
    half.rows=std::move(engram);
  }
  const auto second=[&](const char* name,size_t bytes)->Status {
    ZERO_ASSIGN(view,ZeBuffer::view(*all.at(name),bytes/2,bytes/2));
    storage.push_back(std::move(view));
    halves[1].buffers.at(name)=&storage.back();
    return {};
  };
  ZERO_CHECK(second("residual",plan.residual));
  ZERO_CHECK(second("mixed",plan.mixed));
  ZERO_CHECK(second("routes",plan.routes));
  ZERO_CHECK(second("counts",plan.counts));
  ZERO_CHECK(second("outputs",size_t(adjacent_width)*c.hidden*c.experts_used*4));

  // The second chunk's recurrent Z can overwrite the original shared-expert
  // allocation. Keep the first shared result elsewhere until both down passes finish.
  const auto retain=[&](size_t i,const char* name,size_t bytes)->Status {
    ZERO_ASSIGN(buffer,ZeBuffer::create(context,bytes,ZeMemory::device));
    storage.push_back(std::move(buffer));
    halves[i].buffers.at(name)=&storage.back();
    return {};
  };
  ZERO_CHECK(retain(0,"shared",plan.shared));
  ZERO_CHECK(retain(1,"key_normed",plan.normalized));
  ZERO_CHECK(retain(1,"low",plan.low));
  ZERO_CHECK(retain(1,"norms",plan.norms));
  return retain(1,"gate_sum",plan.gates);
}

Status Qwen4ZePrefill::record_adjacent(ZeBatch& batch,uint32_t layer,uint32_t layers) {
  for (const auto& half:adjacent_->halves) ZERO_CHECK(record_layer(batch,layer,layers,nullptr,&half));
  // Layer zero uses the shared expert's INT16 input and finishes in each half.
  if (!layer) return {};

  const auto u=ZeArg::u32;
  const auto b=[&](const char* key)->const ZeBuffer& { return *buffers_.at(key); };
  ZERO_ASSIGN(ex,w_.expert_planes(c_,layer,false));
  const uint32_t m=adjacent_width,n=c_.experts,used=c_.experts_used,k=c_.hidden,w=c_.expert_width;
  // Group by expert in token order. Down scatters to the original token and
  // route slot, so each half still sums exactly its own eight contributions.
  ZERO_CHECK(batch.add("moe_group",kernels_.at("moe_group").kernel,{1,1,1},{n,1,1},
      {b("routes"),b("counts"),b("order"),b("starts"),u(m),u(used),u(m)}));
  ZERO_CHECK(batch.add("moe_tile_f16",kernels_.at("moe_tile_f16").kernel,{n,m/8,1},{64,1,1},
      {b("mixed"),b("mixed"),b("counts"),b("order"),b("starts"),b("x16_tiles"),u(k),u(m),u(used),u(0)}));
  ZERO_CHECK(batch.add("moe_iq4xs_joint",kernels_.at("moe_iq4xs_joint").kernel,{m/64,w/32,n},{32,1,1},
      {b("x16_tiles"),*ex.gate,b("counts"),*ex.up,b("starts"),b("slot_tiles"),u(k),u(w),u(m)}));
  ZERO_CHECK(batch.add("moe_q4k_f16",kernels_.at("moe_q4k_f16").kernel,{qwen4_q4k_f16_groups(m),k/256,n},{64,1,1},
      {b("slot_tiles"),*ex.down,b("counts"),b("order"),b("starts"),b("outputs"),u(w),u(k),u(m)}));
  for (const auto& half:adjacent_->halves) {
    const HcPrefill hc{batch,kernels_,half.buffers,adjacent_chunk,c_.epsilon,layers,c_.ple.layer};
    ZERO_CHECK(hc.finish_experts(w_,hc.next_attention(layer),adjacent_chunk,used,true));
  }
  return {};
}
}
