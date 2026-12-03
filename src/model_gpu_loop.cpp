#include "model_gpu.hpp"
#include "specialization_ids.hpp"
#include "model_prefill.hpp"
#include <algorithm>

namespace zero {
namespace {
bool valid_down(ModelMatrix w, uint64_t hidden, uint64_t rank, VkDeviceSize max_range) {
  const size_t bytes=w.type==GgufType::BF16?sizeof(uint16_t):sizeof(float);
  return (w.type==GgufType::F32 || w.type==GgufType::BF16) && hidden && hidden%4==0 && rank &&
      w.k==2*hidden && w.n==rank && w.payload && w.payload->handle() &&
      uint64_t(w.k)*w.n<=w.payload->size()/bytes && w.payload->size()<=max_range;
}
bool tiled_rank_projection(uint32_t batch, uint32_t rank) {
  return batch==INKLING_DEFAULT_PREFILL_BATCH && rank%INKLING_LOOP_PREFILL_RANKS==0;
}

}

Status ModelGpu::record_loop_down(const Buffer& input, const Buffer& messages, uint32_t branch,
                                  ModelMatrix down, const Buffer& rank, bool group_f32) {
  if (branch>=4 || !valid_down(down,c_.hidden,c_.rank,ctx_.properties().limits.maxStorageBufferRange))
    return failure("invalid loop down matrix or message slot");
  const bool packed=down.type==GgufType::BF16;
  const bool grouped=group_f32 && !packed && m_==1 && c_.rank==64;
  const bool tiled=packed && tiled_rank_projection(m_,c_.rank);
  const uint32_t rows=tiled?INKLING_LOOP_PREFILL_RANKS:grouped?INKLING_LOOP_DECODE_ROWS:1;
  const uint32_t tokens=tiled?INKLING_LOOP_PREFILL_TOKEN_TILE:1;
  const char* shader=tiled?"loop_down_bf16_prefill":packed?"loop_down_bf16":grouped?"loop_down_grouped":"loop_down";
  return batch_.add("loop_down",shader,{m_,c_.hidden,c_.rank,branch+1,uint32_t(packed)},
      {c_.rank/rows,m_/tokens,1},{{0,input},{1,messages},{2,*down.payload},{3,rank,true}});
}

Result<const Buffer*> ModelGpu::control_norm(const Buffer& input, const Buffer& messages, uint32_t branch,
                                    ModelMatrix down, ModelMatrix gain, ModelMatrix forget,
                                    ModelMatrix norm, const Buffer* supplied_rank) {
  if (supplied_rank && (!supplied_rank->handle() || supplied_rank->size()<size_t(m_)*c_.rank*4))
    return failure("supplied loop rank is too small");
  const Buffer* rank_buffer = supplied_rank;
  if (!rank_buffer) {
    ZERO_ASSIGN(buffer, allocate(size_t(m_)*c_.rank)); rank_buffer = buffer;
  }
  const auto& rank = *rank_buffer;
  if (!supplied_rank) ZERO_CHECK(record_loop_down(input,messages,branch,down,rank,true));
  ZERO_ASSIGN(y_buffer, allocate(size_t(m_) * c_.hidden));
  const auto& y = *y_buffer;
  ZERO_ASSIGN(compact,record_compact_gate(std::array{LoopGateBranch{&rank,&input,&y,gain,forget,norm}},messages,branch));
  if (compact) return &y;
  // KernelBatch orders the rank SSBO producer before the fused gate/RMS consumer.
  ZERO_CHECK(batch_.add("loop_gate_norm", "fused_loop_norm", {m_,c_.hidden,c_.rank,branch+1,0}, {m_,1,1},
             {{0,rank},{1,*gain.payload},{2,*forget.payload},{3,input},{4,messages},
              {5,y,true},{6,*norm.payload},{7,*norm_parameters_}}));
  return &y;
}

Result<std::array<const Buffer*,3>> ModelGpu::control_qkv_norm(std::array<const Buffer*,3> input,
    const Buffer& messages, std::array<ModelMatrix,3> down, std::array<ModelMatrix,3> gain,
    std::array<ModelMatrix,3> forget, std::array<ModelMatrix,3> norm,
    std::array<const Buffer*,3> supplied_rank) {
  const auto& limits = ctx_.properties().limits;
  const uint64_t h = c_.hidden, r = c_.rank, branches = INKLING_LOOP_QKV_BRANCHES;
  if (!h || h%4 || !r ||
      !model_batch_width(m_) ||
      branches*r > limits.maxComputeWorkGroupCount[0] ||
      m_ > limits.maxComputeWorkGroupCount[0] || m_ > limits.maxComputeWorkGroupCount[1] ||
      branches > limits.maxComputeWorkGroupCount[1] ||
      (h+8)*sizeof(float) > limits.maxComputeSharedMemorySize)
    return failure("invalid QKV loop dimensions or device limits");
  const uint64_t range = limits.maxStorageBufferRange;
  // Preflight every branch before packing or recording. Bound packed counts
  // before byte multiplication, covering allocation size and shader uint indices.
  if (h*r > range/(branches*sizeof(float)) || h > range/(branches*sizeof(float)) ||
      uint64_t(m_)*r > range/sizeof(float) || uint64_t(m_)*4*h > range/sizeof(float))
    return failure("QKV loop buffers exceed storage range");
  const auto valid_buffer = [&](const Buffer* b, uint64_t bytes) {
    return b && b->handle() && b->size() >= bytes && b->size() <= range;
  };
  if (!valid_buffer(&messages,uint64_t(m_)*4*h*sizeof(float)))
    return failure("invalid QKV loop messages");
  const bool supplied = supplied_rank[0]!=nullptr;
  for (const auto* rank : supplied_rank)
    if (bool(rank)!=supplied || (supplied && !valid_buffer(rank,uint64_t(m_)*r*4)))
      return failure("supplied QKV rank buffers are incomplete or too small");
  const auto validate = [&](ModelMatrix w, uint64_t k, uint64_t n) -> Status {
    if (w.type != GgufType::F32 || w.k != k || w.n != n ||
        !valid_buffer(w.payload,k*n*sizeof(float)) || !w.payload->mapped())
      return failure("QKV loop requires full F32 matrices with matching shapes");
    return {};
  };
  uint32_t down_formats=0;
  for (size_t b = 0; b < input.size(); ++b) {
    if (!valid_buffer(input[b],uint64_t(m_)*h*sizeof(float)))
      return failure("invalid QKV loop input");
    if (!valid_down(down[b],h,r,range)) return failure("invalid QKV loop down matrix");
    if (down[b].type==GgufType::BF16) down_formats |= 1u<<b;
    ZERO_CHECK(validate(gain[b],r,h));
    ZERO_CHECK(validate(forget[b],r,h));
    ZERO_CHECK(validate(norm[b],h,1));
  }
  std::array<const Buffer*,3> rank, output;
  std::array<LoopGateBranch,3> gates;
  for (uint32_t b = 0; b < INKLING_LOOP_QKV_BRANCHES; ++b) {
    rank[b] = supplied_rank[b];
    if (!supplied) {
      ZERO_ASSIGN(buffer, allocate(size_t(m_)*c_.rank)); rank[b] = buffer;
    }
    ZERO_ASSIGN(buffer, allocate(size_t(m_)*c_.hidden)); output[b] = buffer;
    gates[b]={rank[b],input[b],output[b],gain[b],forget[b],norm[b]};
  }
  // Mixed Q/K/V storage specializes each branch independently in the same dispatch.
  const bool tiled=down_formats && tiled_rank_projection(m_,c_.rank);
  const char* down_shader=tiled?"loop_down_bf16_prefill":down_formats?"loop_down_bf16":"loop_down_qkv";
  if (!supplied) ZERO_CHECK(batch_.add("loop_down_qkv",down_shader,
             {m_,c_.hidden,c_.rank,1,down_formats?(down_formats|INKLING_LOOP_DOWN_QKV):0u},
             {INKLING_LOOP_QKV_BRANCHES*c_.rank/(tiled?INKLING_LOOP_PREFILL_RANKS:1u),
              m_/(tiled?INKLING_LOOP_PREFILL_TOKEN_TILE:1u),1},
             {{0,*input[0]},{1,messages},{2,*down[0].payload},{3,*rank[0],true},
              {4,*input[1]},{5,*input[2]},{6,*down[1].payload},{7,*down[2].payload},
              {8,*rank[1],true},{9,*rank[2],true}}));
  ZERO_ASSIGN(compact,record_compact_gate(gates,messages,0));
  if (compact) return output;
  const auto pack = [&](const std::array<ModelMatrix,3>& matrices, size_t count) -> Result<const Buffer*> {
    ZERO_ASSIGN(packed_buffer, allocate(3 * count,true));
    const auto& packed = *packed_buffer;
    // Static mapped F32 weights are concatenated once during graph recording;
    // no submitted work, GPU readback, or per-inference packing is needed.
    for (size_t b = 0; b < matrices.size(); ++b) {
      const auto& w = matrices[b];
      std::copy_n(w.payload->data<float>(),count,packed.data<float>() + b * count);
    }
    return &packed;
  };
  ZERO_ASSIGN(gains_buffer, pack(gain,size_t(c_.hidden) * c_.rank));
  const auto& gains = *gains_buffer;
  ZERO_ASSIGN(forgets_buffer, pack(forget,size_t(c_.hidden) * c_.rank));
  const auto& forgets = *forgets_buffer;
  ZERO_ASSIGN(norms_buffer, pack(norm,c_.hidden));
  const auto& norms = *norms_buffer;
  // OP1 uses workgroup Y for Q/K/V; KernelBatch acquires all three rank SSBOs.
  ZERO_CHECK(batch_.add("loop_qkv_gate_norm", "fused_loop_norm", {m_,c_.hidden,c_.rank,1,1}, {m_,3,1},
             {{0,*rank[0]},{1,gains},{2,forgets},{3,*input[0]},{4,messages},{5,*output[0],true},
              {6,norms},{7,*norm_parameters_},{8,*rank[1]},{9,*rank[2]},
              {10,*input[1]},{11,*input[2]},{12,*output[1],true},{13,*output[2],true}}));
  return output;
}
}
