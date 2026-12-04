#include "q8_head_weights.hpp"
#include "model_runner_test_fixture.hpp"
#include "test_support.hpp"
#include <algorithm>

int main() {
  using namespace zero;
  using namespace model_runner_test;
  const auto file=open_fixture();
  const auto head=test_value(q8_head_weights(file));
  test_require(head.k==hidden && head.n==vocab && head.visible==unpadded_vocab && head.softcap==logit_cap && head.identity,
      "Q8 head view lost shape, visible vocabulary, softcap or identity");
  const auto raw=std::ranges::find(file.tensors(),"output.weight",&GgufTensor::name);
  test_require(raw!=file.tensors().end() && head.raw.data()==file.data()+raw->byte_offset &&
      head.raw.size()==size_t(hidden)*vocab/32*34,"Q8 head view changed original block bytes");
  test_require(!q8_head_weights(open_fixture(context,top,false,true)),"BF16 head accepted by Q8-only experiment");
}
