// The first expert layer shares the Q8 projection's INT16 inputs. Check the
// byte permutation separately from the joint projection and its FP16 output.
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <array>
#include <cmath>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: qwen4_ze_moe_a16_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto load=[&](const char* name) { return test_value(Qwen4ZeKernel::load(*context,argv[1],name)); };
  const auto group=load("moe_group"), pack=load("q16_pack");
  const auto tile=load("moe_tile_a16"), joint=load("moe_iq4xs_a16");
  for (const auto* kernel:{&tile,&joint}) {
    const auto& info=kernel->kernel.info();
    test_require(info.subgroup_size==8 && info.registers==128 && !info.spill_bytes && !info.private_bytes,
        "INT16 experts require SIMD8 and 128 GRFs without scratch");
  }
  constexpr uint32_t experts=16, used=4, m=40, k=2048, n=128, blocks=k/32;
  constexpr size_t entries=m*used+8*experts;
  const auto u=[](uint32_t x) { return ZeArg::u32(x); };
  const auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(*context,bytes,ZeMemory::device)); };
  const auto upload=[&]<class T>(const std::vector<T>& values) {
    auto buffer=device(values.size()*sizeof(T));
    test_ok(context->copy(buffer.mapped(),values.data(),buffer.size()));
    return buffer;
  };
  std::mt19937 rng(61);
  // One expert crosses a 32-entry group boundary, others have partial tiles or no entries.
  std::vector<uint32_t> routes(m*2*used), ids(experts-2);
  std::array<std::vector<uint32_t>,experts> tokens;
  for (uint32_t e=0;e<ids.size();++e) ids[e]=e+1;
  for (uint32_t t=0;t<m;++t) {
    std::ranges::shuffle(ids,rng);
    for (uint32_t s=0;s<used;++s) {
      const auto expert=s?ids[s-1]:0u;
      routes[t*2*used+s]=expert;
      tokens[expert].push_back(t);
    }
  }
  auto x=qwen4_test_noise(rng,m*k,1.f);
  std::fill_n(x.begin(),k,0.f);
  const auto rb=upload(routes), xb=upload(x);
  const auto raw=[&]() { return qwen4_test_blocks(rng,experts*n*(k/256),136,{0},0.00002f); };
  const auto gate=raw(), up=raw();
  const auto weights=[&](const auto& data,unsigned offset) {
    std::vector<uint8_t> v(data.size()+offset);
    test_ok(qwen4_ze_interleave_iq4xs(data,experts*n,k,std::span(v).subspan(offset)));
    return upload(v);
  };
  const auto gw=weights(gate,32), uw=weights(up,96);
  const auto counts=device(experts*4), order=device(experts*m*4), starts=device(experts*4);
  const auto packed=device(m*blocks*17*4), input=device(entries*blocks*17*4), output=device(entries*n*2);
  const auto step=upload(std::vector<uint32_t>{0,m,0,0});
  test_ok(context->fill_zero(output.mapped(),output.size()));
  auto batch=test_value(ZeBatch::create(*context,4));
  test_ok(batch.add("group",group.kernel,{1,1,1},{experts,1,1},{rb,counts,order,starts,ZeArg(step,4),u(used),u(m)}));
  test_ok(batch.add("pack",pack.kernel,{qwen4_pack_groups(m,k),1,1},{128,1,1},{xb,xb,packed,step,u(m),u(k),u(5)}));
  test_ok(batch.add("tile",tile.kernel,{experts,m/8,1},{64,1,1},
      {packed,counts,order,starts,input,u(k),u(m),u(used)}));
  test_ok(batch.add("joint",joint.kernel,{(m+31)/32,n/64,experts},{64,1,1},
      {input,ZeArg(gw,32),counts,ZeArg(uw,96),starts,output,u(k),u(n),u(m)}));
  test_ok(batch.prepare());
  test_ok(batch.run());

  std::vector<uint32_t> source(packed.size()/4), tiles(input.size()/4);
  std::vector<_Float16> result(output.size()/2);
  test_ok(context->copy(source.data(),packed.mapped(),packed.size()));
  test_ok(context->copy(tiles.data(),input.mapped(),input.size()));
  test_ok(context->copy(result.data(),output.mapped(),output.size()));
  double err=0,norm=0;
  size_t first=0;
  for (uint32_t e=0;e<experts;++e) {
    const auto& list=tokens[e];
    const size_t padded=(list.size()+7)/8*8;
    for (size_t j=0;j<padded;++j) {
      const size_t token=list[std::min(j,list.size()-1)], start=first+j/8*8;
      const size_t base=start*blocks*17;
      for (size_t g=0;g<blocks;++g) {
        test_require(tiles[base+blocks*128+8*g+j%8]==source[g*m+token],"wrong expert scale");
        for (size_t plane:{0u,64u}) {
          const size_t from=m*blocks+(token/8*blocks+g)*128+plane+token%8*8;
          const size_t to=base+g*128+plane+j%8*8;
          for (size_t channel=0;channel<32;++channel) {
            const size_t byte=2*(channel%16)+channel/16;
            const auto v=(source[from+channel/4]>>(8*(channel%4)))&255u;
            test_require(((tiles[to+byte/4]>>(8*(byte%4)))&255u)==v,"wrong expert byte");
          }
        }
      }
      const auto project=[&](const auto& data) {
        return qwen4_test_mul(GgufType::IQ4_XS,std::span(data).subspan(e*n*(k/256)*136),
            std::span(x).subspan(token*k,k),n);
      };
      const auto g=project(gate), v=project(up);
      for (size_t h=0;h<n;++h) {
        const double want=g[h]/(1.+std::exp(-double(g[h])))*v[h];
        const size_t at=start*n+h/32*256+h%32/16*128+j%8*16+h%16;
        const double diff=double(result[at])-want;
        test_require(std::isfinite(diff) && (token || result[at]==0),"invalid expert output");
        err+=diff*diff;
        norm+=want*want;
      }
    }
    first+=padded;
  }
  test_require(norm>0 && std::sqrt(err/norm)<0.00028,"first expert layer lost activation precision");
  test_require(std::ranges::all_of(std::span(result).subspan(first*n),[](_Float16 value) { return value==0; }),
      "inactive expert tile was overwritten");
}
