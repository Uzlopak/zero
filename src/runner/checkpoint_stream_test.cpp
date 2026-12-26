#include "runner/checkpoint_stream.hpp"
#include "runner/checkpoints.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iterator>

namespace {
using namespace zero;
namespace fs=std::filesystem;
constexpr size_t mib=1u<<20;

HostBytes filled(size_t count, uint8_t seed) {
  auto out=test_value(HostBytes::create(count));
  for (size_t i=0;i<count;++i) out.data()[i]=uint8_t(seed+i*7+(i>>12));
  return out;
}

std::shared_ptr<const Checkpoint> host_entry() {
  auto first=std::make_shared<Segment>(), second=std::make_shared<Segment>();
  first->to=6;
  first->rows.push_back(filled(40*mib+12,1));  // three 16 MiB pieces, the last one ragged
  first->rows.push_back(filled(5,2));
  second->from=5;
  second->to=9;
  second->rows.push_back(filled(3*mib,3));
  auto entry=std::make_shared<Checkpoint>();
  entry->tokens={1,2,3,4,5,6,7,8,9};
  entry->segments={first,second};
  entry->whole.push_back(filled(17*mib+3,4));
  entry->whole.push_back(filled(8,5));
  entry->draft_position=8;
  entry->end=true;
  return entry;
}

// Rows come through fill, as device rows would; whole buffers stay host spans. `fail_at` breaks one copy.
StreamCheckpoint streamed(const Checkpoint& entry, size_t* calls, size_t largest_allowed, size_t fail_at=SIZE_MAX) {
  StreamCheckpoint out{entry.tokens,entry.draft_position,entry.end,{},{}};
  for (const auto& segment:entry.segments) {
    StreamSegment part{segment->from,segment->to,{}};
    for (const auto& rows:segment->rows) {
      const auto source=rows.span();
      part.rows.push_back({source.size(),{},[=](size_t offset,std::span<uint8_t> chunk)->Status {
        if (chunk.size()>largest_allowed || offset+chunk.size()>source.size()) return failure("copy outside the buffer");
        if ((*calls)++==fail_at) return failure("injected copy failure");
        std::memcpy(chunk.data(),source.data()+offset,chunk.size());
        return {};
      }});
    }
    out.segments.push_back(std::move(part));
  }
  for (const auto& buffer:entry.whole) out.whole.push_back({buffer.size(),buffer.span(),{}});
  return out;
}

std::vector<char> contents(const std::string& path) {
  std::ifstream in(path,std::ios::binary);
  return {std::istreambuf_iterator<char>(in),{}};
}

void same_file_and_failures() {
  const auto directory=fs::temp_directory_path()/"zero_checkpoint_stream_test";
  fs::remove_all(directory);
  fs::create_directories(directory);
  const auto plain=(directory/"plain").string(), stream=(directory/"stream").string();
  const auto entry=host_entry();
  test_ok(write_checkpoints(plain,42,{&entry,1}));
  auto staging=test_value(HostBytes::create(16*mib));
  size_t calls=0;
  const auto source=streamed(*entry,&calls,16*mib);
  test_require(source.bytes()==entry->bytes(),"the same payload size");
  std::ofstream(stream+".tmp.Ab12Cd")<<"left by a killed process";
  test_ok(write_checkpoint_stream(stream,42,source,staging.span()));
  test_require(!fs::exists(stream+".tmp.Ab12Cd"),"a killed writer's temporary file was kept");
  test_require(calls==5 && contents(plain)==contents(stream),"a streamed file is the same file, 16 MiB at a time");
  CheckpointStore back({4,size_t(1)<<30});
  test_ok(read_checkpoints(stream,42,back));
  test_require(back.entries().size()==1 && back.entries().front()->tokens==entry->tokens &&
               back.entries().front()->draft_position==8 && back.entries().front()->end,"read back");
  const auto& rows=back.entries().front()->segments.front()->rows.front();
  test_require(std::ranges::equal(rows.span(),entry->segments.front()->rows.front().span()),"rows read back exactly");
  // A failed copy at the first, a middle or the last piece leaves no file.
  for (const size_t at:{size_t(0),size_t(1),size_t(4)}) {
    const auto broken=(directory/("broken"+std::to_string(at))).string();
    size_t count=0;
    test_require(!write_checkpoint_stream(broken,42,streamed(*entry,&count,16*mib,at),staging.span()) &&
                 !fs::exists(broken),"a failed copy leaves no file");
  }
  test_require(!write_checkpoint_stream(stream+"2",42,source,{}),"a stream needs a staging buffer");
  // A restore reads and verifies the whole file before any state changes: damage in the first, a middle or the
  // last piece, or a cut, restores nothing.
  const auto size=fs::file_size(stream);
  for (const size_t at:{size_t(mib),size/2,size-20}) {
    const auto damaged=(directory/("damaged"+std::to_string(at))).string();
    fs::copy_file(stream,damaged);
    std::fstream file(damaged,std::ios::in|std::ios::out|std::ios::binary);
    file.seekg(std::streamoff(at));
    const char old=char(file.get());
    file.seekp(std::streamoff(at));
    file.put(char(old^0x5a));
    file.close();
    CheckpointStore none({4,size_t(1)<<30});
    test_ok(read_checkpoints(damaged,42,none));
    test_require(none.entries().empty(),"a damaged piece restores nothing");
  }
  const auto cut=(directory/"cut").string();
  fs::copy_file(stream,cut);
  fs::resize_file(cut,size-16*mib);
  CheckpointStore none({4,size_t(1)<<30});
  test_ok(read_checkpoints(cut,42,none));
  test_require(none.entries().empty(),"a cut file restores nothing");
  fs::remove_all(directory);
}
}

int main() {
  same_file_and_failures();
  return 0;
}
