// The prompt cache of Qwen4Ze: the sequence's tokens and state buffers in one file (qwen4_state_file.hpp).
#include "qwen4/model/qwen4_state_file.hpp"
#include "qwen4/ze/qwen4_ze.hpp"

#include <algorithm>

namespace zero {
namespace {
constexpr size_t chunk_bytes=16u<<20;
bool ends_with(const std::string& s, std::string_view suffix) { return s.ends_with(suffix); }
bool is_prefix(std::span<const uint32_t> held, std::span<const uint32_t> input) {
  return held.size()<=input.size() && std::ranges::equal(held,input.first(held.size()));
}
}

// Keys and values are [position][...] and the pooled indexer keys [block][...], so the rows in use are a prefix;
// the recurrent buffers (GDN state, convolution histories) are whole. The DFlash 2 taps ring is [position][...] too.
size_t Qwen4Ze::state_bytes(const std::string& name, size_t size, size_t count) const {
  if (ends_with(name,"keys") || ends_with(name,"values") || name=="taps") return size/positions_*std::min<size_t>(count,positions_);
  if (ends_with(name,"index_pooled")) {
    const size_t blocks=qsa_stride();
    return size/blocks*std::min<size_t>((count+c_.pool-1)/c_.pool,blocks);
  }
  return size;
}

// What must match for a saved sequence to mean the same thing: the model file, the shapes the buffers were sized
// by, and the options that change their layout or contents.
uint64_t Qwen4Ze::state_identity() const {
  uint64_t hash=1469598103934665603ull;
  for (const uint64_t value:{uint64_t(file_.mapped_size()),file_.tensor_count(),uint64_t(c_.layers),uint64_t(c_.kv_heads),
                             uint64_t(c_.value_heads),uint64_t(c_.state_size),uint64_t(c_.pool),uint64_t(positions_),
                             uint64_t(options_.nvfp4_kv),uint64_t(options_.qsa),uint64_t(weights_->states().size())})
    hash=(hash^value)*1099511628211ull;
  return hash;
}

Status Qwen4Ze::save_state(const std::string& path) {
  if (options_.draft) return failure("the prompt cache does not support --draft");
  if (failed_ || tokens_.empty()) return failure("Qwen4: no sequence to save");
  const auto& states=weights_->states();
  ZERO_ASSIGN(writer,Qwen4StateWriter::create(path,state_identity(),tokens_,uint32_t(states.size())));
  ZERO_ASSIGN(staging,ZeBuffer::create(*context_,chunk_bytes));
  for (const auto& [name,buffer]:states) {
    const size_t used=state_bytes(name,buffer->size(),tokens_.size());
    ZERO_CHECK(writer.begin(name,used));
    for (size_t done=0;done<used;done+=chunk_bytes) {
      const size_t bytes=std::min(chunk_bytes,used-done);
      ZERO_CHECK(context_->copy(staging.mapped(),buffer->data<uint8_t>()+done,bytes));
      ZERO_CHECK(writer.append({staging.data<uint8_t>(),bytes}));
    }
  }
  return writer.finish();
}

Result<size_t> Qwen4Ze::load_state(const std::string& path, std::span<const uint32_t> input) {
  if (options_.draft || failed_) return size_t(0);
  ZERO_ASSIGN(found,Qwen4StateReader::open(path,state_identity()));
  if (!found) return size_t(0);
  auto& reader=*found;
  const size_t count=reader.tokens().size();
  // One token must stay to process: it gives the logits, which the file does not hold.
  if (count==0 || count>=input.size() || count>positions_ || !is_prefix(reader.tokens(),input))
    return size_t(0);
  const auto& states=weights_->states();
  if (reader.sections().size()!=states.size()) return size_t(0);
  for (size_t i=0;i<states.size();++i)
    if (reader.sections()[i].name!=states[i].first ||
        reader.sections()[i].size!=state_bytes(states[i].first,states[i].second->size(),count))
      return size_t(0);
  ZERO_ASSIGN(staging,ZeBuffer::create(*context_,chunk_bytes));
  reset();
  const auto restore=[&]()->Status {
    for (size_t i=0;i<states.size();++i) {
      const auto& section=reader.sections()[i];
      for (uint64_t done=0;done<section.size;done+=chunk_bytes) {
        const size_t bytes=size_t(std::min<uint64_t>(chunk_bytes,section.size-done));
        ZERO_CHECK(reader.read(section,done,{staging.data<uint8_t>(),bytes}));
        ZERO_CHECK(context_->copy(states[i].second->data<uint8_t>()+done,staging.mapped(),bytes));
      }
    }
    return {};
  };
  if (const Status status=restore();!status) {
    reset();
    return std::unexpected(status.error());
  }
  tokens_=reader.tokens();
  return count;
}

// The snapshot is the file's content kept in device memory: the same rows in use, so a restore is a copy.
Status Qwen4Ze::snapshot() {
  snapshot_tokens_.clear();
  if (options_.draft || failed_ || tokens_.empty()) return {};
  const auto& states=weights_->states();
  if (snapshot_.size()!=states.size()) { snapshot_.clear(); snapshot_.resize(states.size()); }
  for (size_t i=0;i<states.size();++i) {
    const size_t used=state_bytes(states[i].first,states[i].second->size(),tokens_.size());
    if (snapshot_[i].size()<used) {
      auto created=ZeBuffer::create(*context_,used,ZeMemory::device);
      if (!created) return {};  // no memory for a copy: no snapshot, the sequence goes on
      snapshot_[i]=std::move(*created);
    }
    ZERO_CHECK(context_->copy(snapshot_[i].data<uint8_t>(),states[i].second->data<uint8_t>(),used));
  }
  snapshot_tokens_=tokens_;
  return {};
}

Result<size_t> Qwen4Ze::restore_snapshot(std::span<const uint32_t> input) {
  const size_t count=snapshot_tokens_.size();
  const auto& states=weights_->states();
  if (!count || count>=input.size() || snapshot_.size()!=states.size() || !is_prefix(snapshot_tokens_,input)) return size_t(0);
  reset();
  for (size_t i=0;i<states.size();++i) {
    const size_t used=state_bytes(states[i].first,states[i].second->size(),count);
    if (const Status copied=context_->copy(states[i].second->data<uint8_t>(),snapshot_[i].data<uint8_t>(),used);!copied) {
      reset();
      return std::unexpected(copied.error());
    }
  }
  tokens_=snapshot_tokens_;
  return count;
}
}
