#include "q8_head_stream.hpp"
#include "test_support.hpp"
#include <array>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create(false));
  for (uint32_t count:{1u,7u,32u,6157u}) for (uint32_t chunks:{4u,8u,16u,32u}) {
    std::vector<uint32_t> x(count);
    for (uint32_t i=0;i<count;++i) x[i]=(i*1664525u+1013904223u)^(i<<17);
    const uint32_t groups=((count+3)/4+128*chunks-1)/(128*chunks);
    std::vector<uint32_t> expected(groups*8,0);
    for (uint32_t i=0;i<count;++i) {
      const uint32_t vector=i/4;
      expected[(vector/(128*chunks))*8+((vector%(128*chunks))%128)/16]+=x[i];
    }
    const auto input=test_value(kernel_upload<uint32_t>(ctx,x));
    const auto output=test_value(kernel_upload<uint32_t>(ctx,std::vector<uint32_t>(groups*8+16,0xa5a5a5a5)));
    auto batch=test_value(KernelBatch::create(ctx));
    test_ok(record_q8_head_stream(batch,input,count,output,chunks));
    test_ok(batch.prepare());test_ok(batch.run());
    for (uint32_t i=0;i<groups*8;++i)
      test_require(output.data<uint32_t>()[i]==expected[i],"read stream differs from CPU checksum");
    for (uint32_t i=groups*8;i<groups*8+16;++i)
      test_require(output.data<uint32_t>()[i]==0xa5a5a5a5,"read stream wrote guard");
    for (const auto& m:batch.measurements())
      test_require(m.diagnostics.subgroup_size==16 && m.diagnostics.registers<=64 &&
          !m.diagnostics.spills && !m.diagnostics.fills,"read stream resource contract failed");
    auto bad=test_value(KernelBatch::create(ctx));
    test_require(!record_q8_head_stream(bad,input,0,output,chunks) &&
        !record_q8_head_stream(bad,input,count+1,output,chunks) &&
        !record_q8_head_stream(bad,input,count,output,3),"invalid stream extent/geometry accepted");
  }
  test_ok(ctx.validation_status());
}
