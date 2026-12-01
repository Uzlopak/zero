#include "model_gpu.hpp"
#include <algorithm>
#include <array>

namespace zero {
Result<std::array<const Buffer*,3>> ModelGpu::control_qkv_mix_norm(std::span<const Buffer* const> earlier,
    const Buffer& current, ModelMatrix queries, const Buffer& messages,
    std::array<ModelMatrix,3> down, std::array<ModelMatrix,3> gain,
    std::array<ModelMatrix,3> forget, std::array<ModelMatrix,3> norm) {
  const auto& limits=ctx_.properties().limits;
  const uint64_t h=c_.hidden,r=c_.rank,range=limits.maxStorageBufferRange;
  if (m_!=1 || !h || h%4 || !r || earlier.size()>4 || (queries.n!=1 && queries.n!=3) ||
      3*r>limits.maxComputeWorkGroupCount[0] || (h+8)*4>limits.maxComputeSharedMemorySize ||
      h>range/16 || range<16 || h>(range-16)/(4*(uint64_t(queries.n)+6*r)))
    return failure("invalid depth/QKV-loop dimensions or device limits");
  const auto valid=[&](const Buffer* buffer,uint64_t bytes,bool mapped=false) {
    return buffer && buffer->handle() && buffer->size()>=bytes && buffer->size()<=range &&
        (!mapped || buffer->mapped());
  };
  const auto matrix=[&](ModelMatrix w,uint64_t k,uint64_t n) -> Status {
    if (w.type!=GgufType::F32 || w.k!=k || w.n!=n || !valid(w.payload,k*n*4,true))
      return failure("depth/QKV-loop requires complete mapped F32 matrices");
    return {};
  };
  if (!valid(&current,h*4) || !valid(&messages,h*16) || !valid(&step_,16))
    return failure("invalid depth/QKV-loop input, message or step buffer");
  for (const auto* source:earlier)
    if (!valid(source,h*4)) return failure("invalid depth source buffer");
  ZERO_CHECK(matrix(queries,h,queries.n));
  // Validate every consumer matrix before recording the producer: the parent's
  // supplied-rank path packs gate/norm weights without recording another down.
  for (uint32_t role=0;role<3;++role) {
    ZERO_CHECK(matrix(down[role],2*h,r)); ZERO_CHECK(matrix(gain[role],r,h));
    ZERO_CHECK(matrix(forget[role],r,h)); ZERO_CHECK(matrix(norm[role],h,1));
  }
  const size_t query_values=size_t(queries.n)*h,down_values=size_t(2)*h*r;
  ZERO_ASSIGN(packed_buffer, allocate(query_values+3*down_values+4,true));
  const auto& packed = *packed_buffer;
  // Immutable F32 storage is packed once while recording the graph. Element
  // offsets are query_count*H, then 3 down matrices of RANK rows [current H,
  // message H], then one runtime-epsilon quad. Binding5 uses vec4 units.
  std::copy_n(queries.payload->data<float>(),query_values,packed.data<float>());
  for (uint32_t role=0;role<3;++role)
    std::copy_n(down[role].payload->data<float>(),down_values,
                packed.data<float>()+query_values+role*down_values);
  // Load mix epsilon at runtime like block_ops' parameter SSBO; a literal can
  // change divide/add contraction at non-power-of-two WIDTH on this compiler.
  std::copy_n(std::array{1e-6f,0.f,0.f,0.f}.data(),4,
              packed.data<float>()+query_values+3*down_values);
  std::array<const Buffer*,3> mixed,rank;
  for (uint32_t role=0;role<3;++role) {
    ZERO_ASSIGN(mixed_buffer, allocate(h)); mixed[role] = mixed_buffer;
    ZERO_ASSIGN(rank_buffer, allocate(r)); rank[role] = rank_buffer;
  }
  std::array<const Buffer*,4> sources;
  sources.fill(&current);
  std::ranges::copy(earlier,sources.begin());
  // Five shared IDs: {M=1,H,RANK,SOURCES,QUERY_COUNT}; each SIMD16 WG owns
  // one rank row. Retained mix is read only for an inactive producer header.
  ZERO_CHECK(batch_.add("mix_loop_down_qkv","depth_loop_down",{1,uint32_t(h),uint32_t(r),uint32_t(earlier.size()+1),queries.n},
      {uint32_t(3*r),1,1},{{0,*sources[0]},{1,*sources[1]},{2,*sources[2]},{3,*sources[3]},
       {4,current},{5,packed},{6,messages},{7,*mixed[0],true},{8,*mixed[1],true},{9,*mixed[2],true},
       {10,step_},{11,*rank[0],true},{12,*rank[1],true},{13,*rank[2],true}}));
  // The standard KernelBatch hazard barrier publishes both rank and raw mix
  // SSBOs before the parent's single horizontal gate/weighted-RMS dispatch.
  return control_qkv_norm(mixed,messages,down,gain,forget,norm,rank);
}
}
