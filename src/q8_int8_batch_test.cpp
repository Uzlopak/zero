#include "q8_int8_batch.hpp"
#include "model_moe_pack.hpp"
#include "q8_codec.hpp"
#include "test_support.hpp"
#include <array>
#include <cmath>
#include <iostream>

int main() {
  using namespace zero;
  auto ctx=test_value(VkDeviceContext::create(false));
  if (!ctx.xmx_int8_supported() || !ctx.xmx_anv_accumulator_layout()) return 77;
  constexpr uint32_t k=256,n=24,blocks=k/32,row_bytes=blocks*34;
  std::vector<uint8_t> raw(size_t(n)*row_bytes);
  for (uint32_t row=0;row<n;++row) for (uint32_t b=0;b<blocks;++b) {
    auto* p=raw.data()+(row*blocks+b)*34;
    p[1]=uint8_t(0x20+4*((row+b)%3));if (row%3==0) p[1]|=0x80;
    for (uint32_t j=0;j<32;++j) p[j+2]=uint8_t(int8_t(int((row*7+b*5+j*3)%255)-127));
  }
  std::vector<uint32_t> packed(raw.size()/4);
  pack_xmx_q8(raw,reinterpret_cast<uint8_t*>(packed.data()),n,k/64,1,false);
  const auto weights=test_value(kernel_upload<uint32_t>(ctx,packed));
  const auto original=test_value(pack_q8_rows(raw));
  const auto payload=test_value(kernel_upload<uint32_t>(ctx,original.payload));
  const auto scales=test_value(kernel_upload<uint32_t>(ctx,original.scales));
  const auto tiny=test_value(kernel_buffer(ctx,4));
  const auto parameters=test_value(kernel_upload<float>(ctx,std::array{2.f}));
  for (uint32_t rows:{4u,8u}) {
    std::vector<float> x(size_t(rows)*k),expected(size_t(rows)*n),decoded(k);
    for (uint32_t r=0;r<rows;++r) for (uint32_t j=0;j<k;++j)
      x[r*k+j]=std::ldexp(float(int((j*7+r*13)%41)-20)/127.f,int(r%3)-1);
    for (uint32_t col=0;col<n;++col) {
      test_ok(q8_decode_row(std::span(raw).subspan(size_t(col)*row_bytes,row_bytes),decoded));
      for (uint32_t r=0;r<rows;++r) {
        double sum=0;for (uint32_t j=0;j<k;++j) sum+=double(decoded[j])*x[r*k+j];
        expected[r*n+col]=float(2*std::tanh(sum/2));
      }
    }
    const auto input=test_value(upload_q8_int8_batch(ctx,x,rows,k));
    const auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,rows,0u,0u}));
    for (uint32_t splits:{1u,4u,8u}) for (bool tiled:{false,true}) {
      const auto output=test_value(kernel_upload<float>(ctx,std::vector<float>(rows*n+16,1234.f)));
      auto batch=test_value(KernelBatch::create(ctx));
      test_ok(record_q8_int8_batch(batch,input,tiled?weights:payload,n,parameters,output,step,splits,128,
          tiled?nullptr:&scales));
      test_ok(batch.prepare());
      for (uint32_t active:{rows,2u,rows,1u,rows-1,0u,rows}) {
        std::fill_n(output.data<float>(),rows*n+16,1234.f);step.data<uint32_t>()[1]=active;
        test_ok(batch.run());
        for (uint32_t i=0;i<active*n;++i)
          test_require(std::isfinite(output.data<float>()[i]) &&
              std::abs(output.data<float>()[i]-expected[i])<=2e-5,"batched INT8 head differs from CPU dot");
        for (uint32_t i=active*n;i<rows*n+16;++i)
          test_require(output.data<float>()[i]==1234.f,"batch head wrote an inactive row or guard");
      }
      for (const auto& m:batch.measurements()) {
        std::cerr<<"rows="<<rows<<" splits="<<splits<<" grf="<<m.diagnostics.registers
            <<" spills="<<m.diagnostics.spills<<" fills="<<m.diagnostics.fills<<'\n';
        test_require(m.diagnostics.subgroup_size==8 && m.diagnostics.registers<=64 &&
            !m.diagnostics.spills && !m.diagnostics.fills,"batched INT8 resource contract failed");
      }
      auto bad=test_value(KernelBatch::create(ctx));
      test_require(!record_q8_int8_batch(bad,input,payload,n,parameters,output,step,splits,128,&tiny),
          "truncated batch scale buffer accepted");
      test_require(!record_q8_int8_batch(bad,input,tiny,n,parameters,output,step,splits) &&
          !record_q8_int8_batch(bad,input,weights,n,parameters,output,tiny,splits) &&
          !record_q8_int8_batch(bad,input,weights,n,parameters,output,step,3),"invalid batch buffers or split accepted");
    }
    test_require(!upload_q8_int8_batch(ctx,x,3,k) &&
        !upload_q8_int8_batch(ctx,std::span(x).first(x.size()-1),rows,k),"invalid activation batch accepted");
  }
  test_ok(ctx.validation_status());
}
