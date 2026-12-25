#include "core/test_support.hpp"
#include "qwen-image/dit_layout.hpp"

using namespace zero;
using namespace zero::qwen_image;

int main() {
  const auto text=test_value(dit_layout(3,{}));
  test_require(text.tokens()==3 && text.next==3 && text.visible==std::vector<uint32_t>{1,2,3},"text is causal");
  // One of text, a 2x4 latent in the place of two encoder rows, one of text.
  const DitImage image{1,2,4};
  const auto mixed=test_value(dit_layout(4,{&image,1}));
  test_require(mixed.tokens()==10 && mixed.next==6,"a picture advances the sequence by its longer side");
  test_require(mixed.visible==std::vector<uint32_t>{1,9,9,9,9,9,9,9,9,10},"a picture sees itself whole");
  test_require(mixed.source==std::vector<uint32_t>{0,0,1,2,3,4,5,6,7,3},"rows and picture tokens");
  test_require(mixed.positions[1]==std::array<float,3>{1,-1,-2} && mixed.positions[8]==std::array<float,3>{1,0,1} &&
               mixed.positions[9]==std::array<float,3>{5,5,5},"positions");
  const DitImage twice[]{{1,2,4},{2,2,2}};
  test_require(!dit_layout(4,twice),"pictures over each other are rejected");
  const DitImage odd{0,3,4}, past{3,2,4};
  test_require(!dit_layout(4,{&odd,1}) && !dit_layout(4,{&past,1}),"odd sides and pictures past the end are rejected");
}
