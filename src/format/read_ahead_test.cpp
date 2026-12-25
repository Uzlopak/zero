// ReadAhead over a generated file: ranges at any offset, read in the background or on demand. Needs no GPU.
#include "format/read_ahead.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <filesystem>
#include <fstream>
#include <random>
#include <vector>

int main() {
  using namespace zero;
  std::mt19937 rng(3);
  std::vector<uint8_t> content((10u<<20)+123);
  for (auto& byte:content) byte=uint8_t(rng());
  const auto path=(std::filesystem::temp_directory_path()/"zero_read_ahead_test.bin").string();
  std::ofstream(path,std::ios::binary).write(reinterpret_cast<const char*>(content.data()),std::streamsize(content.size()));
  const int fd=test_value(open_read_only(path));
  auto reader=test_value(ReadAhead::create(fd,2));
  // Stands for the file's mapping: only its addresses count, so what comes back was read from the file.
  const std::vector<uint8_t> unread(content.size());
  auto tensors=test_value(TensorReader::open(path,unread));
  std::filesystem::remove(path);
  const auto holds=[&](FileRange range) {
    const auto got=reader.get(range);
    return got && got->size()==range.bytes &&
           std::equal(got->begin(),got->end(),content.begin()+std::ptrdiff_t(range.offset));
  };
  // Not asked for ahead: read on demand, at any offset, also up to the end of the file.
  test_require(holds({1,7}) && holds({4095,3u<<20}) && holds({content.size()-5,5}),"an on-demand read differs");
  const FileRange large{17,content.size()-17};
  test_require(holds(large),"a multi-piece on-demand read differs");
  test_ok(reader.ahead({large}));
  test_require(holds(large),"a multi-piece background read differs");
  test_require(!reader.get({content.size()-5,6}),"read past the end");
  test_require(!reader.get({content.size()+4096,1}),"read beyond the end");
  // Two sets ahead: both stay readable until a third replaces the older one.
  const std::vector<FileRange> first{{3,100},{5000,4u<<20},{9000,1}}, second{{6u<<20,2u<<20},{8191,2}};
  test_ok(reader.ahead(first));
  test_ok(reader.ahead(second));
  for (const auto& set:{first,second})
    for (const FileRange range:set) test_require(holds(range),"a range read ahead differs");
  for (int round=0;round<6;++round) {
    const std::vector<FileRange> next{{uint64_t(round)*1000+1,1u<<20},{7,9}};
    test_ok(reader.ahead(next));
    for (const FileRange range:next) test_require(holds(range),"a reused buffer differs");
  }
  test_require(!reader.ahead({{content.size(),1}}),"read ahead past the end");
  test_require(holds({0,16}),"unusable after a refused range");

  const std::span<const uint8_t> mapping(unread), file(content);
  const auto matches=[&](std::span<const uint8_t> tensor) {
    const auto got=read_tensor(&tensors,tensor);
    return got && got->size()==tensor.size() &&
           std::equal(got->begin(),got->end(),content.begin()+(tensor.data()-mapping.data()));
  };
  const auto one=mapping.subspan(5000,3u<<20), two=mapping.subspan(17,100);
  test_require(matches(two) && matches(one),"a tensor read on demand differs");
  const std::vector<std::span<const uint8_t>> both{one,two};
  test_ok(tensors.ahead(both));
  test_require(matches(one) && matches(two),"a tensor read ahead differs");
  test_require(!read_tensor(&tensors,file.first(4)),"a span outside the mapping was read");
  const std::vector<std::span<const uint8_t>> foreign{file.first(4)};
  test_require(!tensors.ahead(foreign),"read ahead outside the mapping");
  const auto held=test_value(read_tensor(nullptr,file.subspan(3,9)));
  test_require(held.data()==file.data()+3 && held.size()==9,"a tensor held in memory was not given back");
}
