#include "speculation/synthetic.hpp"
#include "core/test_support.hpp"
#include "runner/kernel.hpp"
#include <algorithm>
#include <cmath>
#include <numeric>

using namespace zero;
namespace {
// Reference the integer mixer independently of the acceptance kernel.
uint32_t draw(uint32_t position,uint64_t seed) {
  uint32_t x=position+uint32_t(seed)*0x9e3779b9u;
  x^=x>>16; x*=0x7feb352du;
  x^=x>>15; x*=0x846ca68bu;
  x^=x>>16;
  return (x^(uint32_t(seed>>32)*0x85ebca6bu))>>8;
}
void check(ZeContext& ctx,const std::string& path,std::span<const double> rates,uint64_t seed) {
  constexpr uint32_t rows=103;
  auto output=test_value(synthetic_table(ctx,path,rates,seed,rows));
  test_require(output.size()==size_t(rows)*8,"one byte per offer count per row");
  for (uint32_t row=0;row<rows;++row) {
    const double u=double(draw(row,seed))/16777216.0;
    for (uint32_t offered=0;offered<=7;++offered) {
      size_t prefix=0;
      while (prefix<rates.size() && prefix<offered && u<rates[prefix]) ++prefix;
      test_require(output.data<uint8_t>()[row*8+offered]==prefix,"invalid synthetic prefix or offer cap");
    }
  }
}
}
int main(int argc,char** argv) {
  test_require(argc==2,"usage: synthetic_test KERNEL_DIR");
  test_require(!synthetic_probabilities(0,1.0,{}) && !synthetic_probabilities(8,3.0,{}) &&
    !synthetic_probabilities(3,4.1,{}) && !synthetic_probabilities(3,0.0,{}) &&
    !synthetic_probabilities(2,{}, "0.5,0.6") && !synthetic_probabilities(2,{},"1") &&
    !synthetic_probabilities(2,{},"1,0,") && !synthetic_probabilities(2,{},"nan,0") &&
    !synthetic_probabilities(2,{},"1,-0.5") && !synthetic_probabilities(1,1.0,"0.1"),
    "invalid synthetic acceptance request");
  const auto rates=test_value(synthetic_probabilities(7,3.66,{}));
  test_require(std::abs(std::accumulate(rates.begin(),rates.end(),1.)-3.66)<1e-12 &&
    std::abs(rates[2]-rates[0]*rates[1])<1e-12,"geometric target includes one target token");
  auto ctx=test_value(ZeContext::create());
  auto kernel=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"synthetic_accept"));
  const auto& info=kernel.kernel.info();
  test_require(info.subgroup_size==8 && info.registers==128 && !info.spill_bytes && !info.private_bytes,
    "synthetic acceptance requires SIMD8, 128 registers and no spills or scratch");
  check(*ctx,argv[1],rates,1234567);
  check(*ctx,argv[1],rates,uint64_t(1)<<32);
  check(*ctx,argv[1],test_value(synthetic_probabilities(7,{},"1,1,0.8,0.5,0.5,0,0")),UINT64_MAX);
  check(*ctx,argv[1],test_value(synthetic_probabilities(3,4.0,{})),0);
  check(*ctx,argv[1],test_value(synthetic_probabilities(1,1.0,{})),0);
}
