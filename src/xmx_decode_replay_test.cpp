#include "xmx_decode_replay.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <limits>

int main() {
  using namespace zero;
  std::array<uint8_t,3> raw{97,98,99};
  std::array<float,128> scales{};
  scales.fill(1.f);
  XmxDecodeRealWeights weights{128,raw,scales,{0.7f,1.25f,8.f}};
  const auto identity=xmx_decode_weight_identity(weights);
  test_require(identity!=0,"replay identity must distinguish weights from an unbound capture");
  test_require(identity==0xbc2e579fcb0ce775ull,"replay identity byte order or FNV-1a definition changed");
  ModelMoeCapture capture{128,200,18,6,123,std::vector<float>(2304,0.125f),{},identity};
  for (uint32_t i=0;i<8;++i) capture.routes.push_back({i*17,0.125f});
  test_ok(validate_xmx_decode_capture(capture,weights,6));
  for (uint32_t fault=0;fault<9;++fault) {
    auto invalid=capture;
    if (fault==0) invalid.weight_identity=0;
    if (fault==1) invalid.weight_identity^=1;
    if (fault==2) invalid.physical_layer=0;
    if (fault==3) invalid.experts=8;
    if (fault==4) invalid.input.pop_back();
    if (fault==5) invalid.input[0]=std::numeric_limits<float>::quiet_NaN();
    if (fault==6) invalid.routes[0].expert=128;
    if (fault==7) invalid.routes[0].expert=invalid.routes[1].expert;
    if (fault==8) invalid.routes[0].weight=std::numeric_limits<float>::infinity();
    test_require(!validate_xmx_decode_capture(invalid,weights,6),"invalid captured row reached replay");
  }
  auto short_routes=capture;short_routes.routes.pop_back();
  test_require(!validate_xmx_decode_capture(short_routes,weights,6),"partial Top8 routing reached replay");
  raw[1]^=1;
  test_require(xmx_decode_weight_identity(weights)!=identity &&
      !validate_xmx_decode_capture(capture,weights,6),"replay ignored changed original weights");
  raw[1]^=1;
  scales[7]=0.5f;
  test_require(xmx_decode_weight_identity(weights)!=identity,"replay ignored changed outer scales");
  scales[7]=1.f;
  weights.parameters[0]=0.8f;
  test_require(xmx_decode_weight_identity(weights)!=identity,"replay ignored changed SiTU parameters");
}
