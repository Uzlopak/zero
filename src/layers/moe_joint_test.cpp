// Joint gate/up and SiLU must reproduce the retained FP32 projections and FP16 pack bit for bit.
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <array>
#include <cstring>

using namespace zero;
int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_moe_joint_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto load=[&](const char* name) { return test_value(Qwen4ZeKernel::load(*context,argv[1],name)); };
  const auto group=load("moe_group"), pack=load("moe_tile_f16"), product=load("moe_iq4xs_f16");
  const auto joint=load("moe_iq4xs_joint"), down=load("moe_q4k_f16");
  test_require(joint.kernel.info().subgroup_size==8,"joint kernel retains native SIMD8");
  test_require(joint.kernel.info().registers==128 && joint.kernel.info().spill_bytes==0,
      "joint kernel must retain 128 GRFs without spills");
  constexpr uint32_t experts=16, used=4, capacity=1032, hidden=2048, width=512, slots=capacity*used;
  const auto u=[](uint32_t value) { return ZeArg::u32(value); };
  const auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(*context,bytes,ZeMemory::device)); };
  const auto upload=[&]<class T>(const std::vector<T>& values) {
    auto buffer=device(values.size()*sizeof(T));
    test_ok(context->copy(buffer.mapped(),values.data(),buffer.size()));
    return buffer;
  };
  std::mt19937 rng(61);
  std::vector<uint32_t> routes(size_t(capacity)*2*used), ids(experts-1);
  for (uint32_t e=0;e<ids.size();++e) ids[e]=e+1;
  for (uint32_t t=0;t<capacity;++t) {
    std::ranges::shuffle(ids,rng);
    for (uint32_t s=0;s<used;++s) routes[t*2*used+s]=s?ids[s-1]:0;
  }
  const auto rb=upload(routes), xb=upload(qwen4_test_noise(rng,size_t(capacity)*hidden,1.f));
  const auto weights=[&](GgufType type, uint32_t rows, uint32_t columns) {
    const bool iq=type==GgufType::IQ4_XS;
    const auto raw=iq?qwen4_test_blocks(rng,size_t(experts)*rows*(columns/256),136,{0},0.0002f):
        qwen4_test_blocks(rng,size_t(experts)*rows*(columns/256),144,{0,2},0.0002f);
    // Both weight arguments must honor surface offsets, as views of the model's weight arena do.
    std::vector<uint8_t> interleaved(raw.size()+32);
    const auto body=std::span(interleaved).subspan(32);
    if (iq) test_ok(qwen4_ze_interleave_iq4xs(raw,size_t(experts)*rows,columns,body));
    else test_ok(qwen4_ze_interleave_q4k(raw,size_t(experts)*rows,columns,body));
    return upload(interleaved);
  };
  const auto gw=weights(GgufType::IQ4_XS,width,hidden), uw=weights(GgufType::IQ4_XS,width,hidden);
  const auto dw=weights(GgufType::Q4_K,hidden,width);
  const ZeArg gate_weights(gw,32), up_weights(uw,32), down_weights(dw,32);
  auto counts=device(experts*4), order=device(size_t(experts)*capacity*4), starts=device(experts*4);
  const size_t entries=size_t(slots)+8*experts;
  auto input=device(entries*hidden*2), gate=device(size_t(slots)*width*4), up=device(gate.size());
  auto expected=device(entries*width*2), got=device(expected.size());
  auto expected_down=device(size_t(slots)*hidden*4), got_down=device(expected_down.size());
  auto readback=test_value(ZeBuffer::create(*context,expected_down.size()));
  auto reference=test_value(ZeBuffer::create(*context,expected_down.size()));
  const auto same=[&](const char* label, const ZeBuffer& a, const ZeBuffer& b) {
    test_ok(context->copy(readback.mapped(),a.mapped(),a.size()));
    test_ok(context->copy(reference.mapped(),b.mapped(),b.size()));
    test_require(a.size()==b.size(),"comparison size differs");
    if (std::memcmp(readback.mapped(),reference.mapped(),a.size())!=0) {
      const auto* av=readback.data<uint16_t>();
      const auto* bv=reference.data<uint16_t>();
      size_t i=0;
      while (i<a.size()/2 && av[i]==bv[i]) ++i;
      test_require(i<a.size()/2,"byte comparison differed without a differing half");
      test_require(false,std::string(label)+" differs at half "+std::to_string(i)+
          ": got "+std::to_string(av[i])+", expected "+std::to_string(bv[i]));
    }
  };
  for (const uint32_t tokens:{0u,1u,7u,8u,9u,23u,24u,25u,31u,32u,33u,65u,129u,517u,1025u,0u}) {
    for (const auto* out:{&expected,&got,&expected_down,&got_down}) test_ok(context->fill_zero(out->mapped(),out->size()));
    auto batch=test_value(ZeBatch::create(*context,8));
    test_ok(batch.add("group",group.kernel,{1,1,1},{experts,1,1},
        {rb,counts,order,starts,u(tokens),u(used),u(capacity)}));
    const std::array<uint32_t,3> packing{experts,(capacity+7)/8,1}, products{(capacity+31)/32,width/128,experts};
    test_ok(batch.add("input pack",pack.kernel,packing,{64,1,1},
        {xb,xb,counts,order,starts,input,u(hidden),u(capacity),u(used),u(0)}));
    test_ok(batch.add("gate",product.kernel,products,{64,1,1},
        {input,gate_weights,counts,order,starts,gate,u(hidden),u(width),u(capacity)},false));
    test_ok(batch.add("up",product.kernel,products,{64,1,1},
        {input,up_weights,counts,order,starts,up,u(hidden),u(width),u(capacity)}));
    test_ok(batch.add("SiLU pack",pack.kernel,packing,{64,1,1},
        {gate,up,counts,order,starts,expected,u(width),u(capacity),u(1),u(1)}));
    // ABI: input, gate weights, counts, up weights, starts8, FP16 tiles, K, N, capacity.
    test_ok(batch.add("joint",joint.kernel,{(capacity+31)/32,width/64,experts},{64,1,1},
        {input,gate_weights,counts,up_weights,starts,got,u(hidden),u(width),u(capacity)}));
    for (const auto& pair:{std::pair{&expected,&expected_down},std::pair{&got,&got_down}})
      test_ok(batch.add("down",down.kernel,{(capacity+23)/24,hidden/128,experts},{64,1,1},
          {*pair.first,down_weights,counts,order,starts,*pair.second,u(width),u(hidden),u(capacity)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    const std::string label="joint FP16 tiles for "+std::to_string(tokens)+" tokens";
    same(label.c_str(),got,expected);
    same("joint down outputs",got_down,expected_down);
    for (size_t i=0;i<got_down.size()/4;++i)
      test_require(std::isfinite(readback.data<float>()[i]),"non-finite joint down output");
  }
}
