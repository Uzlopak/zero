// The matrix-engine products on FP16 activations (grouped experts, batched Q5_K) against the CPU, which rounds the activations
// the same way, so only float accumulation order differs.
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <vector>

namespace {
using namespace zero;
float half_of(float v) { return float(_Float16(v)); }
// y[id] = W[expert of id] a(id) for every routed slot id below `slots`.
std::vector<float> reference(GgufType type, std::span<const uint8_t> weights, std::span<const uint32_t> routes,
    std::span<const float> x, uint32_t slots, uint32_t used, uint32_t k, uint32_t n, bool per_token, size_t size) {
  const size_t row_bytes=test_value(gguf_row_bytes(type,k));
  std::vector<float> row(k), want(size,0.f);
  for (uint32_t id=0;id<slots;++id) {
    const float* a=x.data()+size_t(per_token?id/used:id)*k;
    const size_t expert=routes[(id/used)*2*used+id%used];
    for (uint32_t r=0;r<n;++r) {
      test_ok(gguf_decode_row(type,weights.subspan((expert*n+r)*row_bytes,row_bytes),row));
      double sum=0;
      for (uint32_t i=0;i<k;++i) sum+=double(half_of(a[i]))*row[i];
      want[size_t(id)*n+r]=float(sum);
    }
  }
  return want;
}
}
// y = W x on the CPU, W as BF16 bits, in the summation order of the BF16 prompt projection.
static std::vector<float> bf16_chains(const std::vector<uint16_t>& w, const std::vector<float>& x, uint32_t m, uint32_t k, uint32_t n) {
  std::vector<float> y(size_t(m)*n);
  for (uint32_t t=0;t<m;++t)
    for (uint32_t row=0;row<n;++row) {
      float lane[16]={};
      for (uint32_t i=0;i<k;++i)
        lane[i%16]=std::fma(std::bit_cast<float>(uint32_t(w[size_t(row)*k+i])<<16),x[size_t(t)*k+i],lane[i%16]);
      for (uint32_t step=8;step;step/=2)
        for (uint32_t l=0;l<step;++l) lane[l]+=lane[l+step];
      y[size_t(t)*n+row]=lane[0];
    }
  return y;
}

namespace {
// Tokens of the batched projections and the router: a full group of 64 and a partly filled one.
constexpr uint32_t m=70;
// What the parts share; the noise is one sequence over them.
struct Test {
  ZeContext& context;
  const std::string directory;
  std::mt19937 rng{31};
  Qwen4ZeKernel load(const char* name) const { return test_value(Qwen4ZeKernel::load(context,directory,name)); }
};

// Grouped experts: IQ4_XS gate and up, then Q4_K down, over the same lists.
void grouped_experts(Test& test, const char* baseline_directory) {
  ZeContext& context=test.context;
  auto& rng=test.rng;
  const auto tile=test.load("moe_tile_f16"), group=test.load("moe_group"), product=test.load("moe_iq4xs_f16"),
      down=test.load("moe_q4k_f16");
  test_require(!product.kernel.info().spill_bytes && !product.kernel.info().private_bytes,
               "grouped IQ4_XS must not spill or use scratch");
  test_require(product.kernel.info().registers==128 && product.kernel.info().subgroup_size==8,
      "grouped IQ4_XS retains its 128-GRF SIMD8 occupancy");
  constexpr uint32_t experts=16, used=4, capacity=520, tokens=517, k=2048, n=256, slots=capacity*used;
  std::vector<uint32_t> routes(size_t(capacity)*2*used,0);
  for (uint32_t t=0;t<capacity;++t) {
    std::vector<uint32_t> ids(experts-1);
    for (uint32_t e=0;e<ids.size();++e) ids[e]=e+1;
    std::ranges::shuffle(ids,rng);
    // Every token takes expert 0: a long list crosses many groups, ending in a partial tile.
    for (uint32_t s=0;s<used;++s) routes[t*2*used+s]=s?ids[s]:0;
  }
  const auto weights=qwen4_test_blocks(rng,size_t(experts)*n*(k/256),136,{0},0.002f);
  const auto x=qwen4_test_noise(rng,size_t(capacity)*k,1.f);
  const auto xb=qwen4_test_upload(context,x);
  std::vector<uint8_t> interleaved(weights.size());
  test_ok(qwen4_ze_interleave_iq4xs(weights,size_t(experts)*n,k,interleaved));
  const auto wb=qwen4_test_upload(context,interleaved);
  const auto rb=qwen4_test_upload(context,routes);
  auto counts=test_value(ZeBuffer::create(context,experts*4));
  auto order=test_value(ZeBuffer::create(context,size_t(experts)*capacity*4));
  auto starts=test_value(ZeBuffer::create(context,experts*4));
  // The FP16 activations of every list, each rounded up to whole tiles of 8 entries.
  auto tiles=test_value(ZeBuffer::create(context,(size_t(slots)+8*experts)*k*2));
  const std::array<uint32_t,3> tiling{experts,(capacity+7)/8,1};
  auto y=test_value(ZeBuffer::create(context,size_t(slots)*n*4));
  std::memset(y.mapped(),0,y.size());
  const auto live=qwen4_test_upload(context,std::vector<uint32_t>{tokens});
  auto batch=test_value(ZeBatch::create(context,3));
  test_ok(batch.add("moe_group",group.kernel,{1,1,1},{experts,1,1},
      {rb,counts,order,starts,live,ZeArg::u32(used),ZeArg::u32(capacity)}));
  // Each list entry takes its token's row of x.
  test_ok(batch.add("moe_tile_f16",tile.kernel,tiling,{64,1,1},
      {xb,xb,counts,order,starts,tiles,ZeArg::u32(k),ZeArg::u32(capacity),ZeArg::u32(used),ZeArg::u32(0)}));
  test_ok(batch.add("moe_iq4xs_f16",product.kernel,{(capacity+31)/32,(n+127)/128,experts},{64,1,1},
      {tiles,wb,counts,order,starts,y,ZeArg::u32(k),ZeArg::u32(n),ZeArg::u32(capacity)}));
  test_ok(batch.prepare());
  test_ok(batch.run());
  // Rows of tokens past the batch stay untouched.
  const size_t size=size_t(slots)*n;
  qwen4_test_close("grouped IQ4_XS experts",{y.data<float>(),size},
      reference(GgufType::IQ4_XS,weights,routes,x,tokens*used,used,k,n,true,size));
  if (baseline_directory) {
    const auto baseline=test_value(Qwen4ZeKernel::load(context,baseline_directory,"moe_iq4xs_f16"));
    auto expected=test_value(ZeBuffer::create(context,y.size()));
    std::memset(expected.mapped(),0,expected.size());
    auto comparison=test_value(ZeBatch::create(context,1));
    test_ok(comparison.add("baseline IQ4_XS",baseline.kernel,{(capacity+31)/32,(n+127)/128,experts},{64,1,1},
        {tiles,wb,counts,order,starts,expected,ZeArg::u32(k),ZeArg::u32(n),ZeArg::u32(capacity)}));
    test_ok(comparison.prepare());
    test_ok(comparison.run());
    test_require(std::memcmp(y.mapped(),expected.mapped(),y.size())==0,"IQ4_XS changed baseline output bits");
  }

  // Q4_K down: the input is SiLU(gate) * up, one row per routed slot.
  const auto dw=qwen4_test_blocks(rng,size_t(experts)*n*(k/256),144,{0,2},0.002f);
  const auto gate=qwen4_test_noise(rng,size_t(slots)*k,2.f), up=qwen4_test_noise(rng,size_t(slots)*k,1.f);
  std::vector<float> act(gate.size());
  for (size_t i=0;i<act.size();++i) act[i]=gate[i]/(1.f+std::exp(-gate[i]))*up[i];
  const auto gb=qwen4_test_upload(context,gate), ub=qwen4_test_upload(context,up);
  std::vector<uint8_t> mixed(dw.size());
  test_ok(qwen4_ze_interleave_q4k(dw,size_t(experts)*n,k,mixed));
  const auto dwb=qwen4_test_upload(context,mixed);
  std::memset(y.mapped(),0,y.size());
  auto q4k=test_value(ZeBatch::create(context,2));
  // Each list entry takes SiLU(gate) * up of its own slot's rows.
  test_ok(q4k.add("moe_tile_f16",tile.kernel,tiling,{64,1,1},
      {gb,ub,counts,order,starts,tiles,ZeArg::u32(k),ZeArg::u32(capacity),ZeArg::u32(1),ZeArg::u32(1)}));
  // Two groups alternate 32-entry chunks. The last eight-entry tile is partly live.
  test_ok(q4k.add("moe_q4k_f16",down.kernel,{2,n/256,experts},{64,1,1},
      {tiles,dwb,counts,order,starts,y,ZeArg::u32(k),ZeArg::u32(n),ZeArg::u32(capacity)}));
  test_ok(q4k.prepare());
  test_ok(q4k.run());
  qwen4_test_close("grouped Q4_K experts",{y.data<float>(),size},
      reference(GgufType::Q4_K,dw,routes,act,tokens*used,used,k,n,false,size));
}

// Batched Q5_K projection: every token's row of x against the whole matrix, in FP16 and then split into FP16
// high and rounding-error parts.
void batched_q5k(Test& test) {
  ZeContext& context=test.context;
  auto& rng=test.rng;
  const auto pack=test.load("f16_pack"), dense=test.load("dense_q5k_f16");
  // The last token tile is partly filled; 256 rows, two groups of 128.
  constexpr uint32_t qn=256, qk=512;
  const auto qw=qwen4_test_blocks(rng,size_t(qn)*(qk/256),176,{0,2},0.002f);
  const auto qx=qwen4_test_noise(rng,size_t(m)*qk,1.f);
  const auto qxb=qwen4_test_upload(context,qx), qwb=qwen4_test_upload(context,qw);
  auto qpacked=test_value(ZeBuffer::create(context,size_t(m)*qk*2));
  auto qy=test_value(ZeBuffer::create(context,size_t(m+1)*qn*4));
  std::memset(qy.mapped(),0,qy.size());
  auto plain=test_value(ZeBatch::create(context,2));
  auto zero=test_value(ZeBuffer::create(context,size_t(m)*qk*2));  // no rounding errors: plain FP16
  std::memset(zero.mapped(),0,zero.size());
  test_ok(plain.add("f16_pack",pack.kernel,{m*qk/2/128,1,1},{128,1,1},{qxb,qxb,qpacked,qpacked,ZeArg::u32(0)}));
  test_ok(plain.add("dense_q5k_f16",dense.kernel,{(m+63)/64,qn/128,1},{128,1,1},
      {qpacked,zero,qwb,qy,ZeArg::u32(m),ZeArg::u32(qk),ZeArg::u32(qn)}));
  test_ok(plain.prepare());
  test_ok(plain.run());
  const size_t qrow=test_value(gguf_row_bytes(GgufType::Q5_K,qk));
  std::vector<float> row(qk), want(size_t(m+1)*qn,0.f);
  for (uint32_t r=0;r<qn;++r) {
    test_ok(gguf_decode_row(GgufType::Q5_K,std::span<const uint8_t>(qw).subspan(r*qrow,qrow),row));
    for (uint32_t t=0;t<m;++t) {
      double sum=0;
      for (uint32_t i=0;i<qk;++i) sum+=double(half_of(qx[size_t(t)*qk+i]))*row[i];
      want[size_t(t)*qn+r]=float(sum);
    }
  }
  qwen4_test_close("batched Q5_K projection",{qy.data<float>(),want.size()},want);

  // The same projection with each activation split into FP16 high and rounding-error parts: close
  // to the FP32 reference, which FP16 activations alone are not.
  auto low=test_value(ZeBuffer::create(context,size_t(m)*qk*2));
  std::memset(qy.mapped(),0,qy.size());
  auto split=test_value(ZeBatch::create(context,4));
  test_ok(split.add("f16_pack",pack.kernel,{m*qk/2/128,1,1},{128,1,1},{qxb,qxb,qpacked,low,ZeArg::u32(2)}));
  test_ok(split.add("dense_q5k_f16",dense.kernel,{(m+63)/64,qn/128,1},{128,1,1},
      {qpacked,low,qwb,qy,ZeArg::u32(m),ZeArg::u32(qk),ZeArg::u32(qn)}));
  test_ok(split.prepare());
  test_ok(split.run());
  double largest=0, magnitude=0;
  for (uint32_t r=0;r<qn;++r) {
    test_ok(gguf_decode_row(GgufType::Q5_K,std::span<const uint8_t>(qw).subspan(r*qrow,qrow),row));
    for (uint32_t t=0;t<m;++t) {
      double sum=0;
      for (uint32_t i=0;i<qk;++i) sum+=double(qx[size_t(t)*qk+i])*row[i];
      const double difference=std::abs(sum-qy.data<float>()[size_t(t)*qn+r]);
      test_require(std::isfinite(difference),"a split projection gave a value that is not finite");
      largest=std::max(largest,difference);
      magnitude=std::max(magnitude,std::abs(sum));
    }
  }
  test_require(largest<=2e-6*magnitude,"split Q5_K differs by "+std::to_string(largest/magnitude));
}

// Batched Q8_0 projection, split the same way, then the hyper-connection SiLU: every value scaled, the first
// `rank` rows through SiLU. 36 rows: the last row tile is half filled.
void split_q8(Test& test) {
  ZeContext& context=test.context;
  auto& rng=test.rng;
  const auto pack=test.load("f16_pack"), q8=test.load("dense_q8_f16");
  constexpr uint32_t en=36, ek=1024, erank=20;
  std::vector<uint8_t> eb(size_t(en)*ek);
  for (auto& b:eb) b=uint8_t(rng());
  std::vector<_Float16> es(size_t(en)*(ek/32));
  for (auto& s:es) s=_Float16(0.001f+0.002f*float(rng()%1000)/1000.f);
  const auto ex=qwen4_test_noise(rng,size_t(m)*ek,1.f);
  auto ewords=test_value(ZeBuffer::create(context,eb.size())), escales=test_value(ZeBuffer::create(context,es.size()*2));
  std::memcpy(ewords.mapped(),eb.data(),eb.size());
  std::memcpy(escales.mapped(),es.data(),es.size()*2);
  const auto exb=qwen4_test_upload(context,ex);
  auto ehigh=test_value(ZeBuffer::create(context,size_t(m)*ek*2)), elow=test_value(ZeBuffer::create(context,size_t(m)*ek*2));
  auto ey=test_value(ZeBuffer::create(context,size_t(m+1)*en*4));
  std::memset(ey.mapped(),0,ey.size());
  auto q8_batch=test_value(ZeBatch::create(context,3));
  test_ok(q8_batch.add("f16_pack",pack.kernel,{m*ek/2/128,1,1},{128,1,1},{exb,exb,ehigh,elow,ZeArg::u32(2)}));
  test_ok(q8_batch.add("dense_q8_f16",q8.kernel,{(en+15)/16,(m+7)/8,1},{64,1,1},
      {ehigh,elow,ewords,escales,ey,ZeArg::u32(m),ZeArg::u32(ek),ZeArg::u32(en),ZeArg::u32(erank),ZeArg::f32(0.25f)}));
  test_ok(q8_batch.prepare());
  test_ok(q8_batch.run());
  double largest=0, magnitude=0;
  for (uint32_t r=0;r<en;++r)
    for (uint32_t t=0;t<m;++t) {
      double sum=0;
      for (uint32_t i=0;i<ek;++i)
        sum+=double(ex[size_t(t)*ek+i])*double(int8_t(eb[size_t(r)*ek+i]))*double(es[size_t(r)*(ek/32)+i/32]);
      sum*=0.25;
      if (r<erank) sum/=1+std::exp(-sum);
      const double difference=std::abs(sum-ey.data<float>()[size_t(t)*en+r]);
      test_require(std::isfinite(difference),"a split projection gave a value that is not finite");
      largest=std::max(largest,difference);
      magnitude=std::max(magnitude,std::abs(sum));
    }
  test_require(largest<=2e-6*magnitude,"split Q8_0 differs by "+std::to_string(largest/magnitude));
  for (uint32_t r=0;r<en;++r) test_require(ey.data<float>()[size_t(m)*en+r]==0.f,"split Q8_0 wrote past the last token");
}

// Batched router: bit-identical to the one-token kernel, row by row. 40 rows: the last token
// tile and the last row group are partly filled.
void batched_router(Test& test) {
  ZeContext& context=test.context;
  auto& rng=test.rng;
  const auto single=test.load("moe_router_block");
  const auto batched=test.load("moe_router_batch");
  constexpr uint32_t rn=40, rk=2048, stride=48;
  const auto rw=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(rn)*rk,0.05f));
  const auto rx=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(m)*rk,1.f));
  auto one=test_value(ZeBuffer::create(context,size_t(m)*stride*4));
  auto all=test_value(ZeBuffer::create(context,size_t(m)*stride*4));
  std::memset(one.mapped(),0,one.size());
  std::memset(all.mapped(),0,all.size());
  auto routers=test_value(ZeBatch::create(context,m+1));
  for (uint32_t t=0;t<m;++t)
    test_ok(routers.add("moe_router_block",single.kernel,{(rn+15)/16,1,1},{128,1,1},
        {ZeArg(rx,size_t(t)*rk*4),rw,ZeArg(one,size_t(t)*stride*4),ZeArg::u32(rk),ZeArg::u32(rn)}));
  test_ok(routers.add("moe_router_batch",batched.kernel,{(rn+15)/16,(m+7)/8,1},{128,1,1},
      {rx,rw,all,ZeArg::u32(m),ZeArg::u32(rk),ZeArg::u32(rn),ZeArg::u32(stride)}));
  test_ok(routers.prepare());
  test_ok(routers.run());
  test_require(!std::memcmp(one.mapped(),all.mapped(),one.size()),"batched router differs from the one-token router");
}

// moe_top over several tokens in one dispatch (one workgroup each) equals one dispatch per token.
void batched_top(Test& test) {
  ZeContext& context=test.context;
  auto& rng=test.rng;
  const auto top=test.load("moe_top");
  constexpr uint32_t te=256, tu=8, tt=5;
  const auto logits=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(tt)*te,4.f));
  auto apart=test_value(ZeBuffer::create(context,size_t(tt)*2*tu*4));
  auto together=test_value(ZeBuffer::create(context,size_t(tt)*2*tu*4));
  std::memset(together.mapped(),0,together.size());
  auto tops=test_value(ZeBatch::create(context,tt+1));
  for (uint32_t t=0;t<tt;++t)
    test_ok(tops.add("moe_top",top.kernel,{1,1,1},{16,1,1},
        {ZeArg(logits,size_t(t)*te*4),ZeArg(apart,size_t(t)*2*tu*4),ZeArg::u32(te),ZeArg::u32(tu)}));
  test_ok(tops.add("moe_top",top.kernel,{tt,1,1},{16,1,1},{logits,together,ZeArg::u32(te),ZeArg::u32(tu)}));
  test_ok(tops.prepare());
  test_ok(tops.run());
  test_require(!std::memcmp(apart.mapped(),together.mapped(),apart.size()),"batched moe_top differs");
}

// The batched BF16 projection of the prompt.
void bf16_prompt(Test& test) {
  ZeContext& context=test.context;
  auto& rng=test.rng;
  // Batched BF16 projection against dense_bf16_decode, which sums in another order (SIMD8): equal to rounding.
  // 72 rows.
  const auto bf1=test.load("dense_bf16_decode");
  const auto bf16=test.load("dense_bf16_prefill");
  const auto bf_row=test.load("moe_router_block");
  constexpr uint32_t pn=72, pk=512;
  std::vector<uint16_t> bits(size_t(pn)*pk);
  for (auto& v:bits) v=uint16_t((rng()%2 ? 0x3d00u : 0xbd00u)+rng()%128);
  const auto pw=qwen4_test_upload(context,bits);
  const auto px=qwen4_test_upload(context,qwen4_test_noise(rng,size_t(m)*pk,1.f));
  auto apart_bf=test_value(ZeBuffer::create(context,size_t(m)*pn*4));
  auto all_bf=test_value(ZeBuffer::create(context,size_t(m)*pn*4));
  std::memset(all_bf.mapped(),0,all_bf.size());
  auto row_bf=test_value(ZeBuffer::create(context,size_t(pn)*4));
  auto projections=test_value(ZeBatch::create(context,m+2));
  for (uint32_t t=0;t<m;++t)
    test_ok(projections.add("dense_bf16_decode",bf1.kernel,{(pn+31)/32,1,1},{128,1,1},
        {ZeArg(px,size_t(t)*pk*4),pw,ZeArg(apart_bf,size_t(t)*pn*4),ZeArg::u32(pk),ZeArg::u32(pn)}));
  test_ok(projections.add("dense_bf16_prefill",bf16.kernel,{(m+3)/4,(pn+63)/64,1},{64,1,1},
      {px,pw,all_bf,ZeArg::u32(m),ZeArg::u32(pk),ZeArg::u32(pn)}));
  test_ok(projections.add("single BF16",bf_row.kernel,{(pn+15)/16,1,1},{128,1,1},
      {px,pw,row_bf,ZeArg::u32(pk),ZeArg::u32(pn|0x80000000u)}));
  test_ok(projections.prepare());
  test_ok(projections.run());
  test_require(!std::memcmp(row_bf.mapped(),all_bf.mapped(),row_bf.size()),"single BF16 differs from prefill");
  float bf_largest=0,bf_magnitude=0;
  for (size_t i=0;i<size_t(m)*pn;++i) {
    const float difference=std::abs(apart_bf.data<float>()[i]-all_bf.data<float>()[i]);
    test_require(std::isfinite(difference),"batched dense_bf16_decode gave a value that is not finite");
    bf_largest=std::max(bf_largest,difference);
    bf_magnitude=std::max(bf_magnitude,std::abs(apart_bf.data<float>()[i]));
  }
  test_require(bf_largest<=1e-5f*bf_magnitude,"batched dense_bf16_decode differs by "+std::to_string(bf_largest/bf_magnitude));

  // The prompt form has the bits of sixteen fma chains a sum, value i in chain i % 16, added as l + 8, 4, 2, 1:
  // a partly filled group (70 tokens, 72 rows), the last eight tokens of a piece, and whole groups (32).
  for (const uint32_t rows:{m,8u,32u}) {
    const auto values=qwen4_test_noise(rng,size_t(rows)*pk,1.f);
    const auto input=qwen4_test_upload(context,values);
    const auto expected=bf16_chains(bits,values,rows,pk,pn);
    auto wider=test_value(ZeBuffer::create(context,size_t(rows)*pn*4));
    std::memset(wider.mapped(),0,wider.size());
    auto chains=test_value(ZeBatch::create(context,1));
    test_ok(chains.add("dense_bf16_prefill",bf16.kernel,{(rows+3)/4,(pn+63)/64,1},{64,1,1},
        {input,pw,wider,ZeArg::u32(rows),ZeArg::u32(pk),ZeArg::u32(pn)}));
    test_ok(chains.prepare());
    test_ok(chains.run());
    test_require(!std::memcmp(expected.data(),wider.mapped(),wider.size()),"dense_bf16_prefill differs");
    // It steps by 64 values: a narrower matrix is left alone, not looped over without end.
    std::memset(wider.mapped(),0,wider.size());
    const std::vector<float> untouched(size_t(rows)*pn);
    auto short_row=test_value(ZeBatch::create(context,1));
    test_ok(short_row.add("dense_bf16_prefill",bf16.kernel,{1,1,1},{64,1,1},
        {input,pw,wider,ZeArg::u32(4),ZeArg::u32(32),ZeArg::u32(pn)}));
    test_ok(short_row.prepare());
    test_ok(short_row.run());
    test_require(!std::memcmp(untouched.data(),wider.mapped(),wider.size()),"dense_bf16_prefill wrote for 32 values a row");
  }
}
}

int main(int argc, char** argv) {
  test_require(argc==2 || argc==3,"usage: qwen4_ze_group_experts_test KERNEL_DIR [BASELINE_KERNEL_DIR]");
  auto context=test_value(ZeContext::create());
  Test test{*context,argv[1]};
  grouped_experts(test,argc==3?argv[2]:nullptr);
  batched_q5k(test);
  split_q8(test);
  batched_router(test);
  batched_top(test);
  bf16_prompt(test);
}
