#include "core/test_support.hpp"
#include "qwen-image/text_image.hpp"

using namespace zero;
using namespace zero::qwen_image;

int main() {
  using Rows=std::vector<std::array<uint32_t,3>>;
  test_require(test_value(text_positions(2,{}))==Rows{{0,0,0},{1,1,1}},"text counts on every axis");
  // Two of text, 2x3 picture, one of text, 1x1 picture, one of text.
  std::vector<TextImage> images(2);
  images[0].start=2; images[0].height=2; images[0].width=3;
  images[1].start=9; images[1].height=1; images[1].width=1;
  test_require(test_value(text_positions(11,images))==Rows{{0,0,0},{1,1,1},{2,2,2},{2,2,3},{2,2,4},{2,3,2},{2,3,3},{2,3,4},
      {5,5,5},{6,6,6},{7,7,7}},"a picture spans its rows and columns, the text goes on past its longer side");
  test_require(!text_positions(9,images),"a picture past the end is rejected");
  images[1].start=7;
  test_require(!text_positions(11,images),"pictures over each other are rejected");
  test_require(mrope_axis(0)==0 && mrope_axis(1)==1 && mrope_axis(59)==2 && mrope_axis(60)==0 && mrope_axis(61)==0,"axes");
  images.resize(1);
  images[0].rows.resize(6*4); images[0].deep.assign(1,std::vector<float>(6*4));
  test_require(bool(check_images(images,4,1)),"matching rows");
  test_require(!check_images(images,4,0),"more additions than layers are rejected");
  images[0].deep[0].pop_back();
  test_require(!check_images(images,4,1),"a short addition is rejected");
}
