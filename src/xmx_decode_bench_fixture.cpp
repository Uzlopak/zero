#include "xmx_decode_bench_fixture.hpp"
#include "xmx_decode_weights.hpp"
#include "xmx_decode_replay.hpp"
#include "model_moe.hpp"
#include "model_moe_pack.hpp"
#include "specialization_ids.hpp"
#include <array>
#include <cmath>
namespace zero {
Result<std::unique_ptr<XmxBenchFixture>> XmxBenchFixture::create(VkDeviceContext& ctx,bool fallback,uint32_t k_splits,uint32_t workgroup,uint32_t output_tiles,uint32_t control_workgroup,bool global,bool route_pack,uint32_t experts,bool device_local,const XmxDecodeRealWeights* real,const ModelMoeCapture* capture) {
  constexpr uint32_t h=2304,n=1152,top=8;
  if (experts!=8 && experts!=128) return failure("benchmark expert bank must contain 8 or 128 experts");
  if (capture) {
    if (!real || fallback || route_pack || experts!=capture->experts)
      return failure("captured replay requires matching real weights without synthetic fallback or route logits");
    ZERO_CHECK(validate_xmx_decode_capture(*capture,*real,capture->physical_layer));
  }
  auto out=std::unique_ptr<XmxBenchFixture>(new XmxBenchFixture);
  auto& raw=out->raw;
  raw.resize(size_t(experts)*2*n*(h/64)*36);
  if (real) {
    if (real->experts!=experts || real->raw.size()!=raw.size() || real->gate_scale.size()!=experts)
      return failure("real weight fixture does not match the benchmark expert bank");
    std::ranges::copy(real->raw,raw.begin());
  } else for (size_t block=0;block<raw.size()/36;++block) {
    for (size_t g=0;g<4;++g) raw[block*36+g]=uint8_t(16+(block*3+g*7)%33);
    for (size_t i=0;i<32;++i) raw[block*36+4+i]=uint8_t(((block*3+i*5)&15)|(((block*7+i*3)&15)<<4));
  }
  out->host_input.resize(h);
  if (fallback) out->host_input[253]=std::ldexp(1.0f,-80);
  else for (uint32_t i=0;i<h;++i) out->host_input[i]=float(int((i*19)%61)-30)/127.0f;
  std::array<ModelMoeRoute,top> routes{};
  for (uint32_t i=0;i<top;++i) routes[i]={(i*(experts==128?17u:3u)+7)%experts,float(i+1)/36};
  if (capture) {
    out->host_input=capture->input;
    std::ranges::copy(capture->routes,routes.begin());
  }
  const std::array<float,8> scale_pattern{1,0.5f,1.25f,0.25f,0.75f,1.5f,0.125f,1};
  std::vector<float> scale(experts);
  for (uint32_t i=0;i<experts;++i) scale[i]=scale_pattern[i%8];
  if (real) std::ranges::copy(real->gate_scale,scale.begin());
  auto& b=out->buffers;
  b.reserve(16);
  ZERO_ASSIGN(x,kernel_upload<float>(ctx,out->host_input));b.push_back(std::move(x));
  ZERO_ASSIGN(w,upload_xmx_decode_weights(ctx,raw,experts,device_local));b.push_back(std::move(w));
  const auto parameters=real?real->parameters:std::array{0.7f,1.25f,1.0f};
  ZERO_ASSIGN(p,kernel_upload<float>(ctx,parameters));b.push_back(std::move(p));
  ZERO_ASSIGN(r,kernel_upload<ModelMoeRoute>(ctx,routes));b.push_back(std::move(r));
  ZERO_ASSIGN(s,kernel_upload<float>(ctx,scale));b.push_back(std::move(s));
  ZERO_ASSIGN(step,kernel_upload<uint32_t>(ctx,std::array{0u,1u,0u,0u}));b.push_back(std::move(step));
  ZERO_ASSIGN(planes,kernel_buffer(ctx,3*h*sizeof(uint16_t)));b.push_back(std::move(planes));
  ZERO_ASSIGN(flag,Buffer::create(ctx,4*sizeof(uint32_t),
      VK_BUFFER_USAGE_STORAGE_BUFFER_BIT|VK_BUFFER_USAGE_INDIRECT_BUFFER_BIT));b.push_back(std::move(flag));
  const std::vector<float> canary(size_t(top)*n+16,1234.0f);
  for (uint32_t arm=0;arm<2;++arm) {
    ZERO_ASSIGN(y,kernel_upload<float>(ctx,canary));b.push_back(std::move(y));
  }
  if (global) {
    ZERO_ASSIGN(partials,kernel_buffer(ctx,size_t(k_splits)*top*n*2u*sizeof(float)));
    b.push_back(std::move(partials));
  }
  ZERO_ASSIGN(control,KernelBatch::create(ctx));out->control.emplace(std::move(control));
  ZERO_ASSIGN(candidate,KernelBatch::create(ctx));out->candidate.emplace(std::move(candidate));
  if (route_pack) {
    if (global) return failure("route-pack comparison requires local reduction");
    std::vector<float> logits(128,-100.f),bias(128,0.f);
    for (uint32_t slot=0;slot<8;++slot) logits[routes[slot].expert]=-float(slot)/8.f;
    ZERO_ASSIGN(l,kernel_upload<float>(ctx,logits));b.push_back(std::move(l));
    ZERO_ASSIGN(bias_buffer,kernel_upload<float>(ctx,bias));b.push_back(std::move(bias_buffer));
    ZERO_ASSIGN(error,kernel_upload<uint32_t>(ctx,std::array{0u}));b.push_back(std::move(error));
    const PipelineSpec route_spec{1,h,n,128,0};
    // Both arms include top-8 selection over the same fixed logits. Only the
    // candidate fuses packing; the unchanged router projection is outside both.
    ZERO_CHECK(out->control->add("M1 route control","inkling_route_top8",route_spec,{1,1,1},
        {{0,b[12]},{1,b[11]},{7,b[10]},{8,b[2]},{9,b[3],true},{10,b[5]}}));
    ZERO_CHECK(out->candidate->add("M1 route and activation pack","inkling_route_top8_pack",route_spec,{1,1,1},
        {{0,b[12]},{1,b[11]},{6,b[0]},{7,b[10]},{8,b[2]},{9,b[3],true},{10,b[5]},
         {11,b[6],true},{12,b[7],true}}));
  }
  if (control_workgroup)
    ZERO_CHECK(record_xmx_decode_candidate(*out->control,experts,
        {b[0],b[1],b[2],b[3],b[4],b[5],b[6],b[7],b[8]},k_splits,false,control_workgroup));
  else ZERO_CHECK(out->control->add("M1 vector control","inkling_moe_gate_decode",
      {1,h,n,experts,INKLING_MOE_PACKED,true,16},{n/8,top,1},
      {{0,b[0]},{1,b[1]},{6,b[8],true},{8,b[2]},{9,b[3]},{10,b[4]}}));
  if (global)
    ZERO_CHECK(record_xmx_decode_global(*out->candidate,experts,
        {b[0],b[1],b[2],b[3],b[4],b[5],b[6],b[7],b[9]},b[10],k_splits,workgroup));
  else ZERO_CHECK(record_xmx_decode_candidate(*out->candidate,experts,
      {b[0],b[1],b[2],b[3],b[4],b[5],b[6],b[7],b[9]},k_splits,route_pack,workgroup,output_tiles,route_pack));
  ZERO_CHECK(out->control->prepare());ZERO_CHECK(out->candidate->prepare());
  return out;
}
}
