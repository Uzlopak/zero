#include "model_gpu.hpp"
#include "specialization_ids.hpp"
#include "startup_trace.hpp"
#include "model_prefill.hpp"
#include <array>
#include <cstring>
#include <limits>

namespace zero {
namespace {
uint32_t groups(uint32_t n, uint32_t tile) { return (n+tile-1)/tile; }
Result<size_t> payload_bytes(ModelMatrix w) {
  const size_t values = size_t(w.k)*w.n;
  switch (w.type) {
    case GgufType::Q8_0: return values;
    case GgufType::F32: return values*4;
    case GgufType::F16: case GgufType::BF16: return values*2;
    default: return failure("unsupported attention projection weight type");
  }
}
}

Status ModelGpu::validate_attention_matrix(ModelMatrix w, uint32_t width) {
  ZERO_ASSIGN(bytes, payload_bytes(w));
  if (!w.payload || !w.k || !w.n || w.k != width || w.payload->size() < bytes ||
      (w.type == GgufType::Q8_0 && (width%32 || !w.scales ||
          w.scales->size() < ((size_t(w.k)*w.n/32+1)/2)*4)))
    return failure("invalid attention projection matrix");
  return {};
}

Result<ModelAttentionWeightCache::Pack> ModelGpu::attention_auxiliary_pack(
    const std::array<ModelMatrix,3>& auxiliary, bool reuse, ModelAttentionWeightCache* cache) {
  std::unique_lock<std::mutex> lock;
  if (reuse) {
    if (!cache) {
      if (!local_attention_weights_) local_attention_weights_=std::make_unique<ModelAttentionWeightCache>(ctx_);
      cache=local_attention_weights_.get();
    }
    if (cache->device_!=ctx_.device()) return failure("attention weight cache belongs to another device");
    lock=std::unique_lock(cache->mutex_);
    for (const auto& [source,pack] : cache->entries_)
      if (source==auxiliary) return pack;
  }
  StartupScope startup("Build attention auxiliary pack");
  // Static graph construction only: auxiliary payload bases are padded to
  // 16 bytes; scales start on a uint32 word, preserving each tensor's original
  // low/high FP16 block parity. Inference performs no copy or mapped readback.
  ModelAttentionWeightCache::Pack pack;
  size_t payload_size = 0, scale_size = 0;
  for (uint32_t i = 0; i < 3; ++i) {
    payload_size = (payload_size+15)&~size_t(15);
    pack.payload_offset[i] = uint32_t(payload_size/4);
    ZERO_ASSIGN(bytes, payload_bytes(auxiliary[i]));
    payload_size += bytes;
    pack.scale_offset[i] = uint32_t(scale_size/4);
    if (auxiliary[i].type == GgufType::Q8_0)
      scale_size += ((size_t(c_.hidden)*auxiliary[i].n/32+1)/2)*4;
  }
  payload_size = (payload_size+15)&~size_t(15);
  if (payload_size > ctx_.properties().limits.maxStorageBufferRange ||
      scale_size > ctx_.properties().limits.maxStorageBufferRange)
    return failure("attention auxiliary pack exceeds storage range");
  ZERO_ASSIGN(payload, kernel_buffer(ctx_,payload_size));
  ZERO_ASSIGN(scale_buffer, kernel_buffer(ctx_,std::max(size_t(4),scale_size)));
  const auto& packed=payload;
  const auto& scales=scale_buffer;
  std::memset(packed.mapped(),0,packed.size());
  std::memset(scales.mapped(),0,scales.size());
  for (uint32_t i = 0; i < 3; ++i) {
    ZERO_ASSIGN(bytes, payload_bytes(auxiliary[i]));
    if (!auxiliary[i].payload->mapped() || (auxiliary[i].type==GgufType::Q8_0 && !auxiliary[i].scales->mapped()))
      return failure("attention auxiliary weights must be mapped");
    std::memcpy(packed.data<uint8_t>()+4ull*pack.payload_offset[i],auxiliary[i].payload->mapped(),bytes);
    if (auxiliary[i].type == GgufType::Q8_0)
      std::memcpy(scales.data<uint32_t>()+pack.scale_offset[i],auxiliary[i].scales->mapped(),
          ((size_t(c_.hidden)*auxiliary[i].n/32+1)/2)*4);
  }
  // Cached buffers may outlive the graph which first recorded them. Snapshots
  // stay local and can represent source data changed between recordings.
  auto& storage=reuse?cache->storage_:storage_;
  pack.payload=&storage.emplace_back(std::move(payload));
  pack.scales=&storage.emplace_back(std::move(scale_buffer));
  if (reuse) cache->entries_.emplace_back(auxiliary,pack);
  return pack;
}

Result<std::array<const Buffer*,6>> ModelGpu::attention_projections(std::array<const Buffer*,3> input,
    ModelMatrix qkv, ModelMatrix gate, ModelMatrix sink, ModelMatrix relative,
    uint32_t q_rows, uint32_t kv_rows, DecodeProjectionWeights policy, ModelAttentionWeightCache* cache) {
  StartupScope startup("Pack attention auxiliary weights and projection metadata");
  if (!q_rows || !kv_rows || qkv.n != uint64_t(q_rows)+2ull*kv_rows ||
      !c_.hidden || !model_batch_width(m_))
    return failure("invalid attention projection dimensions");
  const std::array auxiliary{gate,sink,relative};
  const bool xmx=m_>=8 && !staged_projections_ && c_.hidden%32==0 &&
      ctx_.xmx_moe_supported() && ctx_.xmx_anv_accumulator_layout();
  ZERO_CHECK(validate_attention_matrix(qkv,c_.hidden));
  for (const auto& w : auxiliary) ZERO_CHECK(validate_attention_matrix(w,c_.hidden));
  for (const auto* x : input)
    if (!x || x->size() < size_t(m_)*c_.hidden*4)
      return failure("invalid attention projection input");

  if (policy==DecodeProjectionWeights::compact && m_==1 && !staged_projections_ && c_.hidden==2304 && q_rows==3072 && kv_rows==1024 &&
      gate.n==q_rows && sink.n==24 && relative.n==384 && qkv.type==GgufType::Q8_0 &&
      gate.type==GgufType::Q8_0 && relative.type==GgufType::Q8_0 && sink.type==GgufType::BF16 &&
      ctx_.xmx_anv_accumulator_layout() && require_kernel_subgroup(ctx_.subgroup_support(),8,true))
    return sliding_decode_projections(input,qkv,gate,sink,relative,q_rows,kv_rows);

  ZERO_ASSIGN(aux_pack,attention_auxiliary_pack(auxiliary,policy==DecodeProjectionWeights::reuse_immutable,cache));
  const std::array rows{q_rows,kv_rows,kv_rows,gate.n,sink.n,relative.n};
  std::array<const Buffer*,6> output;
  for (uint32_t role = 0; role < 6; ++role) {
    ZERO_ASSIGN(buffer, allocate(size_t(m_)*rows[role])); output[role] = buffer;
  }
  // b14 contains six eight-word records. All offsets are uint32 word units:
  // {output rows, first weight row, payload offset, scale offset, row groups,
  // cumulative flattened grid end, mode, reserved}. Modes: dense=0,
  // M1 QKV activation SLM=1, Q8 prefill=2, four-row weight SLM=3.
  std::array<uint32_t,48> metadata{};
  uint64_t grid = 0;
  uint32_t format = uint32_t(qkv.type) | (uint32_t(gate.type)<<5) |
      (uint32_t(sink.type)<<10) | (uint32_t(relative.type)<<15);
  if (m_ >= 8) format |= INKLING_ATTENTION_SIMD8;
  for (uint32_t role = 0; role < 6; ++role) {
    const auto w = role < 3 ? qkv : auxiliary[role-3];
    const bool stage = w.type == GgufType::Q8_0 && staged_projections_ &&
        (role < 3 ? ((q_rows|kv_rows)&1u) == 0 && can_stage_q8(w.k,std::max(q_rows,kv_rows))
                  : can_stage_q8(w.k,w.n));
    const uint32_t mode = w.type != GgufType::Q8_0 ? 0u : xmx ? 4u : stage ? 3u :
        m_ > 1 ? 2u : role < 3 ? 1u : 0u;
    if (stage) format |= 1u<<(20u+(role < 3 ? 0u : role-2));
    const uint32_t token_tile = mode == 4 ? (m_==8?8u:INKLING_ATTENTION_XMX_TOKENS) : mode == 3 ? m_ : mode == 2 ?
        (m_ >= 64 ? INKLING_ATTENTION_PREFILL_TILE : m_ == 8 ?
            INKLING_ATTENTION_SMALL_PREFILL_TILE : INKLING_DENSE_PREFILL_TILE) : 1u;
    const auto row_groups = groups(rows[role],mode==4?INKLING_ATTENTION_XMX_ROWS:stage ? INKLING_Q8_STAGED_ROWS : 8u);
    grid += uint64_t(row_groups)*groups(m_,token_tile);
    if (grid > ctx_.properties().limits.maxComputeWorkGroupCount[0])
      return failure("attention projection flattened grid exceeds device limit");
    const uint32_t first = role == 1 ? q_rows : role == 2 ? q_rows+kv_rows : 0u;
    const auto record = std::array{rows[role],first,role < 3 ? 0u : aux_pack.payload_offset[role-3],
        role < 3 ? 0u : aux_pack.scale_offset[role-3],row_groups,uint32_t(grid),mode,0u};
    std::ranges::copy(record,metadata.begin()+role*8);
  }
  ZERO_ASSIGN(uploaded_buffer_3, kernel_upload<uint32_t>(ctx_,metadata));
  storage_.push_back(std::move(uploaded_buffer_3));
  const auto* meta=&storage_.back();
  if (xmx) {
    const size_t words=3ull*m_+9ull*m_*c_.hidden/2;
    ZERO_ASSIGN(parts,allocate(words));
    ZERO_CHECK(batch_.add("pack attention input","attention_input_pack",{m_,c_.hidden,1,1,0},{m_,3,1},
        {{0,*input[0]},{1,*input[1]},{2,*input[2]},{10,step_},{15,*parts,true}}));
    ZERO_CHECK(batch_.add("attention_projections","fused_attention_proj_xmx",{m_,c_.hidden,q_rows,kv_rows,format},
        {uint32_t(grid),1,1},{{0,*input[0]},{1,*input[1]},{2,*input[2]},
          {3,*qkv.payload},{4,qkv.scales?*qkv.scales:*qkv.payload},{5,*aux_pack.payload},{6,*aux_pack.scales},
          {7,*output[0],true},{8,*output[1],true},{9,*output[2],true},{10,step_},
          {11,*output[3],true},{12,*output[4],true},{13,*output[5],true},{14,*meta},{15,*parts}},
          0,nullptr,0,{.auxiliary_rows={gate.n,sink.n,relative.n}}));
    const auto& d=batch_.measurements().back().diagnostics;
    if (!d.register_spill_stats || d.subgroup_size!=8 || !d.registers || d.registers>64 || d.spills || d.fills)
      return failure("attention XMX exceeds SIMD8/register/spill limits",ErrorCode::unsupported);
    return output;
  }
  // The five specialization fields use src/specialization_ids.hpp. FORMAT's
  // four five-bit type fields are followed by four staged-range enable bits.
  ZERO_CHECK(batch_.add("attention_projections","fused_attention_proj",{m_,c_.hidden,q_rows,kv_rows,format},
      {uint32_t(grid),1,1},{{0,*input[0]},{1,*input[1]},{2,*input[2]},
       {3,*qkv.payload},{4,qkv.scales ? *qkv.scales : *qkv.payload},{5,*aux_pack.payload},{6,*aux_pack.scales},
       {7,*output[0],true},{8,*output[1],true},{9,*output[2],true},{10,step_},
       {11,*output[3],true},{12,*output[4],true},{13,*output[5],true},{14,storage_.back()}},
      0,nullptr,0,{.auxiliary_rows={gate.n,sink.n,relative.n}}));
  return output;
}
}
