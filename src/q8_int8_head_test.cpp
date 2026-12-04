#include "q8_int8_head.hpp"
#include "q8_codec.hpp"
#include "model_moe_pack.hpp"
#include "test_support.hpp"
#include <array>
#include <cmath>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create(false));
  if (!ctx.xmx_int8_supported() || !ctx.xmx_anv_accumulator_layout()) return 77;
  constexpr uint32_t k=768,n=24,guard=16,blocks=k/32,row_bytes=blocks*34;
  std::vector<uint8_t> raw(size_t(n)*row_bytes);
  for (uint32_t row=0;row<n;++row) for (uint32_t block=0;block<blocks;++block) {
    auto* p=raw.data()+(row*blocks+block)*34;
    p[1]=uint8_t(0x20+4*((row+block)%3));
    if (row%3==0) p[1]|=0x80;
    for (uint32_t j=0;j<32;++j) p[2+j]=uint8_t(int8_t(int((row*7+block*5+j*3)%255)-127));
  }
  const auto packed=test_value(pack_q8_rows(raw));
  const auto payload=test_value(kernel_upload<uint32_t>(ctx,packed.payload));
  const auto scales=test_value(kernel_upload<uint32_t>(ctx,packed.scales));
  const ModelMatrix weights{&payload,&scales,k,n,GgufType::Q8_0};
  std::vector<uint32_t> tiled(raw.size()/4);
  pack_xmx_q8(raw,reinterpret_cast<uint8_t*>(tiled.data()),n,k/64,1,false);
  const auto tiled_weights=test_value(kernel_upload<uint32_t>(ctx,tiled));
  const auto truncated=test_value(kernel_upload<uint32_t>(ctx,std::span(tiled).first(tiled.size()-1)));
  std::vector<float> input(k);
  for (uint32_t j=0;j<k;++j) input[j]=float(int((j*7)%41)-20)/127.f;
  const auto split=test_value(upload_q8_int8_input(ctx,input));
  const auto parameters=test_value(kernel_upload<float>(ctx,std::array{2.f}));
  for (const auto [count,workgroup]:std::array<std::array<uint32_t,2>,11>{{
      {1,128},{2,128},{4,128},{8,128},{16,128},{8,256},{16,256},{32,256},{64,512},
      {12,96},{24,192}}}) for (bool use_tiles:{false,true}) for (uint32_t planes:{3u,4u}) {
    const auto output=test_value(kernel_upload<float>(ctx,std::vector<float>(n+guard,1234.f)));
    auto batch=test_value(KernelBatch::create(ctx));
    test_ok(record_q8_int8_head(batch,split,weights,parameters,output,count,workgroup,
        use_tiles?&tiled_weights:nullptr,planes));
    test_ok(batch.prepare());test_ok(batch.run());
    std::vector<float> decoded(k);
    for (uint32_t row=0;row<n;++row) {
      test_ok(q8_decode_row(std::span(raw).subspan(size_t(row)*row_bytes,row_bytes),decoded));
      double expected=0;
      for (uint32_t j=0;j<k;++j) expected+=double(decoded[j])*input[j];
      expected=2*std::tanh(expected/2);
      test_require(std::isfinite(output.data<float>()[row]) && std::abs(output.data<float>()[row]-expected)<=2e-5,
          "native Q8 INT8 head exceeds independent reference bound");
    }
    for (uint32_t row=n;row<n+guard;++row) test_require(output.data<float>()[row]==1234.f,"INT8 head overwrote output guard");
    for (const auto& m:batch.measurements())
      test_require(m.diagnostics.subgroup_size==8 && m.diagnostics.registers<=64 &&
          !m.diagnostics.spills && !m.diagnostics.fills,"INT8 head exceeded register/spill/subgroup contract");
    auto invalid=test_value(KernelBatch::create(ctx));
    test_require(!record_q8_int8_head(invalid,split,weights,parameters,output,count,workgroup,nullptr,2),
        "unqualified activation precision accepted");
    test_require(!record_q8_int8_head(invalid,split,weights,parameters,output,count,workgroup,&truncated),
        "truncated tiled Q8 weights accepted");
    test_require(!record_q8_int8_head(invalid,split,weights,parameters,output,3),"invalid K partition accepted");
    test_require(!record_q8_int8_head(invalid,split,weights,parameters,output,16,64) &&
        !record_q8_int8_head(invalid,split,weights,parameters,output,8,40) &&
        !record_q8_int8_head(invalid,split,weights,parameters,output,12,128),"incomplete/invalid workgroup accepted");
  }
  test_ok(ctx.validation_status());
}
