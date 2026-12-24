#include "qwen-image/test_model.hpp"
#include "core/test_support.hpp"

using namespace zero;
using namespace zero::qwen_image;

int main() {
  const TestModel model;
  const auto weights=test_value(model.load());
  const DitConfig& c=weights.config;
  test_require(c.layers==1 && c.hidden==16 && c.heads==1 && c.head_dim==16 && c.ffn==4,"config from shapes");
  test_require(c.latent_channels==16 && c.context==16 && c.output_channels==16,"input and output widths");
  test_require(c.axes==std::array<uint32_t,3>{2,7*1,7*1},"axis split");
  test_require(weights.blocks[0].gate_up.rows==8 && weights.blocks[0].gate_up.columns==16,"matrix shape");

  auto missing=model;
  missing.tensors.erase(missing.tensors.begin());
  test_require(!missing.load(),"a missing tensor is rejected");
  auto shape=model;
  shape.tensors.back().shape={8};
  test_require(!shape.load(),"a bad shape is rejected");
  auto outside=model;
  outside.tensors.back().byte_offset=outside.file.size();
  test_require(!outside.load(),"a tensor outside the file is rejected");
  auto extra=model;
  extra.add("something.else",1,1);
  test_require(!extra.load(),"an unknown tensor is rejected");
  auto split=model;
  split.add("transformer_blocks.0.img_mlp.proj.weight",4,16);
  const auto rejected=split.load();
  test_require(!rejected && rejected.error().code==ErrorCode::unsupported,"a split MLP is unsupported");
}
