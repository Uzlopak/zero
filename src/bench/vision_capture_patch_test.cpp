#include "bench/vision_capture_patch.hpp"
#include "core/test_support.hpp"
#include <array>

int main() {
  using namespace zero;
  using namespace zero::vl;
  std::array<float, 256*3> planar{};
  std::array<uint8_t, 256*3> rgb{};
  for (size_t c=0;c<3;++c) for (size_t x=0;x<256;++x) {
    const uint8_t value=uint8_t((x+c*43)%256);
    planar[c*256+x]=(float(value)/255.0f-0.5f)/0.5f;
  }
  test_ok(reconstruct_mtmd_rgb(planar,256,1,rgb));
  for (size_t x=0;x<256;++x) for (size_t c=0;c<3;++c)
    test_require(rgb[x*3+c] == uint8_t((x+c*43)%256), "all byte values round-trip from mtmd input");
  for (size_t c=0;c<3;++c) for (size_t x=0;x<256;++x) {
    const uint8_t value=uint8_t((x+c*43)%256);
    planar[c*256+x]=(float(value)*(1.0f/255.0f)-0.5f)/0.5f;
  }
  NormalizationMatches matches;
  test_ok(reconstruct_mtmd_rgb(planar,256,1,rgb,&matches));
  test_require(matches.multiplication==planar.size(), "classify reciprocal-multiply normalization bits");
  test_require(!reconstruct_mtmd_rgb(planar,0,1,rgb), "reject zero dimensions");
  test_require(!reconstruct_mtmd_rgb(std::span(planar).first(planar.size()-1),256,1,rgb), "reject short input");
  test_require(!reconstruct_mtmd_rgb(planar,256,1,std::span(rgb).first(rgb.size()-1)), "reject short output");
  planar[17] = 0.123456f;
  test_require(!reconstruct_mtmd_rgb(planar,256,1,rgb), "reject values not produced by byte normalization");
}
