#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"kernel directory required");
  auto ctx=test_value(ZeContext::create());
  auto overlay=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vision_embed"));
  auto prep=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vision_attn_prep"));
  auto index=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vision_qsa_keys"));
  for (auto k:{&overlay,&prep,&index})
    test_require(!k->kernel.info().spill_bytes && k->kernel.info().registers==128,"vision kernel spilled");
  test_require(overlay.kernel.info().subgroup_size==8 && prep.kernel.info().subgroup_size==16 &&
      index.kernel.info().subgroup_size==8,"unexpected logical vision subgroup");
  constexpr uint32_t d=256;
  auto step=qwen4_test_upload(*ctx,std::vector<uint32_t>{1,2,std::bit_cast<uint32_t>(1e-6f),std::bit_cast<uint32_t>(10000.f)});
  auto pos=qwen4_test_upload(*ctx,std::vector<uint32_t>{0,0,0,0, 1,3,5,2, 6,6,6,0});
  auto out=qwen4_test_upload(*ctx,std::vector<float>(8*d,-2.f));
  std::vector<float> rows(2*d);
  for(size_t i=0;i<rows.size();++i) rows[i]=float(i);
  auto images=qwen4_test_upload(*ctx,rows);
  auto qg=qwen4_test_upload(*ctx,std::vector<float>(4*d,1.f));
  auto q=qwen4_test_upload(*ctx,std::vector<float>(2*d));
  auto keys=qwen4_test_upload(*ctx,std::vector<float>(3*d,-1.f));
  auto values=qwen4_test_upload(*ctx,std::vector<float>(3*d,-1.f));
  auto b=test_value(ZeBatch::create(*ctx,2));
  auto u=ZeArg::u32;
  test_ok(b.add("overlay",overlay.kernel,{2,2,1},{128,1,1},{out,images,pos,step,u(d),u(4)}));
  test_ok(b.add("prep",prep.kernel,{2,2,1},{128,1,1},
      {qg,qg,qg,q,qg,qg,keys,values,step,u(1),u(1),u(d),u(64),pos}));
  test_ok(b.prepare());
  test_ok(b.run());
  for(uint32_t i=0;i<8*d;++i)
    test_require(out.data<float>()[i]==(i<4*d?rows[d+i%d]:-2.f),"overlay must preserve all text rows");
  for(uint32_t i=0;i<32;++i) {
    const float angle=float(i%3==1?3:i%3==2?5:1)*std::pow(10000.f,-float(i)/32);
    const float expected=std::cos(angle)-std::sin(angle);
    test_require(std::abs(q.data<float>()[i]-expected)<5e-5f && std::abs(keys.data<float>()[d+i]-expected)<5e-5f &&
        keys.data<float>()[i]==-1.f,"rotary coordinates must be independent of KV offsets");
  }
  // Complete the second four-token block. Its pooled key and its last query use different axes.
  auto range=qwen4_test_upload(*ctx,std::vector<uint32_t>{4,4,std::bit_cast<uint32_t>(1e-6f),std::bit_cast<uint32_t>(10000.f)});
  std::vector<uint32_t> coordinates(8*4);
  for(uint32_t i=0;i<3;++i) {
    coordinates[16+i]=i+2;
    coordinates[28+i]=i+7;
  }
  auto map=qwen4_test_upload(*ctx,coordinates);
  auto iq=qwen4_test_upload(*ctx,std::vector<float>(4*4*128,1.f));
  auto raw=qwen4_test_upload(*ctx,std::vector<float>(8*128,-1.f));
  auto pooled=qwen4_test_upload(*ctx,std::vector<float>(2*128,-1.f));
  auto batch=test_value(ZeBatch::create(*ctx,1));
  test_ok(batch.add("index",index.kernel,{4,1,1},{128,1,1},{iq,qg,raw,pooled,qg,qg,range,u(64),u(1),map}));
  test_ok(batch.prepare());
  test_ok(batch.run());
  for(uint32_t i=0;i<32;++i) {
    const auto rotated=[&](uint32_t start) {
      const float angle=float(start+i%3)*std::pow(10000.f,-float(i)/32);
      return (std::cos(angle)-std::sin(angle))/std::sqrt(1.f+1e-6f);
    };
    test_require(pooled.data<float>()[i]==-1.f && std::abs(pooled.data<float>()[128+i]-rotated(2))<5e-5f &&
        std::abs(iq.data<float>()[12*128+i]-rotated(7))<5e-5f,"QSA must rotate at block start and query slot");
  }
}
