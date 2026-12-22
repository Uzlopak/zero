// Reading checkpoint files; checkpoint_stream.cpp writes them and describes the sections.
#include "runner/checkpoint_sections.hpp"
#include "runner/checkpoints.hpp"

#include <algorithm>
#include <cstring>
#include <map>

namespace zero {
Status read_checkpoints(const std::string& path, uint64_t identity, CheckpointStore& store, CheckpointValid valid,
                        const void* context) {
  ZERO_ASSIGN(found,Qwen4StateReader::open(path,identity));
  if (!found) return {};
  Sections sections{*found,{}};
  for (const auto& one:found->sections())
    if (!sections.named.emplace(one.name,&one).second) return {};
  const auto stored=sections.named.find("checksum");
  if (stored==sections.named.end() || stored->second->size!=8) return {};
  uint64_t expected=0;
  ZERO_CHECK(found->read(*stored->second,0,{reinterpret_cast<uint8_t*>(&expected),8}));
  Checksum checksum;
  checksum.word(identity);
  std::vector<std::shared_ptr<Segment>> segments;
  for (size_t i=0;sections.named.contains("s"+std::to_string(i));++i) {
    const std::string name="s"+std::to_string(i);
    ZERO_ASSIGN(range,sections.words(name));
    if (range.size()!=2 || range[0]>range[1]) return {};
    auto segment=std::make_shared<Segment>();
    segment->from=range[0];
    segment->to=range[1];
    ZERO_ASSIGN(rows,sections.numbered(name,store.memory()));
    checksum.word(range[0]);
    checksum.word(range[1]);
    checksum.buffers(rows);
    segment->rows=std::move(rows);
    segments.push_back(std::move(segment));
  }
  std::vector<std::shared_ptr<const Checkpoint>> entries;
  for (size_t i=0;sections.named.contains("c"+std::to_string(i));++i) {
    const std::string name="c"+std::to_string(i);
    ZERO_ASSIGN(fields,sections.words(name));
    if (fields.size()<3 || fields[2]>fields.size()-3) return {};
    auto entry=std::make_shared<Checkpoint>();
    entry->draft_position=fields[0];
    entry->end=fields[1]!=0;
    entry->tokens.assign(fields.begin()+3,fields.begin()+3+fields[2]);
    for (size_t at=3+size_t(fields[2]);at<fields.size();++at) {
      if (fields[at]>=segments.size()) return {};
      entry->segments.push_back(segments[fields[at]]);
    }
    ZERO_ASSIGN(whole,sections.numbered(name,store.memory()));
    for (const auto field:fields) checksum.word(field);
    checksum.buffers(whole);
    entry->whole=std::move(whole);
    entries.push_back(std::move(entry));
  }
  if (expected!=checksum.value || (entries.size()==1 && entries.front()->tokens!=found->tokens())) return {};
  for (auto& entry:entries)
    if (!valid || valid(*entry,context)) store.add(std::move(entry));
  return {};
}
}
