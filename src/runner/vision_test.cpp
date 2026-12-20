#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "reference/kv_nvfp4.hpp"
#include "ze/batch.hpp"

using namespace zero;
namespace {
// Compare the exact bytes with the independent CPU encoders applied to the
// FP32 vision graph. A partial block straddles the previous chunk at slot 5.
void packed_vision(ZeContext& ctx,const char* dir,Qwen4ZeKernel& prep,Qwen4ZeKernel& index) {
  auto packed=test_value(Qwen4ZeKernel::load(ctx,dir,"vision_attn_prep_nvfp4"));
  auto sparse=test_value(Qwen4ZeKernel::load(ctx,dir,"vision_qsa_keys_nvfp4"));
  for (auto k:{&packed,&sparse})
    test_require(!k->kernel.info().spill_bytes && k->kernel.info().registers==128,"packed vision kernel spilled");
  test_require(packed.kernel.info().subgroup_size==16 && sparse.kernel.info().subgroup_size==8,
               "unexpected packed vision subgroup");
  constexpr uint32_t first=5, n=7, heads=16, kv=2, d=256, iw=128, end=first+n;
  constexpr size_t bytes=qwen4_nvfp4_bytes(d);
  std::mt19937 rng(54);
  auto floats=[&](size_t size){return qwen4_test_upload(ctx,qwen4_test_noise(rng,size,2.f));};
  auto guarded=[&](size_t size){return qwen4_test_upload(ctx,std::vector<uint8_t>(size,0x55));};
  auto step=qwen4_test_upload(ctx,std::vector<uint32_t>{first,n,std::bit_cast<uint32_t>(1e-6f),std::bit_cast<uint32_t>(1e7f)});
  std::vector<uint32_t> coordinates;
  for (uint32_t t=0;t<end;++t) coordinates.insert(coordinates.end(),{t/2,t+27,1234-t,t});
  auto pos=qwen4_test_upload(ctx,coordinates);
  auto qg=floats(n*heads*d*2), k=floats(n*kv*d), v=floats(n*kv*d), qw=floats(d), kw=floats(d);
  auto q=floats(n*heads*d), q4=floats(n*heads*d), keys=floats(end*kv*d), values=floats(end*kv*d);
  auto keys4=guarded((end+1)*kv*bytes), values4=guarded((end+1)*kv*bytes);
  auto iq=floats(n*4*iw), ik=floats(n*iw), raw=floats(end*iw), pooled=floats(end/4*iw);
  auto iq4=floats(n*4*iw), raw4=floats(end*iw), pooled4=guarded((end/4+1)*iw);
  std::memcpy(iq4.mapped(),iq.mapped(),iq.size());
  std::memcpy(raw4.mapped(),raw.mapped(),raw.size());
  auto batch=test_value(ZeBatch::create(ctx,4));
  auto u=ZeArg::u32;
  for (bool nv:{false,true}) {
    test_ok(batch.add("prep",(nv?packed:prep).kernel,{heads+kv,n,1},{128,1,1},
        {qg,qw,kw,nv?q4:q,k,v,nv?keys4:keys,nv?values4:values,step,u(heads),u(kv),u(d),u(64),pos}));
    test_ok(batch.add("index",(nv?sparse:index).kernel,{n,1,1},{128,1,1},
        {nv?iq4:iq,ik,nv?raw4:raw,nv?pooled4:pooled,qw,kw,step,u(64),u(1),pos}));
  }
  test_ok(batch.prepare());
  test_ok(batch.run());
  test_require(!std::memcmp(q.mapped(),q4.mapped(),q.size()),"NVFP4 changed vision queries");
  const auto check=[&](ZeBuffer& full,ZeBuffer& compressed) {
    std::vector<uint8_t> expected(compressed.size(),0x55);
    std::array<float,d> row;
    for (size_t r=first*kv;r<end*kv;++r) {
      for (size_t i=0;i<d;++i) row[i]=qwen4_bf16(full.data<float>()[r*d+i]);
      test_ok(qwen4_nvfp4_store(row,{expected.data()+r*bytes,bytes}));
    }
    test_require(!std::memcmp(expected.data(),compressed.mapped(),expected.size()),"packed vision KV or guard bytes");
  };
  check(keys,keys4);
  check(values,values4);
  test_require(!std::memcmp(raw.mapped(),raw4.mapped(),raw.size()),"raw QSA key history changed");
  for (size_t i=0;i<pooled4.size();++i) {
    const auto expected=i>=iw && i<end/4*iw?qwen4_e4m3_encode(pooled.data<float>()[i]):0x55;
    test_require(pooled4.data<uint8_t>()[i]==expected,"pooled vision E4M3 key or guard byte");
  }
  for (size_t i=0;i<n*4*iw;++i) {
    const auto value=iq.data<float>()[i];
    test_require(iq4.data<float>()[i]==(first+i/(4*iw)>=7?qwen4_e4m3_round(value):value),"vision QSA query");
  }
}
}
int main(int argc,char** argv) {
  test_require(argc==2,"kernel directory required");
  auto ctx=test_value(ZeContext::create());
  auto overlay=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vision_embed"));
  auto prep=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vision_attn_prep"));
  auto index=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"vision_qsa_keys"));
  packed_vision(*ctx,argv[1],prep,index);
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
