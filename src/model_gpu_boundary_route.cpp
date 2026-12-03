#include "model_gpu.hpp"
#include "specialization_ids.hpp"
#include "model_ring.hpp"
#include <array>
#include <bit>
#include <cmath>

namespace zero {
Result<std::array<const Buffer*,2>> ModelGpu::boundary_route(std::span<const Buffer* const> earlier,
    const Buffer& input,const Buffer& projected,ModelMatrix taps,Buffer& state,
    ModelMatrix queries,const ModelMatrix* norm,bool add,const ModelMoeRouting& r) {
  const uint32_t h=c_.hidden, e=r.spec.experts;
  const auto& limits=ctx_.properties().limits;
  const auto valid=[&](const Buffer* b,uint64_t bytes,bool mapped=false) {
    return b && b->handle() && b->size()>=bytes && b->size()<=limits.maxStorageBufferRange &&
        (!mapped || b->mapped());
  };
  if (m_!=1 || !norm || h%4 || r.spec.hidden!=h || !e || e>512 ||
      !r.spec.top || r.spec.top>e || !valid(r.router,uint64_t(e)*h*(r.router_bf16?2:4),r.router_bf16) ||
      !valid(r.bias,uint64_t(e)*4,true) || !valid(r.params,12,true) ||
      !valid(r.logits,uint64_t(e)*4) || !valid(r.routes,uint64_t(r.spec.top)*sizeof(ModelMoeRoute)) ||
      r.logits->size()!=uint64_t(e)*4 || r.routes->size()!=uint64_t(r.spec.top)*sizeof(ModelMoeRoute) ||
      !valid(norm->payload,uint64_t(h)*4,true) || !valid(taps.payload,uint64_t(h)*c_.taps*4,true) ||
      !valid(&step_,16) || (r.error && !valid(r.error,4)))
    return failure("invalid boundary routing tensor contract");
  for (const auto* bank:earlier)
    if (!bank || !bank->handle() || bank->size()<uint64_t(h)*4)
      return failure("boundary routing source is missing or too small");
  const uint64_t shared=uint64_t(2)*h*4+uint64_t(e)*12+uint64_t(earlier.size()+1)*44+32;
  if (limits.maxComputeWorkGroupInvocations<1024 || limits.maxComputeWorkGroupSize[0]<1024 ||
      shared>std::min<uint64_t>(32768,limits.maxComputeSharedMemorySize))
    return failure("boundary routing exceeds workgroup limits");
  ZERO_ASSIGN(frames,model_ring_frames(state,h,c_.taps,m_));
  const Buffer* router=r.router;
  if (r.router_bf16) {
    // This optional fused boundary consumes F32 rows. Expand its immutable
    // router once during graph construction when the model shares BF16 weights.
    ZERO_ASSIGN(expanded,allocate(size_t(e)*h,true));
    const auto* halves=router->data<uint16_t>();
    for (size_t i=0;i<size_t(e)*h;++i) expanded->data<float>()[i]=std::bit_cast<float>(uint32_t(halves[i])<<16);
    router=expanded;
  }
  std::vector<float> packed{1e-6f,c_.epsilon,float(c_.taps),float(frames),
                           r.params->data<float>()[0],r.params->data<float>()[1],r.params->data<float>()[2],0};
  packed.insert(packed.end(),norm->payload->data<float>(),norm->payload->data<float>()+h);
  packed.insert(packed.end(),taps.payload->data<float>(),taps.payload->data<float>()+size_t(h)*c_.taps);
  packed.insert(packed.end(),r.bias->data<float>(),r.bias->data<float>()+e);
  ZERO_ASSIGN(uploaded_buffer_1, kernel_upload<float>(ctx_,packed));
  storage_.push_back(std::move(uploaded_buffer_1));
  const auto& immutable=storage_.back();
  ZERO_ASSIGN(residual_buffer, allocate(h));
  const auto& residual = *residual_buffer;
  ZERO_ASSIGN(mixed_buffer, allocate(h));
  const auto& mixed = *mixed_buffer;
  std::array<const Buffer*,4> bank; bank.fill(&input);
  std::ranges::copy(earlier,bank.begin());
  // Preserve the old producer/routing FP32 boundaries. Immutable auxiliary
  // values are packed only during graph construction, never during replay.
  ZERO_CHECK(batch_.add("attention_boundary_route","fused_boundary_route",
      {1,h,c_.taps,uint32_t(earlier.size()+1),(e<<8u)|(add?2u:0u)|(r.error?4u:0u)},{1,1,1},
      {{0,*bank[0]},{1,*bank[1]},{2,*bank[2]},{3,*bank[3]},{4,*router},{5,*queries.payload},
       {6,immutable},{7,mixed,true},{8,*r.logits,true},{9,*r.routes,true},{10,step_},
       {11,projected},{12,r.error?*r.error:*r.bias,r.error!=nullptr},{13,state,true},
       {14,residual,true},{15,input}},router->size()+h*4ull+r.bias->size()));
  if (batch_.measurements().back().diagnostics.registers>56)
    return failure("boundary routing exceeds56 live registers");
  return std::array{&residual,&mixed};
}
}
