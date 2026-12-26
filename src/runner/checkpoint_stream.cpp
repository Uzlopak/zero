// Checkpoints as sections of a state file: "s<i>" a segment's range and "s<i>.<j>" its rows, then "c<i>" a
// checkpoint's fields (u32 words) and "c<i>.<j>" its whole buffers, then "checksum". Host buffers and
// streamed buffers go through the same writer, so both make the same file.
#include "runner/checkpoint_stream.hpp"
#include "model/state_file.hpp"
#include "runner/checkpoint_sections.hpp"
#include "runner/checkpoints.hpp"

#include <map>

namespace zero {
namespace {
struct FileEntry {
  std::vector<uint32_t> fields;  // draft position, end, token count, tokens, segment ids
  std::vector<StreamBuffer> whole;
};
struct FilePlan {
  std::vector<StreamSegment> segments;
  std::vector<FileEntry> entries;
  std::span<const uint32_t> index;  // the tokens of a single-entry file, for lookups by header
};

[[nodiscard]] Status emit(const std::string& path, uint64_t identity, const FilePlan& plan, std::span<uint8_t> staging) {
  uint32_t sections=1;
  for (const auto& segment:plan.segments) sections+=1+uint32_t(segment.rows.size());
  for (const auto& entry:plan.entries) sections+=1+uint32_t(entry.whole.size());
  Qwen4StateWriter::remove_abandoned(path);  // a killed run's, with its prompt in it
  ZERO_ASSIGN(writer,Qwen4StateWriter::create(path,identity,plan.index,sections));
  Emitter out(writer,staging);
  out.checksum.word(identity);
  for (size_t i=0;i<plan.segments.size();++i) {
    const std::string name="s"+std::to_string(i);
    const uint32_t range[2]{plan.segments[i].from,plan.segments[i].to};
    ZERO_CHECK(out.words(name,range));
    ZERO_CHECK(out.buffers(name,plan.segments[i].rows));
  }
  for (size_t i=0;i<plan.entries.size();++i) {
    const std::string name="c"+std::to_string(i);
    ZERO_CHECK(out.words(name,plan.entries[i].fields));
    ZERO_CHECK(out.buffers(name,plan.entries[i].whole));
  }
  return out.finish();
}

std::vector<StreamBuffer> host_buffers(const std::vector<HostBytes>& blocks) {
  std::vector<StreamBuffer> out;
  for (const auto& block:blocks) out.push_back({block.size(),block.span(),{}});
  return out;
}

std::vector<uint32_t> fields(uint32_t draft_position, bool end, std::span<const uint32_t> tokens) {
  std::vector<uint32_t> out{draft_position,uint32_t(end),uint32_t(tokens.size())};
  out.insert(out.end(),tokens.begin(),tokens.end());
  return out;
}
}

uint64_t StreamCheckpoint::bytes() const {
  uint64_t total=0;
  for (const auto& buffer:whole) total+=buffer.size;
  for (const auto& segment:segments)
    for (const auto& buffer:segment.rows) total+=buffer.size;
  return total;
}

Status write_checkpoints(const std::string& path, uint64_t identity,
                         std::span<const std::shared_ptr<const Checkpoint>> entries) {
  FilePlan plan;
  std::map<const Segment*,uint32_t> ids;
  for (const auto& entry:entries) {
    FileEntry file{fields(entry->draft_position,entry->end,entry->tokens),host_buffers(entry->whole)};
    for (const auto& segment:entry->segments) {
      if (ids.emplace(segment.get(),uint32_t(plan.segments.size())).second) {
        if (segment->device) return failure("device checkpoint needs a host snapshot before serialization");
        plan.segments.push_back({segment->from,segment->to,host_buffers(segment->rows)});
      }
      file.fields.push_back(ids.at(segment.get()));
    }
    plan.entries.push_back(std::move(file));
  }
  if (entries.size()==1) plan.index=entries.front()->tokens;
  return emit(path,identity,plan,{});
}

Status write_checkpoint_stream(const std::string& path, uint64_t identity, const StreamCheckpoint& entry,
                               std::span<uint8_t> staging) {
  if (staging.size()<8) return failure("a streamed checkpoint needs a staging buffer of at least 8 bytes");
  FilePlan plan{entry.segments,{{fields(entry.draft_position,entry.end,entry.tokens),entry.whole}},entry.tokens};
  for (uint32_t i=0;i<entry.segments.size();++i) plan.entries.front().fields.push_back(i);
  return emit(path,identity,plan,staging);
}
}
