#include "runner/disk_cache_format.hpp"
#include "runner/checkpoint_sections.hpp"

namespace zero {
namespace {
// A segment's words in a state: id, checksum (two words each), from, to.
constexpr size_t ref_words=6;

[[nodiscard]] Result<std::optional<Sections>> open_sections(std::optional<Qwen4StateReader>& reader) {
  if (!reader) return std::optional<Sections>{};
  Sections sections{*reader,{}};
  for (const auto& one:reader->sections())
    if (!sections.named.emplace(one.name,&one).second) return std::optional<Sections>{};
  return std::optional<Sections>{std::move(sections)};
}
[[nodiscard]] Result<uint64_t> stored_checksum(Sections& sections) {
  uint64_t value=0;
  const auto found=sections.named.find("checksum");
  if (found!=sections.named.end() && found->second->size==8)
    ZERO_CHECK(sections.reader.read(*found->second,0,{reinterpret_cast<uint8_t*>(&value),8}));
  return value;
}
std::vector<SegmentRef> refs_of(std::span<const uint32_t> words) {
  std::vector<SegmentRef> out;
  for (size_t at=0;at+ref_words<=words.size();at+=ref_words)
    out.push_back({words[at]|uint64_t(words[at+1])<<32,words[at+2]|uint64_t(words[at+3])<<32,words[at+4],words[at+5]});
  return out;
}
}

Result<uint64_t> write_segment_file(const std::string& path, uint64_t identity, const StreamSegment& segment,
                                    std::span<uint8_t> staging) {
  ZERO_ASSIGN(writer,Qwen4StateWriter::create(path,identity,{},uint32_t(2+segment.rows.size())));
  Emitter out(writer,staging);
  out.checksum.word(identity);
  const uint32_t range[2]{segment.from,segment.to};
  ZERO_CHECK(out.words("range",range));
  ZERO_CHECK(out.buffers("r",segment.rows));
  ZERO_CHECK(out.finish());
  return out.checksum.value;
}

Status write_state_file(const std::string& path, uint64_t identity, const StreamCheckpoint& entry,
                        std::span<const SegmentRef> segments, std::span<uint8_t> staging) {
  std::vector<uint32_t> refs;
  for (const auto& ref:segments)
    refs.insert(refs.end(),{uint32_t(ref.id),uint32_t(ref.id>>32),uint32_t(ref.checksum),uint32_t(ref.checksum>>32),
                            ref.from,ref.to});
  ZERO_ASSIGN(writer,Qwen4StateWriter::create(path,identity,entry.tokens,uint32_t(3+entry.whole.size())));
  Emitter out(writer,staging);
  out.checksum.word(identity);
  for (const auto token:entry.tokens) out.checksum.word(token);
  const uint32_t fields[2]{entry.draft_position,uint32_t(entry.end)};
  ZERO_CHECK(out.words("refs",refs));
  ZERO_CHECK(out.words("fields",fields));
  ZERO_CHECK(out.buffers("w",entry.whole));
  return out.finish();
}

Result<std::optional<StateIndex>> read_state_index(const std::string& path, uint64_t identity) {
  ZERO_ASSIGN(reader,Qwen4StateReader::open(path,identity));
  ZERO_ASSIGN(sections,open_sections(reader));
  if (!sections || !sections->named.contains("refs") || !sections->named.contains("checksum"))
    return std::optional<StateIndex>{};
  ZERO_ASSIGN(words,sections->words("refs"));
  if (words.empty() || words.size()%ref_words) return std::optional<StateIndex>{};
  return std::optional<StateIndex>{StateIndex{reader->tokens(),refs_of(words)}};
}

Result<std::shared_ptr<Checkpoint>> read_state_file(const std::string& path, uint64_t identity, const HostAlloc& memory) {
  ZERO_ASSIGN(reader,Qwen4StateReader::open(path,identity));
  ZERO_ASSIGN(sections,open_sections(reader));
  if (!sections) return std::shared_ptr<Checkpoint>{};
  ZERO_ASSIGN(refs,sections->words("refs"));
  ZERO_ASSIGN(fields,sections->words("fields"));
  if (refs.empty() || fields.size()!=2) return std::shared_ptr<Checkpoint>{};
  auto entry=std::make_shared<Checkpoint>();
  entry->tokens=reader->tokens();
  entry->draft_position=fields[0];
  entry->end=fields[1]!=0;
  ZERO_ASSIGN(whole,sections->numbered("w",memory));
  Checksum checksum;
  checksum.word(identity);
  for (const auto token:entry->tokens) checksum.word(token);
  for (const auto word:refs) checksum.word(word);
  for (const auto field:fields) checksum.word(field);
  checksum.buffers(whole);
  entry->whole=std::move(whole);
  ZERO_ASSIGN(expected,stored_checksum(*sections));
  return expected==checksum.value?entry:std::shared_ptr<Checkpoint>{};
}

Result<std::shared_ptr<Segment>> read_segment_file(const std::string& path, uint64_t identity, const SegmentRef& ref,
                                                   const HostAlloc& memory) {
  ZERO_ASSIGN(reader,Qwen4StateReader::open(path,identity));
  ZERO_ASSIGN(sections,open_sections(reader));
  if (!sections) return std::shared_ptr<Segment>{};
  ZERO_ASSIGN(range,sections->words("range"));
  if (range.size()!=2 || range[0]!=ref.from || range[1]!=ref.to) return std::shared_ptr<Segment>{};
  ZERO_ASSIGN(expected,stored_checksum(*sections));
  if (expected!=ref.checksum) return std::shared_ptr<Segment>{};
  auto segment=std::make_shared<Segment>();
  segment->from=range[0];
  segment->to=range[1];
  ZERO_ASSIGN(rows,sections->numbered("r",memory));
  Checksum checksum;
  checksum.word(identity);
  checksum.word(range[0]);
  checksum.word(range[1]);
  checksum.buffers(rows);
  segment->rows=std::move(rows);
  return expected==checksum.value?segment:std::shared_ptr<Segment>{};
}
}
