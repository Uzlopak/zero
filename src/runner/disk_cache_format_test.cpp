#include "runner/disk_cache_format.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <filesystem>
#include <fstream>

using namespace zero;
namespace fs=std::filesystem;

namespace {
HostBytes filled(size_t count, uint8_t seed) {
  auto out=test_value(HostBytes::create(count));
  for (size_t i=0;i<count;++i) out.data()[i]=uint8_t(seed+i*7);
  return out;
}
void damage(const std::string& path) {
  std::fstream file(path,std::ios::in|std::ios::out|std::ios::binary);
  file.seekp(-12,std::ios::end);
  file.put('\x5a');
}
}

int main() {
  const auto root=fs::temp_directory_path()/"zero_disk_cache_format_test";
  fs::remove_all(root);
  fs::create_directories(root);
  const auto state=(root/"state").string(), rows=(root/"rows").string();
  auto staging=test_value(HostBytes::create(4096));
  const auto first=filled(9000,1), second=filled(5,2), recurrent=filled(1234,3);

  const StreamSegment segment{4,9,{{first.size(),first.span(),{}},{second.size(),second.span(),{}}}};
  SegmentRef ref{77,0,4,9};
  ref.checksum=test_value(write_segment_file(rows,42,segment,staging.span()));
  StreamCheckpoint entry{{1,2,3,4,5,6,7,8,9},8,true,{},{{recurrent.size(),recurrent.span(),{}}}};
  const SegmentRef refs[]{{5,6,0,5},ref};
  test_ok(write_state_file(state,42,entry,refs,staging.span()));

  const auto index=test_value(read_state_index(state,42));
  test_require(index && index->tokens==entry.tokens && index->segments.size()==2 && index->segments[1].id==77 &&
               index->segments[1].checksum==ref.checksum && index->segments[1].from==4 && index->segments[1].to==9,
               "the index names the segments");
  test_require(!test_value(read_state_index(state,43)) && !test_value(read_state_index(rows,42)),
               "another identity and a segment file are not states");

  const auto saved=test_value(read_state_file(state,42,{}));
  test_require(saved && saved->tokens==entry.tokens && saved->draft_position==8 && saved->end && saved->segments.empty() &&
               std::ranges::equal(saved->whole.at(0).span(),recurrent.span()),"state read back");
  const auto back=test_value(read_segment_file(rows,42,ref,{}));
  test_require(back && back->from==4 && back->to==9 && back->rows.size()==2 &&
               std::ranges::equal(back->rows[0].span(),first.span()) &&
               std::ranges::equal(back->rows[1].span(),second.span()),"segment read back");
  auto other=ref;
  other.checksum^=1;
  test_require(!test_value(read_segment_file(rows,42,other,{})),"a segment must be the one the state named");

  damage(rows);
  test_require(!test_value(read_segment_file(rows,42,ref,{})),"damaged segment");
  damage(state);
  test_require(!test_value(read_state_file(state,42,{})),"damaged state");
  fs::remove_all(root);
}
