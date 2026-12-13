// The prompt cache of Qwen4Ze: the sequence's tokens and state buffers in one file (state_file.hpp).
#include "model/state_file.hpp"
#include "runner/state_rows.hpp"
#include "runner/ze.hpp"

#include <algorithm>

namespace zero {
namespace {
constexpr size_t chunk_bytes=16u<<20;
}

size_t Qwen4Ze::state_bytes(const std::string& name, size_t size, size_t count) const noexcept {
  return qwen4_state_bytes(name,size,count,positions_,qsa_stride(),c_.pool);
}

// What must match for a saved sequence to mean the same thing: the model file, the shapes the buffers were sized
// by, and the options that change their layout or contents.
uint64_t Qwen4Ze::state_identity() const noexcept {
  uint64_t hash=1469598103934665603ull;
  for (const uint64_t value:{uint64_t(file_.mapped_size()),file_.tensor_count(),uint64_t(c_.layers),uint64_t(c_.kv_heads),
                             uint64_t(c_.value_heads),uint64_t(c_.state_size),uint64_t(c_.pool),uint64_t(positions_),
                             uint64_t(options_.nvfp4_kv),uint64_t(options_.qsa),uint64_t(weights_->states().size()),
                             // The embeddings come from the engram table, so another table gives another state.
                             uint64_t(engram_.file().mapped_size()),engram_.rows(),uint64_t(engram_.row_bytes())})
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
  if (count>positions_ || !qwen4_state_resumes(reader.tokens(),input))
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

// A snapshot is the file's content kept in device memory: the same rows in use, so a restore is a copy.
Status Qwen4Ze::snapshot(size_t slot) {
  if (slot>=snapshots_.size()) return failure("Qwen4: no such snapshot slot");
  Copy& copy=snapshots_[slot];
  copy.tokens.clear();
  if (options_.draft || failed_ || tokens_.empty()) return {};
  const auto& states=weights_->states();
  if (copy.buffers.size()!=states.size()) { copy.buffers.clear(); copy.buffers.resize(states.size()); }
  for (size_t i=0;i<states.size();++i) {
    const size_t used=state_bytes(states[i].first,states[i].second->size(),tokens_.size());
    if (copy.buffers[i].size()<used) {
      auto created=ZeBuffer::create(*context_,used,ZeMemory::device);
      if (!created) {  // no memory for a copy: no snapshot, the sequence goes on
        copy.buffers.clear();  // and the buffers already made are no use without the rest
        return {};
      }
      copy.buffers[i]=std::move(*created);
    }
    ZERO_CHECK(context_->copy(copy.buffers[i].data<uint8_t>(),states[i].second->data<uint8_t>(),used));
  }
  copy.tokens=tokens_;
  return {};
}

Result<size_t> Qwen4Ze::restore_snapshot(std::span<const uint32_t> input) {
  std::array<std::span<const uint32_t>,snapshot_slots> held;
  for (size_t slot=0;slot<snapshot_slots;++slot) held[slot]=snapshots_[slot].tokens;
  const size_t slot=qwen4_state_longest(held,input);
  if (options_.draft || failed_ || slot==snapshot_slots) return size_t(0);
  const Copy& copy=snapshots_[slot];
  const auto& states=weights_->states();
  if (copy.buffers.size()!=states.size()) return size_t(0);
  const size_t count=copy.tokens.size();
  reset();
  for (size_t i=0;i<states.size();++i) {
    const size_t used=state_bytes(states[i].first,states[i].second->size(),count);
    if (const Status copied=context_->copy(states[i].second->data<uint8_t>(),copy.buffers[i].data<uint8_t>(),used);!copied) {
      reset();
      return std::unexpected(copied.error());
    }
  }
  tokens_=copy.tokens;
  return count;
}
}
