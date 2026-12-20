#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <format>
#include <iostream>
#include <random>
#include <vector>

namespace {
using namespace zero;
constexpr uint32_t hidden=2048, width=512, experts=8, layers=8;
constexpr size_t matrix=size_t(width)*(hidden/256)*136;
constexpr size_t layer_bytes=experts*matrix, all_bytes=layers*layer_bytes;
constexpr size_t output_bytes=layers*experts*width*2;

[[nodiscard]] Result<ZeBuffer> device(ZeContext& c, size_t n) {
  return ZeBuffer::create(c,n,ZeMemory::device_unfilled);
}
template<class T> [[nodiscard]] Result<ZeBuffer> upload(ZeContext& c, const std::vector<T>& v) {
  ZERO_ASSIGN(b,device(c,v.size()*sizeof(T)));
  ZERO_CHECK(c.copy(b.mapped(),v.data(),b.size()));
  return b;
}
[[nodiscard]] Result<ZeBuffer> weights(ZeContext& c,std::mt19937& rng, unsigned side) {
  std::vector<uint8_t> raw(all_bytes),packed(all_bytes);
  for (auto& b:raw) b=uint8_t(rng());
  // Each of the eight scale positions visits all 64 values in every 64 blocks.
  for (size_t block=0;block<raw.size()/136;++block) {
    auto* p=raw.data()+block*136;
    const _Float16 d=_Float16(0.0002f*float(1+rng()%3));
    std::memcpy(p,&d,2);
    uint16_t high=0;
    for (unsigned s=0;s<8;++s) {
      const unsigned scale=unsigned((block+7*s+side*17)%64);
      high|=uint16_t((scale>>4)<<(2*s));
      if (!(s&1)) p[4+s/2]=uint8_t(scale&15);
      else p[4+s/2]|=uint8_t((scale&15)<<4);
    }
    p[2]=uint8_t(high); p[3]=uint8_t(high>>8);
  }
  ZERO_CHECK(qwen4_ze_interleave_iq4xs(raw,size_t(layers)*experts*width,hidden,packed));
  return upload(c,packed);
}
struct Arm { Qwen4ZeKernel kernel; ZeBuffer out; ZeBatch batch; };
[[nodiscard]] Result<Arm> make_arm(ZeContext& c,const char* dir,const ZeBuffer& input,const ZeBuffer& gate,
                                    const ZeBuffer& up,const ZeBuffer& routes) {
  ZERO_ASSIGN(kernel,Qwen4ZeKernel::load(c,dir,"moe_iq4xs_row"));
  const auto& info=kernel.kernel.info();
  std::cerr << std::format("{} subgroup={} registers={} slm={} spill={} private={}\n",dir,
                           info.subgroup_size,info.registers,info.local_bytes,info.spill_bytes,info.private_bytes);
  if (info.subgroup_size!=8 || info.spill_bytes || info.private_bytes)
    return failure("IQ4 row requires SIMD8 without spills or private memory");
  ZERO_ASSIGN(out,device(c,output_bytes));
  ZERO_ASSIGN(batch,ZeBatch::create(c,layers));
  for (size_t i=0;i<layers;++i)
    ZERO_CHECK(batch.add("moe_iq4xs_row",kernel.kernel,{1,width/32,experts},{64,1,1},
                         {input,ZeArg(gate,i*layer_bytes),routes,ZeArg(up,i*layer_bytes),
                          ZeArg(out,i*experts*width*2)}));
  ZERO_CHECK(batch.prepare());
  return Arm{std::move(kernel),std::move(out),std::move(batch)};
}
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc!=3) return failure("usage: iq4xs_row_bench BASE_KERNEL_DIR CANDIDATE_KERNEL_DIR");
  ZERO_ASSIGN(ctx,ZeContext::create());
  std::mt19937 rng(61);
  ZERO_ASSIGN(gate,weights(*ctx,rng,0));
  ZERO_ASSIGN(up,weights(*ctx,rng,1));
  std::vector<uint32_t> ids{7,1,5,0,6,2,4,3};
  ZERO_ASSIGN(routes,upload(*ctx,ids));
  std::vector<float> x(hidden);
  for (auto& v:x) v=float(int(rng()%2001)-1000)/1000.f;
  ZERO_ASSIGN(source,upload(*ctx,x));
  ZERO_ASSIGN(input,device(*ctx,hidden*8*2));
  ZERO_ASSIGN(scratch,device(*ctx,hidden*4));
  ZERO_ASSIGN(pack,Qwen4ZeKernel::load(*ctx,argv[1],"f16_pack"));
  ZERO_ASSIGN(batch,ZeBatch::create(*ctx,1));
  ZERO_CHECK(ctx->fill_zero(input.mapped(),input.size()));
  ZERO_CHECK(batch.add("pack",pack.kernel,{hidden/256,1,1},{128,1,1},
                       {source,source,input,scratch,ZeArg::u32(0)}));
  ZERO_CHECK(batch.prepare()); ZERO_CHECK(batch.run());
  ZERO_ASSIGN(a,make_arm(*ctx,argv[1],input,gate,up,routes));
  ZERO_ASSIGN(b,make_arm(*ctx,argv[2],input,gate,up,routes));
  std::array<Arm*,2> arms{&a,&b};
  const size_t fixture_bytes=gate.size()+up.size()+routes.size()+source.size()+input.size()+scratch.size();
  std::cerr << std::format("device buffer payload bytes: shared_fixture={} baseline_arm={} candidate_arm={} total={}\n",
                           fixture_bytes,a.out.size(),b.out.size(),fixture_bytes+a.out.size()+b.out.size());
  std::cerr << "SLM bytes are per workgroup; private bytes and register counts are per thread. "
               "Device payload excludes kernel modules, runtime allocations, and host fixture storage.\n";
  std::vector<uint16_t> reference(output_bytes/2),actual(reference.size());
  const auto valid = [](const std::vector<uint16_t>& data) -> Status {
    if (std::all_of(data.begin(),data.end(),[](uint16_t v){return (v&0x7fff)==0;}))
      return failure("output is all zero",ErrorCode::validation);
    for (auto v:data) if ((v&0x7c00)==0x7c00) return failure("non-finite output",ErrorCode::validation);
    return {};
  };
  for (unsigned j=0;j<2;++j) {
    std::fill(actual.begin(),actual.end(),j ? uint16_t(0x7e02) : uint16_t(0x7e01));
    ZERO_CHECK(ctx->copy(arms[j]->out.mapped(),actual.data(),output_bytes));
    ZERO_CHECK(arms[j]->batch.run());
    ZERO_CHECK(ctx->copy(actual.data(),arms[j]->out.mapped(),output_bytes));
    ZERO_CHECK(valid(actual));
    if (!j) std::memcpy(reference.data(),actual.data(),output_bytes);
    else if (actual!=reference) return failure("candidate output differs from baseline",ErrorCode::validation);
  }
  // Four alternating rounds warm both arms; remaining CSV samples are per-dispatch GPU microseconds.
  std::cout << "phase,rep,order,arm,layer,gpu_us\n";
  for (unsigned rep=0;rep<24;++rep) for (unsigned side=0;side<2;++side) {
    const unsigned j=rep%2 ? 1-side : side;
    ZERO_CHECK(arms[j]->batch.run(true));
    ZERO_ASSIGN(t,arms[j]->batch.timings());
    if (t.dispatch_ms.size()!=layers) return failure("unexpected timing count",ErrorCode::validation);
    for (unsigned layer=0;layer<layers;++layer)
      std::cout << std::format("{},{},{},{},{},{:.6f}\n",rep<4?"warmup":"sample",rep,side,
                               j?"candidate":"baseline",layer,t.dispatch_ms[layer]*1000);
  }
  for (const auto* arm:arms) {
    ZERO_CHECK(ctx->copy(actual.data(),arm->out.mapped(),output_bytes));
    ZERO_CHECK(valid(actual));
    if (actual!=reference) return failure("output changed after repeated execution",ErrorCode::validation);
  }
  return {};
}
} // namespace
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) std::cerr << "iq4xs_row_bench: " << status.error().message << '\n';
  return status?0:1;
}
