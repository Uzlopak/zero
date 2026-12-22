// A captured checkpoint described for write_checkpoint_stream(). Rows still held only by the sequence (live) or
// by a published device prefix are copied through the caller's staging buffer when the file is written, so the
// write never needs a host copy of the whole state. It must run before the sequence moves on.
#include "runner/kv_prefix.hpp"
#include "runner/ze.hpp"

namespace zero {
Result<StreamCheckpoint> Qwen4Ze::anchor_stream(const Checkpoint& saved) const {
  StreamCheckpoint out{saved.tokens,saved.draft_position,saved.end,{},{}};
  for (const auto& buffer:saved.whole) out.whole.push_back({buffer.size(),buffer.span(),{}});
  const auto device=[this](const uint8_t* source,size_t size) {
    return StreamBuffer{size,{},[this,source,size](size_t offset,std::span<uint8_t> chunk)->Status {
      if (offset>size || chunk.size()>size-offset) return failure("anchor copy outside its rows",ErrorCode::internal);
      const ZeCopyRegion region{chunk,{source+offset,chunk.size()},chunk.size()};
      return checkpoint_copies_.run(*context_,{&region,1});
    }};
  };
  for (const auto& segment:saved.segments) {
    StreamSegment part{segment->from,segment->to,{},segment};
    size_t j=0;
    for (const auto& [name,buffer]:weights_->states()) {
      const StateRows rows=state_rows(name,buffer->size());
      if (!rows.row) continue;
      auto range=qwen4_state_range(rows,segment->from,segment->to,buffer->size());
      const bool attention=KvCopyPin::attention(name);
      if (attention && segment->device) {
        // A published prefix holds rows [0, boundary) in the state buffer's layout.
        const ZeBuffer* view=segment->device->find(name);
        if (!view || segment->from || segment->to!=segment->device->boundary() || view->size()<range.bytes)
          return failure("unsupported device prefix for a streamed checkpoint",ErrorCode::unsupported);
        part.rows.push_back(device(view->data<uint8_t>(),range.bytes));
      } else if (!segment->rows.empty()) {
        if (j>=segment->rows.size() || segment->rows[j].size()!=range.bytes)
          return failure("checkpoint rows do not match the state layout",ErrorCode::internal);
        part.rows.push_back({range.bytes,segment->rows[j].span(),{}});
      } else {
        // Live rows: the same ranges fetch_rows() copies.
        if (attention && bound_prefix_) {
          if (segment->from<bound_prefix_->to) return failure("checkpoint overlaps shared KV");
          range.offset-=rows.row*bound_prefix_->to;
        }
        part.rows.push_back(device(buffer->data<uint8_t>()+range.offset,range.bytes));
      }
      ++j;
    }
    out.segments.push_back(std::move(part));
  }
  return out;
}
}
