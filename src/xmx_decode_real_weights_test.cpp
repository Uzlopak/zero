#include "xmx_decode_real_weights.hpp"
#include "model_weights.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <iostream>
#include <unistd.h>

int main() {
  using namespace zero;
  const char* setting=std::getenv("ZERO_MODEL");
  const std::string path=setting?setting:"/home/aras/models/Inkling-2-Mini-UD-Q4_K_XL.gguf";
  if (access(path.c_str(),R_OK)!=0) return 77;
  auto file=test_value(GgufFile::open(path));
  const auto real=test_value(xmx_decode_real_weights(file,0));
  test_require(real.experts==128 && real.raw.size()==382205952 && real.gate_scale.size()==128,
      "real layer fixture changed its 128-expert H2304/I1152 shape");
  const auto& tensors=file.tensors();
  const auto tensor=std::ranges::find(tensors,"blk.0.ffn_gate_up_exps.weight",&GgufTensor::name);
  test_require(tensor!=tensors.end() && real.raw.data()==file.data()+tensor->byte_offset,
      "fixture must borrow original GGUF bytes before the production repacker");
  const auto config=test_value(ModelConfig::create(file));
  test_require(real.parameters==std::array{config.situ_beta,config.situ_linear_beta,config.route_scale},
      "real fixture substituted synthetic nonlinear parameters");
  test_require(std::ranges::all_of(real.gate_scale,[](float s){return std::isfinite(s);}),
      "real expert scales are not finite");
  test_require(!xmx_decode_real_weights(file,23) && !xmx_decode_real_weights(file,UINT32_MAX),
      "Q8 or missing layer was accepted as an NVFP4 fixture");
  std::cout<<"real_fixture_layer=0 experts=128 bytes="<<real.raw.size()<<'\n';
}
