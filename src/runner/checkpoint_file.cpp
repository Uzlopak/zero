// Reading checkpoint files; checkpoint_stream.cpp writes them and describes the sections.
#include "model/state_file.hpp"
#include "runner/checkpoint_checksum.hpp"
#include "runner/checkpoints.hpp"

#include <algorithm>
#include <cstring>
#include <map>

namespace zero {
namespace {
constexpr size_t piece=16u<<20;

// The file's sections by name.
struct Sections {
  Qwen4StateReader& reader;
  std::map<std::string,const Qwen4StateSection*> named;
  [[nodiscard]] Result<std::vector<uint32_t>> words(const std::string& name) {
    const auto found=named.find(name);
    if (found==named.end() || found->second->size%4 || found->second->size>(128u<<20)) return std::vector<uint32_t>{};
    std::vector<uint32_t> out(size_t(found->second->size/4));
    ZERO_CHECK(reader.read(*found->second,0,{reinterpret_cast<uint8_t*>(out.data()),out.size()*4}));
    return out;
  }
  // "name.0", "name.1", ... as long as they go, in one allocation.
  [[nodiscard]] Result<std::vector<HostBytes>> numbered(const std::string& name, const HostAlloc& memory) {
    std::vector<const Qwen4StateSection*> found;
    std::vector<size_t> sizes;
    for (size_t j=0;named.contains(name+"."+std::to_string(j));++j) {
      found.push_back(named.at(name+"."+std::to_string(j)));
      sizes.push_back(size_t(found.back()->size));
    }
    ZERO_ASSIGN(out,host_block(sizes,memory));
    for (size_t j=0;j<out.size();++j)
      for (size_t done=0;done<out[j].size();done+=piece)
        ZERO_CHECK(reader.read(*found[j],done,out[j].span().subspan(done,std::min(piece,out[j].size()-done))));
    return out;
  }
};
}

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
