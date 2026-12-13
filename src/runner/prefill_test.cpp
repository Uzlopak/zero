// What a prompt graph refuses before it loads anything. No GPU and no model needed.
#include "runner/prefill.hpp"
#include "core/test_support.hpp"

int main() {
  using namespace zero;
  Qwen4Config config;
  config.layers=40;
  config.pool=4;
  const auto accepted=[&](uint32_t layers, uint32_t positions, uint32_t width) {
    return bool(Qwen4ZePrefill::check(config,layers,positions,width,nullptr));
  };
  for (const uint32_t width:Qwen4ZePrefill::widths) test_require(accepted(40,4096,width),"a chunk width was refused");
  test_require(accepted(1,4096,8),"a one-layer graph was refused");
  for (const uint32_t width:{0u,4u,12u,1032u,0x80000000u}) test_require(!accepted(40,4096,width),"a bad chunk width");
  test_require(!accepted(0,4096,8),"a graph of no layers was accepted");
  test_require(!accepted(41,4096,8),"more layers than the model has were accepted");
  test_require(!accepted(40,0,8),"a graph of no positions was accepted");
  return 0;
}
