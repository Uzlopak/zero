#include "model_moe_capture.hpp"
#include "test_support.hpp"
#include <array>
#include <bit>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <limits>
#include <unistd.h>

int main() {
  using namespace zero;
  char pattern[]="/tmp/zero-moe-capture-XXXXXX";
  test_require(mkdtemp(pattern)!=nullptr,"capture test directory");
  struct Cleanup {
    std::string path;
    ~Cleanup() {std::error_code ignored;std::filesystem::remove_all(path,ignored);}
  } cleanup{pattern};
  const std::string path=cleanup.path+"/row.bin";
  ModelMoeCapture capture{4,17,18,6,13,{0.f,-0.f,0.125f,-1.25f,0x1p-40f},{{3,0.75f},{1,0.25f}},
      0x1122334455667788ull};
  test_ok(write_moe_capture(path,capture));
  const auto restored=test_value(read_moe_capture(path));
  test_require(restored.experts==4 && restored.context_begin==17 && restored.logical_layer==18 &&
      restored.physical_layer==6 && restored.token==13 && restored.weight_identity==capture.weight_identity,
      "capture metadata or weight identity changed");
  test_require(restored.input.size()==capture.input.size() && restored.routes.size()==capture.routes.size(),
      "capture extent changed");
  for (size_t i=0;i<capture.input.size();++i)
    test_require(std::bit_cast<uint32_t>(capture.input[i])==std::bit_cast<uint32_t>(restored.input[i]),
        "capture did not preserve FP32 activation bits");
  for (size_t i=0;i<capture.routes.size();++i)
    test_require(restored.routes[i].expert==capture.routes[i].expert &&
        restored.routes[i].weight==capture.routes[i].weight,"captured routing order or weight changed");
  test_require(!write_moe_capture(path,capture),"capture overwrote an existing file");
  test_require(!read_moe_capture(cleanup.path+"/missing.bin"),"missing capture was accepted");
  for (uint32_t fault=0;fault<4;++fault) {
    auto invalid=capture;
    if (fault==0) invalid.input[2]=std::numeric_limits<float>::quiet_NaN();
    if (fault==1) invalid.routes[0].expert=4;
    if (fault==2) invalid.routes[1].expert=3;
    if (fault==3) invalid.routes[0].weight=INFINITY;
    test_require(!write_moe_capture(cleanup.path+"/invalid.bin",invalid),"invalid capture was written");
  }
  std::ifstream original(path,std::ios::binary);
  const std::string bytes((std::istreambuf_iterator<char>(original)),{});
  for (uint32_t fault=0;fault<4;++fault) {
    auto malformed=bytes;
    if (fault==0) malformed[0]^=1;
    if (fault==1) malformed.resize(malformed.size()-1);
    if (fault==2) malformed.push_back('\0');
    if (fault==3) for (size_t i=8;i<12;++i) malformed[i]=char(0xff); // oversized hidden dimension
    const auto bad=cleanup.path+"/bad-"+std::to_string(fault)+".bin";
    {std::ofstream output(bad,std::ios::binary);output.write(malformed.data(),std::streamsize(malformed.size()));}
    test_require(!read_moe_capture(bad),"malformed capture was accepted");
  }
}
