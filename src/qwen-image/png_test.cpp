#include "qwen-image/png.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <array>

using namespace zero;
using namespace zero::qwen_image;

int main() {
  std::vector<uint8_t> pixels(200*100*4);
  for (size_t i=0;i<pixels.size();++i) pixels[i]=static_cast<uint8_t>(i*7);
  const auto png=test_value(encode_png(200,100,pixels));
  const std::array<uint8_t,8> signature{0x89,'P','N','G','\r','\n',0x1a,'\n'};
  test_require(std::equal(signature.begin(),signature.end(),png.begin()),"signature");
  const std::array<uint8_t,12> end{0,0,0,0,'I','E','N','D',0xae,0x42,0x60,0x82};
  test_require(std::equal(end.begin(),end.end(),png.end()-12),"IEND and its CRC");
  // 80100 filtered bytes need two stored blocks of five header bytes each; IHDR is 25, IDAT framing 12.
  test_require(png.size()==8+25+12+2+2*5+80100+4+12,"stored blocks");
  test_require(!encode_png(2,2,std::span(pixels).first(15)),"a short buffer is rejected");
  test_require(!encode_png(0,1,{}),"an empty image is rejected");
}
