#include "model_moe_pack.hpp"
#include "nvfp4_codec.hpp"
#include "non_moe_gpu.hpp"
#include "test_support.hpp"
#include <bit>
#include <iostream>
#include <vector>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create());
  if (!ctx.xmx_moe_supported() || !ctx.xmx_anv_accumulator_layout()) return 77;
  constexpr uint32_t scales=256,columns=8,k=64,guard=16;
  std::vector<BlockNVFP4> raw(scales*columns);
  for (uint32_t scale=0;scale<scales;++scale) for (uint32_t column=0;column<columns;++column) {
    auto& block=raw[scale*columns+column];
    for (uint32_t group=0;group<4;++group) {
      block.scales[group]=uint8_t((scale+group*17)%scales);
      for (uint32_t byte=0;byte<8;++byte)
        block.qs[group*8+byte]=uint8_t(((column+byte)%16)|(((column+byte+8)%16)<<4));
    }
  }
  const std::span<const uint8_t> bytes(reinterpret_cast<const uint8_t*>(raw.data()),raw.size()*sizeof(BlockNVFP4));
  std::vector<uint8_t> packed(bytes.size());
  pack_xmx_nvfp4(bytes,packed.data(),columns,1,scales,false);
  auto weights=test_value(kernel_upload<uint8_t>(ctx,packed));
  std::vector<float> initial(scales*columns*k+guard,1234.0f);
  auto output=test_value(kernel_upload<float>(ctx,initial));
  auto batch=test_value(KernelBatch::create(ctx));
  test_ok(batch.add("M1 exact NVFP4 coefficients","xmx_decode_coefficients",{1,k,columns,scales,0,true,16},
      {scales,4,1},{{1,weights},{6,output,true}}));
  test_ok(batch.prepare());
  test_ok(batch.run());
  size_t differences=0;
  for (size_t block=0;block<raw.size();++block) for (uint32_t i=0;i<k;++i) {
    const float expected=nvfp4_value(raw[block],i);
    differences+=size_t(std::bit_cast<uint32_t>(output.data<float>()[block*k+i])!=
                       std::bit_cast<uint32_t>(expected));
  }
  std::cout<<"coefficient_values="<<raw.size()*k<<" differing="<<differences<<'\n';
  test_require(differences==0,"FP16 operand construction changed an NVFP4 coefficient or K16 scale");
  // A separate hardware path selects each K coefficient with a one-hot A
  // matrix. This tests DPAS itself, rather than a scalar FP16 conversion.
  auto dpas=test_value(KernelBatch::create(ctx));
  test_ok(dpas.add("M1 DPAS coefficient reconstruction","xmx_decode_coefficients",
      {1,k,columns,scales,1,true,8},{scales,4,1},{{1,weights},{6,output,true}}));
  test_ok(dpas.prepare());test_ok(dpas.run());
  size_t dpas_differences=0;
  for (size_t block=0;block<raw.size();++block) for (uint32_t i=0;i<k;++i)
    dpas_differences+=size_t(output.data<float>()[block*k+i]!=nvfp4_value(raw[block],i));
  std::cout<<"dpas_coefficient_values="<<raw.size()*k<<" differing="<<dpas_differences<<'\n';
  test_require(dpas_differences==0,"DPAS changed a coefficient after K16 scale reconstruction");
  for (size_t i=raw.size()*k;i<initial.size();++i)
    test_require(output.data<float>()[i]==1234,"coefficient probe wrote an output guard");
  test_ok(ctx.validation_status());
}
