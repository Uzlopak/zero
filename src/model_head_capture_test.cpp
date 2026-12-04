#include "model_head_capture.hpp"
#include "test_support.hpp"
#include <bit>
#include <filesystem>
#include <fstream>
#include <limits>
#include <unistd.h>

int main() {
  using namespace zero;
  char pattern[]="/tmp/zero-head-capture-XXXXXX";
  test_require(mkdtemp(pattern)!=nullptr,"head capture directory");
  struct Cleanup {std::string path;~Cleanup(){std::error_code e;std::filesystem::remove_all(path,e);}} cleanup{pattern};
  const std::string path=cleanup.path+"/row.bin";
  ModelHeadCapture row{200,17,0x1122334455667788ull,{0.f,-0.f,1.f/127.f},{-2.f,3.f}};
  test_ok(write_head_capture(path,row));
  const auto restored=test_value(read_head_capture(path));
  test_require(restored.context_begin==200 && restored.token==17 && restored.weight_identity==row.weight_identity,
      "head capture changed provenance");
  test_require(restored.input.size()==row.input.size() && restored.logits.size()==row.logits.size(),"head capture changed extents");
  for (size_t i=0;i<row.input.size();++i)
    test_require(std::bit_cast<uint32_t>(row.input[i])==std::bit_cast<uint32_t>(restored.input[i]),"head input bits changed");
  test_require(row.logits==restored.logits && !write_head_capture(path,row),"head logits changed or capture overwritten");
  for (uint32_t fault=0;fault<4;++fault) {
    auto invalid=row;
    if (!fault) invalid.input.clear();
    if (fault==1) invalid.logits.clear();
    if (fault==2) invalid.input[1]=std::numeric_limits<float>::quiet_NaN();
    if (fault==3) invalid.logits[1]=std::numeric_limits<float>::infinity();
    test_require(!write_head_capture(cleanup.path+"/invalid.bin",invalid),"invalid head capture written");
  }
  std::ifstream input(path,std::ios::binary);
  const std::string bytes((std::istreambuf_iterator<char>(input)),{});
  for (uint32_t fault=0;fault<4;++fault) {
    auto bad=bytes;
    if (!fault) bad[0]^=1;
    if (fault==1) bad.pop_back();
    if (fault==2) bad.push_back(0);
    if (fault==3) for (uint32_t i=8;i<12;++i) bad[i]=char(0xff);
    const auto name=cleanup.path+"/bad.bin";
    {std::ofstream out(name,std::ios::binary);out.write(bad.data(),std::streamsize(bad.size()));}
    test_require(!read_head_capture(name),"malformed head capture accepted");
  }
}
