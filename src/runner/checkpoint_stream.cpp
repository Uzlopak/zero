// Checkpoints as sections of a state file: "s<i>" a segment's range and "s<i>.<j>" its rows, then "c<i>" a
// checkpoint's fields (u32 words) and "c<i>.<j>" its whole buffers, then "checksum". Host buffers and
// streamed buffers go through the same writer, so both make the same file.
#include "runner/checkpoint_stream.hpp"
#include "model/state_file.hpp"
#include "runner/checkpoint_checksum.hpp"
#include "runner/checkpoints.hpp"

#include <algorithm>
#include <map>

namespace zero {
namespace {
constexpr size_t piece=16u<<20;

struct FileEntry {
  std::vector<uint32_t> fields;  // draft position, end, token count, tokens, segment ids
  std::vector<StreamBuffer> whole;
};
struct FilePlan {
  std::vector<StreamSegment> segments;
  std::vector<FileEntry> entries;
  std::span<const uint32_t> index;  // the tokens of a single-entry file, for lookups by header
};

class Emitter {
 public:
  Emitter(Qwen4StateWriter& writer, std::span<uint8_t> staging):writer_(writer),staging_(staging) {}
  [[nodiscard]] Status words(const std::string& name, std::span<const uint32_t> values) {
    for (const auto value:values) checksum.word(value);
    return raw(name,{reinterpret_cast<const uint8_t*>(values.data()),values.size_bytes()});
  }
  [[nodiscard]] Status buffers(const std::string& name, std::span<const StreamBuffer> list) {
    checksum.word(list.size());
    for (size_t j=0;j<list.size();++j) ZERO_CHECK(buffer(name+"."+std::to_string(j),list[j]));
    return {};
  }
  [[nodiscard]] Status finish() {
    ZERO_CHECK(raw("checksum",{reinterpret_cast<const uint8_t*>(&checksum.value),8}));
    return writer_.finish();
  }
  Checksum checksum;

 private:
  [[nodiscard]] Status raw(const std::string& name, std::span<const uint8_t> bytes) {
    ZERO_CHECK(writer_.begin(name,bytes.size()));
    for (size_t done=0;done<bytes.size();done+=piece)
      ZERO_CHECK(writer_.append(bytes.subspan(done,std::min(piece,bytes.size()-done))));
    return {};
  }
  // Pieces are multiples of 8 bytes except the last, so the checksum matches Checksum::bytes() of the whole.
  [[nodiscard]] Status buffer(const std::string& name, const StreamBuffer& source) {
    checksum.word(source.size);
    ZERO_CHECK(writer_.begin(name,source.size));
    const size_t step=source.fill?staging_.size()&~size_t(7):piece;
    if (source.size && !step) return failure("a streamed checkpoint needs a staging buffer of at least 8 bytes");
    if (!source.fill && source.host.size()!=source.size) return failure("checkpoint buffer size mismatch",ErrorCode::internal);
    for (size_t done=0;done<source.size;done+=step) {
      const size_t count=std::min(step,source.size-done);
      std::span<const uint8_t> bytes=source.fill?staging_.first(count):source.host.subspan(done,count);
      if (source.fill) ZERO_CHECK(source.fill(done,staging_.first(count)));
      checksum.feed(bytes);
      ZERO_CHECK(writer_.append(bytes));
    }
    return {};
  }
  Qwen4StateWriter& writer_;
  std::span<uint8_t> staging_;
};

[[nodiscard]] Status emit(const std::string& path, uint64_t identity, const FilePlan& plan, std::span<uint8_t> staging) {
  uint32_t sections=1;
  for (const auto& segment:plan.segments) sections+=1+uint32_t(segment.rows.size());
  for (const auto& entry:plan.entries) sections+=1+uint32_t(entry.whole.size());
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
