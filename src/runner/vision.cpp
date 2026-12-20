#include "runner/ze.hpp"
#include "runner/vision_upload.hpp"
#include "core/memory.hpp"
#include <algorithm>

namespace zero {
Status Qwen4Ze::set_vision(const VisionPrompt& input) {
  return set_vision_impl(input,nullptr,nullptr);
}

Status Qwen4Ze::set_vision_rows(const VisionPrompt& input,const ZeBuffer& rows,const ZeContext& owner) {
  return set_vision_impl(input,&rows,&owner);
}

Status Qwen4Ze::set_vision_impl(const VisionPrompt& input,const ZeBuffer* device_rows,const ZeContext* owner) {
  static_assert(sizeof(VisionPosition)==16);
  if (!tokens_.empty() || vision_ || options_.draft || dflash_ || options_.ngram || options_.nvfp4_kv ||
      chunks_.empty() || options_.trace || layers_!=c_.layers)
    return failure("image input needs a fresh Qwen4 sequence with FP32 KV and no speculation");
  if (input.positions.size()!=positions_ || input.tokens.size()>=positions_)
    return failure("invalid Qwen4 image positions");
  size_t rows=0;
  for (size_t i=0;i<input.positions.size();++i) {
    const auto row=input.positions[i].row;
    if (row && (row!=++rows || i>=input.tokens.size() || uint32_t(input.tokens[i])!=c_.ple.image))
      return failure("image row does not match the PLE token");
  }
  if (!rows || rows>UINT32_MAX/c_.hidden) return failure("invalid Qwen4 image row count");
  VisionUpload plan;
  if (input.device) {
    if (device_rows || c_.hidden!=2048) return failure("invalid device image layout");
    ZERO_ASSIGN(upload,plan_vision_upload(*context_,input,rows));
    plan=std::move(upload);
  } else {
    plan.bytes=rows*c_.hidden*sizeof(float);
    if (device_rows) {
      if (owner!=context_.get() || device_rows->size()!=plan.bytes)
        return failure("invalid Qwen4 image row context or buffer");
      ZERO_CHECK(check_vision_device_buffer(*context_,*device_rows));
      plan.unique.push_back(device_rows);
    } else if (input.embeddings.size()!=rows*c_.hidden) return failure("image row count mismatch");
  }
  const auto ensure=[&](ZeBuffer& buffer,size_t bytes)->Status {
    if (buffer.size()<bytes) {
      vision_graphs_={};
      buffer={};
      ZERO_ASSIGN(storage,ZeBuffer::create(*context_,bytes,ZeMemory::device_unfilled));
      buffer=std::move(storage);
    }
    return {};
  };
  // Recorded prefill graphs bind stable decoder allocations. Synchronous copies
  // finish before the queued prompt releases its leases, even after LRU eviction.
  const auto& positions=plan.remapped.empty()?input.positions:plan.remapped;
  const auto bytes=std::span(positions).size_bytes();
  ZERO_CHECK(ensure(vision_inputs_.positions,bytes));
  ZERO_CHECK(ensure(vision_inputs_.embeddings,plan.bytes));
  ZERO_CHECK(context_->copy(vision_inputs_.positions.mapped(),positions.data(),bytes));
  auto* dst=vision_inputs_.embeddings.data<uint8_t>();
  if (plan.unique.empty()) ZERO_CHECK(context_->copy(dst,input.embeddings.data(),plan.bytes));
  for (const auto* buffer:plan.unique) {
    ZERO_CHECK(context_->copy(dst,buffer->mapped(),buffer->size()));
    dst+=buffer->size();
  }
  vision_=true;
  return {};
}

Result<bool> Qwen4Ze::keep_vision() {
  if (!vision_ || failed_ || tokens_.empty()) return failure("no visual sequence to keep");
  visual_backup_={};
  visual_charge_.reset();
  const auto limits=checkpoints_.limits();
  if (checkpoints_.entries().size()>=limits.count) return false;
  const auto whole=whole_buffers();
  size_t bytes=0;
  std::vector<size_t> sizes;
  for (const auto& buffer:whole) {
    sizes.push_back(buffer.second);
    bytes+=buffer.second;
  }
  if (bytes>limits.bytes || checkpoints_.bytes()>limits.bytes-bytes) return false;
  const auto free=available_memory();
  if (!free || *free<bytes+checkpoint_reserve()) return false;
  std::optional<CheckpointBudget::Reservation> charge;
  if (pool_) {
    auto held=pool_->reserve_visual(bytes);
    if (!held) return false;
    charge.emplace(std::move(*held));
  }
  auto buffers=host_block(sizes,checkpoints_.memory());
  if (!buffers) return false;
  for (size_t i=0;i<whole.size();++i)
    ZERO_CHECK(context_->copy((*buffers)[i].data(),whole[i].first,whole[i].second));
  visual_backup_={std::move(*buffers),tokens_.size(),bytes};
  if (charge) visual_charge_.emplace(std::move(*charge));
  return true;
}

Status Qwen4Ze::restore_vision(size_t end) {
  if (!vision_ || !end || failed_ || end!=visual_backup_.end || end>tokens_.size())
    return failure("no matching visual prompt backup");
  size_t i=0;
  for (const auto& [name,buffer]:weights_->states()) {
    if (state_rows(name,buffer->size()).row) continue;
    if (i>=visual_backup_.buffers.size() || visual_backup_.buffers[i].size()!=buffer->size())
      return failure("invalid visual prompt backup",ErrorCode::internal);
    ZERO_CHECK(context_->copy(buffer->mapped(),visual_backup_.buffers[i++].data(),buffer->size()));
  }
  tokens_.resize(end);
  if (penalty_state_) penalty_state_->rewind(end);
  selected_=false;
  return {};
}

// Use the same position map for prompt chunks and single-token decoding. The
// text-only verification and decode graphs use physical slots for RoPE.
Status Qwen4Ze::vision_prefill(std::span<const uint32_t> tokens,bool select_last) {
  selected_=false;
  while (!tokens.empty()) {
    const auto n=uint32_t(std::min<size_t>(tokens.size(),chunks_.front()->capacity()));
    const uint32_t width=Qwen4ZePrefill::vision_width(uint32_t(tokens_.size()),n,qsa_blocks());
    ZERO_ASSIGN(graph,vision_graphs_.get(width,[&] {
      return Qwen4ZePrefill::create(*context_,kernel_directory_,*weights_,c_,layers_,engram_,positions_,
          width,chunks_.front().get(),false,nullptr,false,&vision_inputs_);
    }));
    ZERO_CHECK(chunk(*graph,tokens.first(width)));
    tokens=tokens.subspan(width);
    if (tokens.empty() && select_last) {
      ZERO_CHECK(adopt(*graph));
      return select();
    }
  }
  return {};
}
}
