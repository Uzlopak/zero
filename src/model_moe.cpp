#include "model_moe.hpp"
#include "startup_trace.hpp"
#include "model_moe_pack.hpp"
#include "weight_repack.hpp"
#include "non_moe_gpu.hpp"
#include "specialization_ids.hpp"
#include "xmx_decode_record.hpp"
#include <algorithm>
#include <cmath>
#include <cstring>
#include <charconv>
#include <cstdlib>
#include <string_view>

namespace zero {
namespace {
constexpr uint32_t kExpertLimit = 512;  // Eight lanes with a 64-bit selected mask per lane.
constexpr uint32_t kProjectionRows = 8;
static_assert(kProjectionRows == INKLING_MOE_VIRTUAL16_ROWS);
constexpr uint32_t kReduceWidth = 128;
constexpr uint32_t kMaxBatch = INKLING_MAX_PREFILL_BATCH;
constexpr uint32_t kStepWords = INKLING_STEP_WORDS;
constexpr uint32_t kQ8Format = INKLING_MOE_Q8_FORMAT;  // Matches inkling_moe.glsl.
constexpr auto kIndirectUsage = VK_BUFFER_USAGE_STORAGE_BUFFER_BIT | VK_BUFFER_USAGE_INDIRECT_BUFFER_BIT;
static_assert(sizeof(ModelMoeRoute) == 8 && offsetof(ModelMoeRoute, weight) == 4);
static_assert(sizeof(VkDispatchIndirectCommand) == 3 * sizeof(uint32_t));

uint32_t groups(uint32_t count, uint32_t width) {
  return count / width + uint32_t(count % width != 0);
}

[[nodiscard]] Result<bool> full_eight_supported(VkDeviceContext& ctx, ModelMoeSpec s) {
  // ANV's register allocation varies by specialization. Keep the legacy layout
  // for shapes whose gathered projection would exceed the graph's resource gate.
  for (const auto* shader : {"inkling_moe_prefill8_gate", "inkling_moe_prefill8_down",
                            "inkling_moe_prefill4_gate", "inkling_moe_prefill4_down"}) {
    ZERO_ASSIGN(pipeline,ComputePipeline::create(ctx,"build/"+std::string(shader)+".spv",
        (PipelineSpec{8,s.hidden,s.intermediate,s.experts,0,true,16})));
    ZERO_ASSIGN(d,pipeline.diagnostics(false));
    if (!d.available || !d.register_spill_stats || !d.workgroup_memory_stats ||
        d.subgroup_size!=kernel_subgroup_size(shader) || !d.registers || d.registers>64 || d.spills || d.fills || d.slm_bytes)
      return false;
  }
  return true;
}

uint32_t prefill_config(uint32_t rows,uint32_t top,bool token_input) {
  const uint32_t input_layout=token_input ? INKLING_MOE_PREFILL_TOKEN_INPUT : 0u;
  return (rows<<INKLING_MOE_PREFILL_ROWS_SHIFT)|input_layout|top;
}

[[nodiscard]] Result<bool> epilogue_supported(VkDeviceContext& ctx, ModelMoeSpec s,uint32_t rows,
                                               bool token_input) {
  for (const auto* shader : {"inkling_moe_prefill8_gate_pack", "inkling_moe_prefill4_gate_pack",
                            "inkling_moe_prefill2_gate_pack", "inkling_moe_prefill2_down_pack",
                            "inkling_moe_prefill8_down_pack", "inkling_moe_prefill4_down_pack",
                            "inkling_moe_prefill8_gate_q8_pack", "inkling_moe_prefill4_gate_q8_pack",
                            "inkling_moe_prefill2_gate_q8_pack", "inkling_moe_prefill2_down_q8_pack",
                            "inkling_moe_prefill8_down_q8_pack", "inkling_moe_prefill4_down_q8_pack"}) {
    const PipelineSpec spec{8,s.hidden,s.intermediate,s.experts,
        prefill_config(rows,s.top,token_input),true,16};
    ZERO_ASSIGN(pipeline,ComputePipeline::create(ctx,"build/"+std::string(shader)+".spv",spec));
    ZERO_ASSIGN(d,pipeline.diagnostics(false));
    if (!d.available || !d.register_spill_stats || !d.workgroup_memory_stats ||
        d.subgroup_size!=kernel_subgroup_size(shader,spec.weight_format) || !d.registers || d.registers>64 || d.spills || d.fills || d.slm_bytes)
      return false;
  }
  return true;
}

Result<ModelMoeSpec> validate(VkDeviceContext& ctx, ModelMoeSpec s, uint32_t batch = 1) {
  const auto& limits = ctx.properties().limits;
  if (!s.hidden || s.hidden % 64 || !s.intermediate || s.intermediate % 64 ||
      !s.top || s.top > s.experts || s.experts > kExpertLimit || !batch || batch > kMaxBatch ||
      uint64_t(batch)*s.top>UINT16_MAX ||
      !std::isfinite(s.beta) || s.beta <= 0.0f ||
      !std::isfinite(s.linear_beta) || s.linear_beta <= 0.0f ||
      !std::isfinite(s.route_scale))
    return failure("invalid Inkling MoE shape or activation parameters");
  if (groups(s.hidden, kProjectionRows) > limits.maxComputeWorkGroupCount[0] ||
      groups(s.intermediate, kProjectionRows) > limits.maxComputeWorkGroupCount[0] ||
      s.top * batch > limits.maxComputeWorkGroupCount[1] ||
      uint64_t(s.hidden) * s.experts * sizeof(float) > limits.maxStorageBufferRange ||
      uint64_t(std::max(s.hidden, s.intermediate)) * s.top * batch * sizeof(float) > limits.maxStorageBufferRange)
    return failure("Inkling MoE shape exceeds Vulkan storage or dispatch limits");
  return s;
}

void upload_q8_pairs(std::span<const uint8_t> raw, uint8_t* destination) {
  // Place the two binary16 scales in one word, then copy 64 signed bytes.
  // Each K64 pair keeps its original size and all shader loads are aligned.
  for (size_t offset = 0; offset < raw.size(); offset += 68) {
    const auto* src = raw.data() + offset;
    auto* dst = destination + offset;
    std::memcpy(dst, src, 2);
    std::memcpy(dst + 2, src + 34, 2);
    std::memcpy(dst + 4, src + 2, 32);
    std::memcpy(dst + 36, src + 36, 32);
  }
}
}

Result<ModelMoeScratch> ModelMoeScratch::create(VkDeviceContext& ctx, ModelMoeSpec s, uint32_t batch,
                                             const ModelMoeScratch* share_workspace,bool packed_prefill,InputPacking input_packing) {
  ModelMoeScratch scratch;
  ZERO_CHECK(scratch.initialize(ctx,s,batch,share_workspace,packed_prefill,input_packing));
  return scratch;
}

Status ModelMoeScratch::initialize(VkDeviceContext& ctx, ModelMoeSpec s, uint32_t batch,
                                  const ModelMoeScratch* share_workspace,bool packed_prefill,InputPacking input_packing) {
  ZERO_ASSIGN(spec, validate(ctx,s,batch)); spec_ = spec; batch_ = batch;
  const bool small_token_input=input_packing==InputPacking::tokens;
  if (small_token_input && (!packed_prefill || (batch!=4 && batch!=8) || s.top!=8))
    return failure("token-indexed small MoE input requires packed M4/M8 Top-8");
  uint32_t window_finish=0;
  if (batch==4 || batch==8) {
    if (const char* setting=std::getenv("ZERO_MOE_WINDOW_FINISH")) {
      ZERO_ASSIGN(value,parse_number<uint32_t>(setting,"ZERO_MOE_WINDOW_FINISH"));window_finish=value;
      if (value>1) return failure("ZERO_MOE_WINDOW_FINISH must be 0 or 1");
    }
  }
  if (batch==1) {
    if (const char* setting=std::getenv("ZERO_MOE_DECODE_GATE_SUBGROUP")) {
      ZERO_ASSIGN(value,parse_number<uint32_t>(setting,"ZERO_MOE_DECODE_GATE_SUBGROUP"));
      if (value!=8 && value!=16) return failure("ZERO_MOE_DECODE_GATE_SUBGROUP must be 8 or 16");
      ZERO_CHECK(require_kernel_subgroup(ctx.subgroup_support(),value,true));
      if (value==16 && !(ctx.subgroup_support().operations & VK_SUBGROUP_FEATURE_SHUFFLE_BIT))
        return failure("SIMD16 gate needs subgroup shuffle",ErrorCode::unsupported);
      decode_gate_subgroup_=value;
    }
  }
  if (share_workspace && (share_workspace->batch_!=batch || share_workspace->spec_.hidden!=s.hidden ||
      share_workspace->spec_.intermediate!=s.intermediate || share_workspace->spec_.experts!=s.experts ||
      share_workspace->spec_.top!=s.top ||
      (!share_workspace->workspace_ || share_workspace->workspace_->device!=ctx.device())))
    return failure("incompatible shared MoE workspace");
  ZERO_ASSIGN(route_buffer, kernel_buffer(ctx,size_t(batch)*s.top*sizeof(ModelMoeRoute)));
  routes_ = std::move(route_buffer);
  if (share_workspace) {
    workspace_ = share_workspace->workspace_;
  } else {
    workspace_ = std::make_shared<Workspace>();
    workspace_->device = ctx.device();
    ZERO_ASSIGN(handoff, kernel_buffer(ctx,size_t(batch)*s.top*s.intermediate*sizeof(float)));
    workspace_->gate_output = std::move(handoff);
    ZERO_ASSIGN(partials, kernel_buffer(ctx,size_t(batch)*s.top*s.hidden*sizeof(float)));
    workspace_->partials = std::move(partials);
  }
  ZERO_ASSIGN(logits, kernel_buffer(ctx,size_t(batch)*s.experts*sizeof(float)));
  logits_ = std::move(logits);
  // Monotonic last-arrival counters: one per token, zeroed once at creation so
  // replay never needs a reset dispatch. The parallel router advances them by
  // its grid width and identifies the last arrival modulo that width.
  ZERO_ASSIGN(arrivals, kernel_upload<uint32_t>(ctx,std::vector<uint32_t>(batch, 0u)));
  routing_arrivals_ = std::move(arrivals);
  if (batch == 1) {
    if (const char* setting=std::getenv("ZERO_MOE_DECODE_XMX")) {
      const std::string_view text(setting);
      uint32_t splits=0;
      const auto parsed=std::from_chars(text.data(),text.data()+text.size(),splits);
      if (parsed.ec!=std::errc{} || parsed.ptr!=text.data()+text.size() ||
          (splits!=0 && splits!=1 && splits!=2 && splits!=4 && splits!=8 && splits!=16))
        return failure("ZERO_MOE_DECODE_XMX must be 0, 1, 2, 4, 8 or 16");
      if (splits && s.hidden==2304 && s.intermediate==1152 && s.top==8 &&
          ctx.xmx_moe_supported() && ctx.xmx_anv_accumulator_layout()) {
        decode_xmx_splits_=splits;
        if (const char* value=std::getenv("ZERO_MOE_DECODE_XMX_WG")) {
          const std::string_view workgroup_text(value);
          const auto number=std::from_chars(workgroup_text.data(),workgroup_text.data()+workgroup_text.size(),decode_xmx_workgroup_);
          if (number.ec!=std::errc{} || number.ptr!=workgroup_text.data()+workgroup_text.size() ||
              (decode_xmx_workgroup_!=32 && decode_xmx_workgroup_!=64 && decode_xmx_workgroup_!=128))
            return failure("ZERO_MOE_DECODE_XMX_WG must be 32, 64 or 128");
        }
        if ((decode_xmx_workgroup_/8u)%splits)
          return failure("M1 XMX workgroup must contain complete K split chains");
        if (const char* value=std::getenv("ZERO_MOE_DECODE_XMX_ROUTE_PACK")) {
          const std::string_view pack_text(value);
          if (pack_text!="0" && pack_text!="1") return failure("ZERO_MOE_DECODE_XMX_ROUTE_PACK must be 0 or 1");
          decode_route_pack_=pack_text=="1";
        }
        if (!workspace_->input.handle()) {
          ZERO_ASSIGN(planes,kernel_buffer(ctx,3u*s.hidden*sizeof(uint16_t)));
          workspace_->input=std::move(planes);
        }
        ZERO_ASSIGN(flag,Buffer::create(ctx,4*sizeof(uint32_t),kIndirectUsage));
        invalid_input_=std::move(flag);
        const std::array<uint32_t,4> one_row{0,1,0,0};
        ZERO_ASSIGN(step,kernel_upload<uint32_t>(ctx,one_row));
        full_step_=std::move(step);
      }
    }
    return {};
  }
  std::array<uint32_t, kStepWords> full_step{};
  full_step[1] = batch;
  ZERO_ASSIGN(step, kernel_upload<uint32_t>(ctx,full_step)); full_step_ = std::move(step);
  if (ctx.xmx_moe_supported() && ctx.xmx_anv_accumulator_layout()) {
    if (window_finish && s.hidden%64==0) {
      ZERO_ASSIGN(tickets,kernel_buffer(ctx,size_t(s.hidden/64)*sizeof(uint32_t)));
      window_tickets_=std::move(tickets);
    }
    const auto routes = batch * s.top;
    const bool bucketed=batch>=INKLING_EXPERT_PREFILL_BATCH ||
        ((batch==INKLING_SMALL_VERIFY_BATCH || batch==INKLING_PREFILL_BATCH) &&
         (packed_prefill || (share_workspace && share_workspace->gathered_)));
    const uint32_t job_rows = bucketed ? INKLING_PREFILL_BATCH : batch;
    // Each expert contributes at most seven padding rows across its eight-row jobs.
    const uint32_t bounded_jobs = (routes + 7u * std::min(s.experts,routes)) / 8u;
    const size_t gathered_rows = size_t(bounded_jobs) * INKLING_PREFILL_BATCH;
    gathered_ = bucketed &&
        gathered_rows * std::max(s.hidden,s.intermediate) * 3u * sizeof(uint16_t) <=
            ctx.properties().limits.maxStorageBufferRange;
    if (share_workspace) {
      if (!share_workspace->workspace_) return failure("missing shared MoE packed workspace");
      gathered_ = share_workspace->gathered_;
      fused_packing_ = share_workspace->fused_packing_;
      token_input_ = share_workspace->token_input_;
    } else if (gathered_) {
      ZERO_ASSIGN(supported,full_eight_supported(ctx,s));
      gathered_ = supported;
      if (gathered_) {
        if (INKLING_MOE_SCATTER_SHAPE(batch,s.top) || small_token_input) {
          ZERO_ASSIGN(supported_input,epilogue_supported(ctx,s,batch,true));
          token_input_=supported_input;
        }
        // Allocation and dispatch share the probed layout. Other dimensions
        // can exceed the token layout's register budget on the same driver.
        fused_packing_=token_input_;
        if (!fused_packing_) {
          ZERO_ASSIGN(supported_epilogue,epilogue_supported(ctx,s,batch,false));
          fused_packing_=supported_epilogue;
        }
        if (batch<INKLING_EXPERT_PREFILL_BATCH && !fused_packing_) gathered_=false;
      }
    }
    const uint32_t max_jobs = bucketed
        ? (gathered_ ? bounded_jobs : routes) : std::min(s.experts, routes);
    // Canonical jobs are followed by M8/M4 counts and partitioned canonical IDs.
    const size_t job_words=1+size_t(max_jobs)*(2+job_rows)+(gathered_ ? 1+max_jobs+uint32_t(fused_packing_) : 0);
    ZERO_ASSIGN(jobs, kernel_buffer(ctx,job_words*sizeof(uint32_t)));
    jobs_ = std::move(jobs);
    if (share_workspace) {
      workspace_ = share_workspace->workspace_;
    } else {
      const size_t input_rows=gathered_ && !token_input_ ? gathered_rows : batch;
      ZERO_ASSIGN(packed_input,kernel_buffer(ctx,input_rows*s.hidden*3*sizeof(uint16_t)));
      workspace_->input = std::move(packed_input);
      const size_t packed_bytes = (gathered_ ? gathered_rows : routes)*s.intermediate*3*sizeof(uint16_t);
      ZERO_ASSIGN(packed_handoff,kernel_buffer(ctx,packed_bytes));
      auto& destination=fused_packing_ ? workspace_->gate_output : workspace_->handoff;
      destination=std::move(packed_handoff);
    }
    ZERO_ASSIGN(invalid_input, kernel_buffer(ctx,(fused_packing_ ? 3u*routes : gathered_ ? routes : batch)*sizeof(uint32_t)));
    invalid_input_ = std::move(invalid_input);
    if (!fused_packing_) {
      ZERO_ASSIGN(invalid_handoff,kernel_buffer(ctx,routes*sizeof(uint32_t)));
      invalid_handoff_ = std::move(invalid_handoff);
    }
    ZERO_ASSIGN(launch, Buffer::create(ctx,(gathered_ ? INKLING_MOE_PREFILL_LAUNCHES : 2u)*sizeof(VkDispatchIndirectCommand),kIndirectUsage));
    xmx_launch_ = std::move(launch);
    if (fused_packing_) return {};
    const size_t fallback_bytes = sizeof(VkDispatchIndirectCommand) + routes * sizeof(uint32_t);
    ZERO_ASSIGN(gate_fallback, Buffer::create(ctx,fallback_bytes,kIndirectUsage));
    // Layers without XMX weights never write the list: it must read as empty.
    std::memset(gate_fallback.mapped(),0,gate_fallback.size());
    gate_fallback_ = std::move(gate_fallback);
    ZERO_ASSIGN(down_fallback, Buffer::create(ctx,fallback_bytes,kIndirectUsage));
    down_fallback_ = std::move(down_fallback);
  }
  return {};
}

std::span<const ModelMoeRoute> ModelMoeScratch::routes() const {
  return {routes_.data<ModelMoeRoute>(), size_t(batch_) * spec_.top};
}

std::span<const uint32_t> ModelMoeScratch::gate_direct_slots() const {
  if (inline_fallback_) {
    gate_direct_.clear();
    const auto flags=invalid_input_.data<uint32_t>();
    const auto selected=routes();
    for (uint32_t slot=0;slot<selected.size();++slot)
      if (selected[slot].expert<spec_.experts && flags[slot]) gate_direct_.push_back(slot);
    return gate_direct_;
  }
  if (!gate_fallback_.handle()) return {};
  // Indirect arguments {row groups, slot count, 1} precede the slot list.
  const auto* words = gate_fallback_.data<uint32_t>();
  const size_t capacity = gate_fallback_.size() / sizeof(uint32_t) - 3;
  return {words + 3, std::min<size_t>(words[1], capacity)};
}

std::span<const uint32_t> ModelMoeScratch::down_direct_slots() const {
  if (inline_fallback_) {
    down_direct_.clear();
    const auto selected=routes();
    const auto flags=invalid_input_.data<uint32_t>()+selected.size();
    for (uint32_t slot=0;slot<selected.size();++slot)
      if (selected[slot].expert<spec_.experts && flags[slot]) down_direct_.push_back(slot);
    return down_direct_;
  }
  if (!down_fallback_.handle()) return {};
  const auto* words = down_fallback_.data<uint32_t>();
  const size_t capacity = down_fallback_.size()/sizeof(uint32_t)-3;
  return {words+3,std::min<size_t>(words[1],capacity)};
}

Status ModelMoeWeights::Projection::upload(VkDeviceContext& ctx, std::span<const uint8_t> raw,
                                         uint32_t columns, size_t rows, uint32_t experts,
                                         bool q8, bool packed, bool gate, WeightRepack* repack) {
  StartupScope startup(q8?(packed?"Repack Q8_0 experts to XMX":"Reorder Q8_0 expert scale pairs"):
      (packed?"Repack NVFP4 experts to XMX":"Copy NVFP4 expert tensors"));
  startup.add({.source_bytes=raw.size(),.prepared_bytes=raw.size()});
  const size_t row_bytes = size_t(columns / 64) * (q8 ? 68 : 36);
  const size_t range = ctx.properties().limits.maxStorageBufferRange;
  if (rows > range / row_bytes)
    return failure("Inkling MoE expert exceeds Vulkan descriptor range");
  expert_bytes = rows * row_bytes;
  if (raw.size() != expert_bytes * experts)
    return failure("invalid Inkling MoE quantized tensor size");

  // A zero shard size lets the shader compile away the lookup for a single descriptor.
  const uint32_t per_buffer = uint32_t(std::min<size_t>(experts, range / expert_bytes));
  if (groups(experts, per_buffer) > buffers.size())
    return failure("Inkling MoE projection exceeds four storage descriptors");
  const uint32_t shard_size = per_buffer == experts ? 0u : per_buffer;
  specialization = shard_size | (q8 ? kQ8Format : 0u) | (packed ? uint32_t(INKLING_MOE_PACKED) : 0u);
  for (uint32_t first = 0, part = 0; first < experts; first += per_buffer, ++part) {
    const size_t bytes = std::min(per_buffer, experts - first) * expert_bytes;
    const auto source = raw.subspan(first * expert_bytes, bytes);
    if (packed && repack) {
      ZERO_ASSIGN(buffer,Buffer::device_local(ctx,bytes,VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
      buffers[part]=std::move(buffer);
      ZERO_CHECK(repack->queue_xmx(source,buffers[part],uint32_t(gate?rows/2:rows),columns/64,
          uint32_t(bytes/expert_bytes),gate,q8));
    } else if (q8) {
      ZERO_ASSIGN(buffer, kernel_buffer(ctx,bytes)); buffers[part] = std::move(buffer);
      if (packed) pack_xmx_q8(source,buffers[part].data<uint8_t>(),uint32_t(gate?rows/2:rows),
                              columns/64,uint32_t(bytes/expert_bytes),gate);
      else upload_q8_pairs(source, buffers[part].data<uint8_t>());
    } else if (packed) {
      ZERO_ASSIGN(buffer, kernel_buffer(ctx,bytes)); buffers[part] = std::move(buffer);
      pack_xmx_nvfp4(source, buffers[part].data<uint8_t>(), uint32_t(gate ? rows / 2 : rows),
                     columns / 64, uint32_t(bytes / expert_bytes), gate);
    } else {
      ZERO_ASSIGN(buffer, kernel_upload(ctx,source)); buffers[part] = std::move(buffer);
    }
  }
  return {};
}

const Buffer& ModelMoeWeights::Projection::binding(size_t index) const {
  return buffers[index].handle() ? buffers[index] : buffers[0];
}

Result<ModelMoeWeights> ModelMoeWeights::create(VkDeviceContext& ctx, ModelMoeSpec s, ModelMoeInputs inputs) {
  StartupScope startup("Load MoE expert and router weights");
  ModelMoeWeights weights;
  auto initialized=weights.initialize(ctx,s,inputs);
  // Gate/Up and Down share the bounded input ring. Complete the physical layer
  // before publishing its weights, including on failure before owners unwind.
  const auto retired=inputs.repack?inputs.repack->flush():Status{};
  ZERO_CHECK(initialized);
  ZERO_CHECK(retired);
  return weights;
}

Status ModelMoeWeights::initialize(VkDeviceContext& ctx, ModelMoeSpec s, ModelMoeInputs inputs) {
  ZERO_ASSIGN(spec, validate(ctx,s)); spec_ = spec;
  if (inputs.router.size() != size_t(s.experts) * s.hidden || inputs.bias.size() != s.experts ||
      inputs.gate_scale.size() != s.experts || inputs.down_scale.size() != s.experts)
    return failure("invalid Inkling MoE router, bias or expert scale size");
  const auto max_range = ctx.properties().limits.maxStorageBufferRange;
  q8_=inputs.q8;
  xmx_layout_ = ctx.xmx_moe_supported() && ctx.xmx_anv_accumulator_layout() &&
                inputs.gate_up.size() <= max_range && inputs.down.size() <= max_range;
  // Unsupported subgroup capabilities retain the existing SIMD16 path.
  const auto narrow = require_kernel_subgroup(ctx.subgroup_support(),8,true);
  packed_simd8_ = xmx_layout_ && narrow.has_value();
  constexpr uint32_t down_lanes = INKLING_MOE_DOWN_DECODE_LOCAL_SIZE;
  down_decode_ = packed_simd8_ && (ctx.subgroup_support().operations & VK_SUBGROUP_FEATURE_SHUFFLE_BIT) &&
      ctx.properties().limits.maxComputeWorkGroupInvocations >= down_lanes &&
      ctx.properties().limits.maxComputeWorkGroupSize[0] >= down_lanes &&
      ctx.subgroup_support().max_workgroup_subgroups >= down_lanes/8;
  ZERO_CHECK(gate_up_.upload(ctx, inputs.gate_up, s.hidden, size_t(s.intermediate) * 2, s.experts,
                  inputs.q8, xmx_layout_, true,inputs.repack));
  ZERO_CHECK(down_.upload(ctx, inputs.down, s.intermediate, s.hidden, s.experts, inputs.q8, xmx_layout_, false,inputs.repack));
  ZERO_CHECK(prepare_router(ctx,inputs.router));
  ZERO_ASSIGN(bias, kernel_upload(ctx,inputs.bias)); bias_ = std::move(bias);
  ZERO_ASSIGN(gate_scale, kernel_upload(ctx,inputs.gate_scale)); gate_scale_ = std::move(gate_scale);
  ZERO_ASSIGN(down_scale, kernel_upload(ctx,inputs.down_scale)); down_scale_ = std::move(down_scale);
  const std::array params{s.beta, s.linear_beta, s.route_scale};
  ZERO_ASSIGN(parameters, kernel_upload<float>(ctx,params)); params_ = std::move(parameters);
  return {};
}

Status ModelMoeWeights::record(KernelBatch& batch, const Buffer& input, const Buffer& output,
                             ModelMoeScratch& scratch, const Buffer* step, const Buffer* route_error,
                             const ModelMoeEpilogue* epilogue, bool routing_ready) const {
  const auto& s = spec_;
  const auto& t = scratch.spec_;
  const size_t row_bytes = size_t(s.hidden) * sizeof(float);
  const size_t input_bytes = scratch.batch_ * row_bytes;
  if (s.hidden != t.hidden || s.intermediate != t.intermediate ||
      s.experts != t.experts || input.size() < input_bytes || output.size() < input_bytes)
    return failure("Inkling MoE input, output or scratch shape mismatch");
  // Existing M<=8 callers only need the four-word header. The runner's M=64
  // prompt graph supplies the expanded token and tau payload.
  if (scratch.batch_ > 1 && step && (!step->handle() || step->size() < 20u * sizeof(uint32_t)))
    return failure("Inkling MoE step buffer is too small");
  if (route_error && route_error->size() < sizeof(uint32_t))
    return failure("Inkling MoE route error buffer is too small");
  if (routing_ready && scratch.batch_!=1)
    return failure("fused boundary routing currently requires M=1");
  if (epilogue && (!step || step->size() < 2 * sizeof(uint32_t) ||
      !epilogue->taps || !epilogue->state || !epilogue->residual ||
      !epilogue->tap_count || epilogue->ring_frames < epilogue->tap_count - 1 + scratch.batch_ ||
      epilogue->taps->size() < size_t(epilogue->tap_count) * row_bytes ||
      epilogue->state->size() < size_t(epilogue->ring_frames) * row_bytes ||
      epilogue->residual->size() < input_bytes))
    return failure("invalid Inkling MoE fused epilogue buffers or ring shape");
  const auto& active = scratch.batch_ == 1 ? bias_ : (step ? *step : scratch.full_step_);
  const uint32_t rows = scratch.batch_;
  const uint32_t routes = rows * t.top;
  PipelineSpec pipeline{rows, s.hidden, s.intermediate, s.experts};
  if (!routing_ready) ZERO_CHECK(record_router(batch,input,scratch,active,route_error));

  const bool expert_prefill = rows >= INKLING_EXPERT_PREFILL_BATCH || scratch.gathered_;
  // Q8 XMX has the gathered M8/M4 ABI. M1 and ordinary prompt batches keep
  // the exact scalar arithmetic over the same losslessly reordered weights.
  const bool xmx = rows > 1 && xmx_layout_ && (!q8_ || (expert_prefill && scratch.gathered_ && scratch.fused_packing_));
  const bool gathered = expert_prefill && scratch.gathered_;
  const bool fused = xmx && gathered && scratch.fused_packing_;
  const bool window_finish=xmx && !expert_prefill && epilogue && scratch.window_tickets_.handle() &&
      epilogue->tap_count<=8 && epilogue->ring_frames<=INKLING_DOWN_EPILOGUE_MASK;
  if (rows>INKLING_EXPERT_PREFILL_BATCH && !fused)
    return failure("large prefill requires supported packed XMX projections",ErrorCode::unsupported);
  scratch.inline_fallback_ = fused;
  const auto gate_xmx_shader = fused ? (q8_ ? "inkling_moe_prefill8_gate_q8_pack" : "inkling_moe_prefill8_gate_pack")
      : gathered ? "inkling_moe_prefill8_gate"
      : expert_prefill ? "inkling_moe_prefill_bucket_gate"
                                               : "inkling_moe_xmx_gate";
  const auto down_xmx_shader = fused ? (q8_ ? "inkling_moe_prefill8_down_q8_pack" : "inkling_moe_prefill8_down_pack")
      : gathered ? "inkling_moe_prefill8_down"
      : expert_prefill ? "inkling_moe_prefill_bucket_down"
                                               : "inkling_moe_xmx_down";
  PipelineSpec xmx_pipeline = pipeline;
  std::string compact_shader = "inkling_moe_compact";
  if (expert_prefill) {
    xmx_pipeline.batch_m = INKLING_PREFILL_BATCH;
    if (fused) xmx_pipeline.weight_format=prefill_config(rows,t.top,scratch.token_input_);
    compact_shader = fused ? "inkling_moe_compact_epilogue"
        : gathered ? "inkling_moe_compact_gather" : "inkling_moe_compact_prefill";
  }
  const auto& gate_fallback = xmx ? scratch.gate_fallback_ : bias_;
  const auto& down_fallback = xmx ? scratch.down_fallback_ : bias_;
  const auto pack = [&](const char* name, const Buffer& source, const Buffer& parts,
                        const Buffer& flags, uint32_t width, uint32_t count, bool by_token) -> Status {
    if (gathered) {
      uint32_t mode=(by_token ? uint32_t(INKLING_MOE_PACK_BY_TOKEN) : 0u) |
          (fused ? uint32_t(INKLING_MOE_PACK_TIGHT_ROWS) : 0u);
      if (fused && by_token && (INKLING_MOE_SCATTER_SHAPE(rows,t.top) || scratch.token_input_)) {
        mode|=INKLING_MOE_PACK_SCATTER;
        if (scratch.token_input_) mode|=INKLING_MOE_PACK_TOKEN_INPUT;
      }
      return batch.add(name,"inkling_moe_gather_pack",{rows,width,1,1,mode}, {},
          {{0,source},{1,parts,true},{2,flags,true},{7,scratch.jobs_},{10,active}},0,
          &scratch.xmx_launch_,INKLING_MOE_LAUNCH_GATHER*sizeof(VkDispatchIndirectCommand));
    }
    return batch.add(name,"inkling_moe_pack",{rows,width,1,1},{count,1,1},
        {{0,source},{1,parts,true},{2,flags,true},{10,active}});
  };
  if (xmx) {
    if (window_finish)
      ZERO_CHECK(batch.add("moe compact","inkling_moe_compact_finish",pipeline,{1,1,1},
          {{7,scratch.jobs_,true},{8,scratch.xmx_launch_,true},{9,scratch.routes_},{10,active},
           {12,scratch.window_tickets_,true}}));
    else if (fused)
      ZERO_CHECK(batch.add("moe compact",compact_shader,xmx_pipeline,{1,1,1},
          {{7,scratch.jobs_,true},{8,scratch.xmx_launch_,true},{9,scratch.routes_},{10,active},
           {13,scratch.invalid_input_,true}}));
    else
      ZERO_CHECK(batch.add("moe compact", compact_shader, xmx_pipeline, {1, 1, 1},
                {{7, scratch.jobs_, true}, {8, scratch.xmx_launch_, true}, {9, scratch.routes_}, {10, active}}));
    ZERO_CHECK(pack("split expert input",input,scratch.workspace_->input,scratch.invalid_input_,s.hidden,rows,true));
    // Expert-bucketed prefill jobs are dense and keep every row on XMX.
    const uint32_t singles = expert_prefill ? 0u : uint32_t(INKLING_MOE_DIRECT_SINGLES);
    if (!fused) ZERO_CHECK(batch.add("compact gate fallback", "inkling_moe_fallback", {rows, s.intermediate, 1, 1, singles},
              {1, 1, 1}, {{2, scratch.invalid_input_}, {7, gate_fallback, true}, {9, scratch.routes_}, {10, active}}));
    PipelineSpec gate_xmx = expert_prefill ? xmx_pipeline : pipeline;
    gate_xmx.weight_format = fused ? xmx_pipeline.weight_format : singles;
    ZERO_CHECK(batch.add("xmx gate and up", gate_xmx_shader, gate_xmx, {},
              {{0, scratch.workspace_->input}, {1, gate_up_.binding(0)}, {6, scratch.workspace_->gate_output, true},
               {7, scratch.jobs_}, {8, params_}, {10, gate_scale_}, {11, scratch.invalid_input_,fused},{12,input}},
              0, &scratch.xmx_launch_));
    if (gathered)
      ZERO_CHECK(batch.add("xmx short gate and up",fused ? (q8_ ? "inkling_moe_prefill4_gate_q8_pack" : "inkling_moe_prefill4_gate_pack") : "inkling_moe_prefill4_gate", gate_xmx, {},
                {{0, scratch.workspace_->input}, {1, gate_up_.binding(0)}, {6, scratch.workspace_->gate_output, true},
                 {7, scratch.jobs_}, {8, params_}, {10, gate_scale_}, {11, scratch.invalid_input_,fused},{12,input}},
                0, &scratch.xmx_launch_,INKLING_MOE_LAUNCH_GATE4*sizeof(VkDispatchIndirectCommand)));
    if (fused)
      ZERO_CHECK(batch.add("xmx tiny gate and up",q8_ ? "inkling_moe_prefill2_gate_q8_pack" : "inkling_moe_prefill2_gate_pack",gate_xmx,{},
          {{0,scratch.workspace_->input},{1,gate_up_.binding(0)},{6,scratch.workspace_->gate_output,true},
           {7,scratch.jobs_},{8,params_},{10,gate_scale_},{11,scratch.invalid_input_,true},{12,input}},
          0,&scratch.xmx_launch_,INKLING_MOE_LAUNCH_GATE2*sizeof(VkDispatchIndirectCommand)));
  }

  // Gathered projections own every 1..8-row bucket and repair inexact rows
  // inline. Only the legacy paths need separate scalar projection dispatches.
  const uint32_t fallback = xmx ? uint32_t(INKLING_MOE_FALLBACK) : 0u;
  pipeline.weight_format = gate_up_.specialization | fallback;
  const char* gate_shader = "inkling_moe_gate";
  const bool decode_shape = s.hidden == 2304 && s.intermediate == 1152;
  if (rows == 1 && packed_simd8_) {
    if (decode_shape && t.top == 8)
      gate_shader = scratch.decode_gate_subgroup_==16 ? "inkling_moe_gate_decode16" : "inkling_moe_gate_decode";
    else if (q8_) gate_shader = "inkling_moe_gate_virtual16";
  }
  const bool decode_xmx = decode_xmx_enabled(scratch);
  if (decode_xmx)
    ZERO_CHECK(record_xmx_decode_candidate(batch,s.experts,
        {input,gate_up_.binding(0),params_,scratch.routes_,gate_scale_,scratch.full_step_,
         scratch.workspace_->input,scratch.invalid_input_,scratch.workspace_->gate_output},
        scratch.decode_xmx_splits_,true,scratch.decode_xmx_workgroup_,1,
        !routing_ready && router_bf16_ && scratch.decode_route_pack_));
  else if (!fused)
    ZERO_CHECK(batch.add("moe_gate_up", gate_shader, pipeline, {groups(s.intermediate,kProjectionRows),routes,1},
            {{0,input},{1,gate_up_.binding(0)},{2,gate_up_.binding(1)},
             {3,gate_up_.binding(2)},{4,gate_up_.binding(3)},{6,scratch.workspace_->gate_output,true},
             {7,gate_fallback},{8,params_},{9,scratch.routes_},{10,gate_scale_},{11,active}},
            gate_up_.expert_bytes * routes, xmx ? &gate_fallback : nullptr,0,
            {.moe_top_k=s.top,.moe_experts=s.experts}));

  // In packed prefill, Gate publishes the three SwiGLU planes in binding 6
  // and the per-route repair flags. KernelBatch's compute-write to compute-read
  // barrier makes both visible to Down after all three Gate dispatches finish.
  if (xmx) {
    const auto& down_flags = fused ? scratch.invalid_input_ : scratch.invalid_handoff_;
    const auto& down_parts = fused ? scratch.workspace_->gate_output : scratch.workspace_->handoff;
    if (!fused)
      ZERO_CHECK(pack("split expert handoff",scratch.workspace_->gate_output,down_parts,down_flags,s.intermediate,routes,false));
    if (!fused) ZERO_CHECK(batch.add("compact down fallback", "inkling_moe_fallback",
              {rows, s.hidden, 1, 1}, {1, 1, 1},{{2,down_flags},{7,down_fallback,true},{10,active}}));
    if (window_finish)
      return record_window_down(batch,output,scratch,active,down_parts,down_flags,*epilogue);
    PipelineSpec down_xmx = expert_prefill ? xmx_pipeline : pipeline;
    if (fused) down_xmx.weight_format = xmx_pipeline.weight_format;
    ZERO_CHECK(batch.add("xmx down", down_xmx_shader, down_xmx, {},
              {{1, down_.binding(0)}, {5, scratch.workspace_->partials, true}, {6,down_parts},
               {7, scratch.jobs_}, {9, scratch.routes_}, {10,down_flags}, {11, down_scale_}},
              0, &scratch.xmx_launch_, sizeof(VkDispatchIndirectCommand)));
    if (gathered)
      ZERO_CHECK(batch.add("xmx short down",fused ? (q8_ ? "inkling_moe_prefill4_down_q8_pack" : "inkling_moe_prefill4_down_pack") : "inkling_moe_prefill4_down",down_xmx, {},
                {{1, down_.binding(0)}, {5, scratch.workspace_->partials, true}, {6,down_parts},
                 {7, scratch.jobs_}, {9, scratch.routes_}, {10,down_flags}, {11, down_scale_}},
                0, &scratch.xmx_launch_, INKLING_MOE_LAUNCH_DOWN4*sizeof(VkDispatchIndirectCommand)));
    if (fused)
      ZERO_CHECK(batch.add("xmx tiny down",q8_ ? "inkling_moe_prefill2_down_q8_pack" : "inkling_moe_prefill2_down_pack",down_xmx,{},
          {{1,down_.binding(0)},{5,scratch.workspace_->partials,true},{6,down_parts},
           {7,scratch.jobs_},{9,scratch.routes_},{10,down_flags},{11,down_scale_}},
          0,&scratch.xmx_launch_,INKLING_MOE_LAUNCH_DOWN2*sizeof(VkDispatchIndirectCommand)));
  }
  pipeline.weight_format = down_.specialization | fallback;
  // Keep the split projection for reduced draft routing and devices without
  // the measured workgroup layout. A full top-eight group reduces locally.
  const bool parallel_down = !q8_ && decode_shape && s.top == 8 && down_.specialization == INKLING_MOE_PACKED;
  const bool local_down = decode_shape && s.top == 8 && t.top == 8 && down_decode_;
  if (rows == 1 && (!parallel_down || local_down) && (!epilogue || (epilogue->tap_count <= INKLING_DOWN_EPILOGUE_MASK &&
                                epilogue->ring_frames <= INKLING_DOWN_EPILOGUE_MASK))) {
    // One workgroup owns eight complete columns, including every selected
    // expert. Routing-order FP32 additions precede the optional stateful tail;
    // no other workgroup produces or reads this column's reduction/state.
    pipeline.experts = epilogue ? epilogue->tap_count |
        (epilogue->ring_frames << INKLING_DOWN_EPILOGUE_SHIFT) : 1u;
    const char* down_shader = q8_ && packed_simd8_ ? "inkling_moe_down_output_virtual16" : "inkling_moe_down_output";
    if (local_down) down_shader = "inkling_moe_down_decode";
    if (epilogue)
      ZERO_CHECK(batch.add("moe_down_reduce_post_residual", down_shader, pipeline,
          {groups(s.hidden,kProjectionRows),1,1},
          {{1,down_.binding(0)},{2,down_.binding(1)},{3,down_.binding(2)},{4,down_.binding(3)},
           {5,output,true},{6,scratch.workspace_->gate_output},{9,scratch.routes_},{10,*step},{11,down_scale_},
           {12,*epilogue->state,true},{13,*epilogue->residual},{14,*epilogue->taps}},
          down_.expert_bytes * routes,nullptr,0,{.moe_top_k=s.top,.moe_experts=s.experts}));
    else
      ZERO_CHECK(batch.add("moe_down_reduce", down_shader, pipeline,
          {groups(s.hidden,kProjectionRows),1,1},
          {{1,down_.binding(0)},{2,down_.binding(1)},{3,down_.binding(2)},{4,down_.binding(3)},
           {5,output,true},{6,scratch.workspace_->gate_output},{9,scratch.routes_},{10,active},{11,down_scale_}},
          down_.expert_bytes * routes,nullptr,0,{.moe_top_k=s.top,.moe_experts=s.experts}));
    return {};
  }
  if (!fused) ZERO_CHECK(batch.add("moe_down", "inkling_moe_down", pipeline, {groups(s.hidden,kProjectionRows),routes,1},
            {{1,down_.binding(0)},{2,down_.binding(1)},{3,down_.binding(2)},{4,down_.binding(3)},
             {5,scratch.workspace_->partials,true},{6,scratch.workspace_->gate_output},{7,down_fallback},
             {9,scratch.routes_},{10,active},{11,down_scale_}},
            down_.expert_bytes * routes, xmx ? &down_fallback : nullptr,0,
            {.moe_top_k=s.top,.moe_experts=s.experts}));

  if (epilogue) {
    const uint32_t token_tile=INKLING_MOE_OUTPUT_TILE(rows);
    ZERO_CHECK(batch.add("moe_reduce_post_residual", "fused_moe_output",
              {rows,s.hidden,epilogue->tap_count,epilogue->ring_frames,token_tile<<INKLING_MOE_OUTPUT_TOKEN_SHIFT},
              {groups(s.hidden,kReduceWidth),epilogue->tap_count<=8u?
                  groups(rows,token_tile):1u,1},
              {{1,*epilogue->taps},{4,*epilogue->state,true},{5,scratch.workspace_->partials},
               {6,*epilogue->residual},{7,output,true},{10,*step}},
              scratch.workspace_->partials.size() + input_bytes));
    return {};
  }
  pipeline.weight_format = 0;
  ZERO_CHECK(batch.add("moe_reduce", "inkling_moe_reduce", pipeline, {groups(s.hidden,kReduceWidth),rows,1},
            {{5,scratch.workspace_->partials},{7,output,true},{10,active}},
            scratch.workspace_->partials.size() + input_bytes));
  return {};
}
}
