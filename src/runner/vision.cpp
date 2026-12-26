#include "runner/shared.hpp"
#include "speculation/gdn_pending.hpp"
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
  if (!tokens_.empty() || vision_ || dflash_ || options_.ngram ||
      chunks_.empty() || options_.trace || layers_!=c_.layers)
    return failure("image input needs a fresh full Qwen4 sequence with optional MTP");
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
    if (device_rows || c_.hidden!=vision_device_width) return failure("invalid device image layout");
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
      clear_vision_graphs();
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
  ZERO_CHECK(settle());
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
  if (auto* pending=weights_->pending_gdn()) pending->discard();
  size_t i=0;
  for (const auto& [name,buffer]:weights_->states()) {
    if (state_rows(name,buffer->size()).row) continue;
    if (i>=visual_backup_.buffers.size() || visual_backup_.buffers[i].size()!=buffer->size())
      return failure("invalid visual prompt backup",ErrorCode::internal);
    ZERO_CHECK(context_->copy(buffer->mapped(),visual_backup_.buffers[i++].data(),buffer->size()));
  }
  // whole_buffers appends the trunk residual used to predict the next
  // token. The draft KV contains one fewer row than the visual trunk.
  if (draft_block_) {
    const auto bytes=size_t(c_.hidden)*c_.hc_count*4;
    if (i>=visual_backup_.buffers.size() || visual_backup_.buffers[i].size()!=bytes)
      return failure("invalid visual MTP residual",ErrorCode::internal);
    ZERO_CHECK(context_->copy(s_->residual->mapped(),visual_backup_.buffers[i].data(),bytes));
    draft_position_=uint32_t(end-1);
    drafted_=false;
  }
  tokens_.resize(end);
  if (penalty_state_) penalty_state_->rewind(end);
  selected_=false;
  return {};
}

void Qwen4Ze::clear_vision_graphs() {
  last_verify_=nullptr;
  vision_verify_={};
  vision_trunk_.reset();
  vision_graphs_={};
}

Result<Qwen4ZeVerify*> Qwen4Ze::vision_verifier(uint32_t width) {
  // Proposals contain text only. Verification must still use the image
  // position map, QSA keys and the same arithmetic as visual decode.
  if (!vision_trunk_) {
    ZERO_ASSIGN(trunk,Qwen4ZePrefill::create(*context_,kernel_directory_,*weights_,c_,layers_,engram_,positions_,
        Qwen4ZeVerify::max_width,chunks_.front().get(),options_.nvfp4_kv,nullptr,options_.qsa_pair,&vision_inputs_));
    vision_trunk_=std::move(trunk);
  }
  return vision_verify_.get(width,[&] {
    return Qwen4ZeVerify::create(*context_,kernel_directory_,*weights_,c_,engram_,positions_,width,
        options_.nvfp4_kv,nullptr,{},Qwen4ZeVerify::Mode::verify,vision_trunk_.get());
  });
}

Status Qwen4Ze::vision_prefill(std::span<const uint32_t> tokens,bool select_last,bool decode) {
  selected_=false;
  while (!tokens.empty()) {
    const auto n=uint32_t(std::min<size_t>(tokens.size(),chunks_.front()->capacity()));
    const uint32_t width=Qwen4ZePrefill::vision_width(uint32_t(tokens_.size()),n,qsa_blocks());
    ZERO_ASSIGN(graph,vision_graphs_.get(width,[&] {
      return Qwen4ZePrefill::create(*context_,kernel_directory_,*weights_,c_,layers_,engram_,positions_,
          width,chunks_.front().get(),options_.nvfp4_kv,nullptr,options_.qsa_pair,&vision_inputs_);
    }));
    ZERO_CHECK(chunk(*graph,tokens.first(width),{},decode));
    tokens=tokens.subspan(width);
    if (tokens.empty() && select_last) {
      if (!draft_block_) ZERO_CHECK(adopt(*graph));
      return select();
    }
  }
  return {};
}
}
