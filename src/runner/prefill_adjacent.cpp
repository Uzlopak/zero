// A full dense prefix can share expert weights without doubling the causal graph's tiles.
#include "runner/prefill.hpp"
#include "runner/hc_prefill.hpp"
#include "layers/dense.hpp"

namespace zero {
std::vector<AdjacentRange> adjacent_ranges(const Qwen4Config& c,bool streamed) {
  using enum AdjacentScope;
  const size_t m=adjacent_chunk,h=m*c.hidden,wide=h*c.hc_count;
  const size_t channels=m*(2*c.key_heads*c.state_size+c.inner);
  const size_t entries=adjacent_width*c.experts_used+8*c.experts;
  const size_t low=m*(c.hc_rank+16),norms=m*c.hc_count,gates=m*16;
  const size_t tail=wide+h;
  std::vector<AdjacentRange> views{
    // PLE, GDN and attention run separately. Their inputs and outputs fit in
    // disjoint sections of the partials allocation during each respective stage.
    {common,"ple_gated","partials",wide,wide},
    {common,"key","partials",2*wide,wide},
    {common,"ple_normed","partials",2*wide,wide},
    {common,"conv","partials",channels,channels},
    {common,"z","partials",2*channels,m*c.inner},
    {right,"residual","key",0,wide},
    // The left HC down consumes normalized rows before attention writes QG.
    // Layer zero finishes the left half early, so its right half must be recurrent.
    {left,"key_normed","qg",0,wide},
    // Both halves must survive the expert sum. The second half's ordinary
    // view overlaps the combined outputs and cannot outlive left attention.
    {right,"key_normed",nullptr,0,wide},
    {common,"embedding","mixed",0,h},
    {right,"shared","mixed",0,h},
    // The ordinary INT16 tile allocation behind QG is larger than QG. Its
    // tail preserves the first shared output and both halves' routing data.
    {left,"shared","qg",wide,h},
    {right,"low","qg",tail,low},
    {right,"norms","qg",tail+low,norms},
    {right,"gate_sum","qg",tail+low+norms,gates},
    // The joint projection finishes reading packed inputs before down
    // scatters into the same allocation. Layer zero keeps its own slot tiles.
    {common,"x16_tiles","partials",0,entries*(c.hidden/32)*17},
    {combined,"slot_tiles","qg",0,entries*c.expert_width/2},
    {common,"order","x16",0,adjacent_width*c.experts*(streamed?2:1)},
  };
  const auto pair=[&](const char* name,const char* owner,size_t offset,size_t words) {
    views.push_back({left,name,owner,offset,words});
    views.push_back({right,name,owner,offset+words,words});
    views.push_back({combined,name,owner,offset,2*words});
  };
  const size_t routes=tail+low+norms+gates;
  pair("routes","qg",routes,2*m*c.experts_used);
  if (!streamed) pair("counts","qg",routes+4*m*c.experts_used,c.experts);
  pair("mixed","z",0,h);
  pair("outputs","partials",0,h*c.experts_used);
  return views;
}

Status AdjacentPrefill::bind(ZeContext& context,const Qwen4Config& c,std::map<std::string,const ZeBuffer*>& all,
                            const ZeBuffer& step,const ZeBuffer& rows,bool streamed) {
  const auto original=all;
  for (size_t i=0;i<halves.size();++i) {
    auto& half=halves[i];
    half.buffers=original;
    ZERO_ASSIGN(header,ZeBuffer::view(step,i*step.size()/2,step.size()/2));
    ZERO_ASSIGN(engram,ZeBuffer::view(rows,i*rows.size()/2,rows.size()/2));
    half.step=std::move(header);
    half.rows=std::move(engram);
    ZERO_ASSIGN(dense,ZeGate::create(context));
    half.dense.emplace(std::move(dense));
    ZERO_ASSIGN(sparse,ZeGate::create(context,false,qwen4_qsa_gate_slots));
    half.sparse.emplace(std::move(sparse));
    ZERO_ASSIGN(full,ZeGate::create(context));
    half.full.emplace(std::move(full));
    ZERO_ASSIGN(merge,ZeGate::create(context));
    half.merge.emplace(std::move(merge));
    ZERO_ASSIGN(list,ZeGate::create(context,false,qwen4_qsa_gate_slots));
    half.list.emplace(std::move(list));
  }
  using enum AdjacentScope;
  for (const auto& range:adjacent_ranges(c,streamed)) {
    ZERO_ASSIGN(view,range.owner?ZeBuffer::view(*original.at(range.owner),range.offset*4,range.words*4)
                                :ZeBuffer::create(context,range.words*4,ZeMemory::device));
    storage.push_back(std::move(view));
    if (range.scope==common || range.scope==left) halves[0].buffers.at(range.name)=&storage.back();
    if (range.scope==common || range.scope==right) halves[1].buffers.at(range.name)=&storage.back();
    if (range.scope==common || range.scope==combined) all.at(range.name)=&storage.back();
  }
  return {};
}

Status Qwen4ZePrefill::record_adjacent(ZeBatch& batch,uint32_t layer,uint32_t layers) {
  for (auto& half:adjacent_->halves) ZERO_CHECK(record_layer(batch,layer,layers,nullptr,&half));
  // Layer zero uses the shared expert's INT16 input and finishes in each half.
  if (!layer) return {};

  const auto u=ZeArg::u32;
  const auto b=[&](const char* key)->const ZeBuffer& { return *buffers_.at(key); };
  auto* cache=w_.experts();
  // With a cache every layer keeps its own counts, cached and overflow lists, for the activity readback.
  const auto& counts=layer_counts_.empty()?w_.expert_buffer(layer,b("counts")):layer_counts_[layer];
  ZERO_ASSIGN(ex,w_.expert_planes(c_,layer,false));
  const uint32_t m=adjacent_width,n=c_.experts,used=c_.experts_used,k=c_.hidden,w=c_.expert_width;
  // Group by expert in token order. Down scatters to the original token and
  // route slot, so each half still sums exactly its own eight contributions.
  ZERO_CHECK(batch.add("moe_group",kernels_.at("moe_group").kernel,{1,1,1},{n,1,1},
      {b("routes"),counts,b("order"),b("starts"),ZeArg(step_,size_t(2*adjacent_steps-1)*16+4),u(used),u(m)}));
  // One plan for both chunks, so an expert they share is read once. Every overflow expert fits in the scratch.
  const auto* plan=cache && w_.captures_experts()?&w_.expert_buffer(layer,b("counts")):nullptr;
  if (cache) ZERO_CHECK(cache->record(batch,layer,counts,0,plan));
  ZERO_CHECK(batch.add("moe_tile_f16",kernels_.at("moe_tile_f16").kernel,{n,m/8,1},{64,1,1},
      {b("mixed"),b("mixed"),counts,b("order"),b("starts"),b("x16_tiles"),u(k),u(m),u(used),u(0)}));
  if (cache) ZERO_CHECK(cache->split(batch,counts,b("starts"),b("order"),m,plan));
  // Resident experts are one list by expert. A cache gives two: the overflow, then the cached ones by slot.
  struct Lists { ExpertPlanes weights; uint32_t bound; size_t offset; };
  std::vector<Lists> lists{{ex,n,0}};
  if (cache) lists.push_back({cache->planes(layer,true),cache->list_bound(),n*4});
  // The tiles and the outputs share memory, so every list's gate and up runs before the first down writes.
  for (const auto& list:lists)
    ZERO_CHECK(batch.add("moe_iq4xs_joint",kernels_.at("moe_iq4xs_joint").kernel,{m/64,w/32,list.bound},{32,1,1},
        {b("x16_tiles"),*list.weights.gate,ZeArg(counts,list.offset),*list.weights.up,ZeArg(b("starts"),list.offset),
         b("slot_tiles"),u(k),u(w),u(m)}));
  for (const auto& list:lists)
    ZERO_CHECK(batch.add("moe_q4k_f16",kernels_.at("moe_q4k_f16").kernel,{qwen4_q4k_f16_groups(m),k/256,list.bound},
        {64,1,1},{b("slot_tiles"),*list.weights.down,ZeArg(counts,list.offset),ZeArg(b("order"),list.offset*m),
         ZeArg(b("starts"),list.offset),b("outputs"),u(w),u(k),u(m)}));
  for (const auto& half:adjacent_->halves) {
    const HcPrefill hc{batch,kernels_,half.buffers,adjacent_chunk,c_.epsilon,layers,c_.ple.layer};
    ZERO_CHECK(hc.finish_experts(w_,hc.next_attention(layer),adjacent_chunk,used,true,*half.buffers.at("routes")));
  }
  return {};
}
}
