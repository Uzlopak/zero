// The Level Zero mixture of experts against the CPU reference operations, for
// several inputs so that different experts are routed.
#include "runner/test_support.hpp"
#include "format/q8_codec.hpp"
#include "format/gguf_decode.hpp"
#include "reference/ops.hpp"
#include "layers/dense.hpp"
#include "layers/moe.hpp"
#include "core/test_support.hpp"

#include <bit>
#include <cmath>
#include <cstring>
#include <random>
#include <set>

namespace {
using namespace zero;

// What record() refuses, before it records anything.
void refusals(ZeContext& context, const Qwen4ZeMoe& moe, const Qwen4ZeMoeShape& s) {
  // Large enough for every operand of the shape, so that each refusal has one cause. A router's size is exact.
  const auto big=qwen4_test_zeros(context,32u<<20), little=qwen4_test_zeros(context,16),
      ragged=qwen4_test_zeros(context,(32u<<20)-4), router=qwen4_test_zeros(context,size_t(s.experts)*s.hidden*4),
      row=qwen4_test_zeros(context,size_t(s.hidden)*4), two=qwen4_test_zeros(context,2);
  const auto q8=Qwen4ZeMatrix::q8(big,big), q5k=Qwen4ZeMatrix::q5k(big), q6k=Qwen4ZeMatrix::q6k(big);
  const Qwen4ZeMoe::Weights trunk{router,row,big,big,big,q8,q8,q8}, block{router,row,big,big,big,q5k,q5k,q5k,true};
  const Qwen4ZeMoe::Scratch scratch{big,big,big,big,big,big,big,big,big};
  auto batch=test_value(ZeBatch::create(context,64));
  const auto recorded=[&](const Qwen4ZeMoeShape& shape, const Qwen4ZeMoe::Weights& w, const Qwen4ZeMoe::Scratch& t,
      const ZeBuffer& x, const ZeBuffer& y) { return bool(moe.record(batch,shape,x,y,w,t,big)); };
  const auto refuses=[&](const std::string& what, const Qwen4ZeMoe::Weights& w) {
    test_require(!recorded(s,w,scratch,big,big),"recorded "+what);
  };
  for (const Qwen4ZeMoeShape& bad:{Qwen4ZeMoeShape{0,32,8,512,512},{2048,32,8,0,512},{2048,32,8,512,0},
       {2048,32,16,1u<<29,512},{2048,32,17,512,512},{2048,32,33,512,512}})
    for (const auto* w:{&trunk,&block}) test_require(!recorded(bad,*w,scratch,big,big),"recorded an unusable shape");
  // dense_q5k reads shared_down in blocks of 256.
  test_require(!recorded({s.hidden,s.experts,s.used,s.width,288},block,scratch,big,big),"recorded Q5_K over part blocks");
  test_require(!recorded({256,32,8,512,512},block,scratch,big,big),"recorded Q5_K experts wider than the hidden size");
  test_require(!recorded(s,trunk,scratch,little,big),"recorded a short input");
  test_require(!recorded(s,trunk,scratch,big,little),"recorded a short output");
  refuses("an expert tensor that is not whole experts",{router,row,ragged,big,big,q8,q8,q8});
  refuses("short gate experts",{router,row,little,big,big,q8,q8,q8});
  refuses("short up experts",{router,row,big,little,big,q8,q8,q8});
  refuses("short down experts",{router,row,big,big,little,q8,q8,q8});
  refuses("a truncated router",{little,row,big,big,big,q8,q8,q8});
  refuses("a truncated shared gate row",{router,little,big,big,big,q8,q8,q8});
  refuses("a Q6_K shared matrix",{router,row,big,big,big,q6k,q8,q8});
  refuses("a Q5_K shared matrix among Q8_0 ones",{router,row,big,big,big,q8,q5k,q8});
  refuses("a short shared gate",{router,row,big,big,big,Qwen4ZeMatrix::q8(little,big),q8,q8});
  refuses("short shared up scales",{router,row,big,big,big,q8,Qwen4ZeMatrix::q8(big,little),q8});
  refuses("a short shared down",{router,row,big,big,big,q8,q8,Qwen4ZeMatrix::q8(little,big)});
  refuses("slots without the cache that fills them",{router,row,big,big,big,q8,q8,q8,false,&big,s.experts});
  refuses("too few slots",{router,row,big,big,big,q8,q8,q8,false,&little,s.experts,[]{ return Status{}; }});
  refuses("fewer planes than routes",{router,row,big,big,big,q8,q8,q8,false,&big,s.used-1,[]{ return Status{}; }});
  for (const Qwen4ZeMoe::Scratch& bad:{Qwen4ZeMoe::Scratch{little,big,big,big,big,big,big,big,big},
       {big,little,big,big,big,big,big,big,big},{big,big,two,big,big,big,big,big,big},
       {big,big,big,little,big,big,big,big,big},{big,big,big,big,little,big,big,big,big},
       {big,big,big,big,big,little,big,big,big},{big,big,big,big,big,big,little,big,big},
       {big,big,big,big,big,big,big,little,big},{big,big,big,big,big,big,big,big,little}})
    test_require(!recorded(s,trunk,bad,big,big),"recorded short scratch");
  test_require(batch.size()==0,"a refused call recorded dispatches");
  test_ok(moe.record(batch,s,big,big,trunk,scratch,big));
}
}

int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_moe_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto moe=test_value(Qwen4ZeMoe::create(*context,argv[1]));
  std::mt19937 rng(19);
  const auto noise=[&](size_t n, float scale) {
    std::vector<float> v(n);
    for (float& x:v) x=scale*float(int(rng()%2001)-1000)/1000.f;
    return v;
  };
  const Qwen4ZeMoeShape s{2048,32,8,512,512};
  // Random bytes with small positive f16 scales at the given block offsets.
  const auto blocks=[&](size_t count, size_t bytes, std::initializer_list<size_t> scales, float scale) {
    std::vector<uint8_t> raw(count*bytes);
    for (auto& b:raw) b=uint8_t(rng());
    for (size_t at=0;at<raw.size();at+=bytes)
      for (size_t offset:scales) {
        const _Float16 f=_Float16(scale*float(1+rng()%3));
        std::memcpy(raw.data()+at+offset,&f,2);
      }
    return raw;
  };
  const auto pack=[&](GgufType type, const std::vector<uint8_t>& raw) {
    std::vector<uint8_t> packed(raw.size());
    test_ok(qwen4_ze_pack(type,raw,packed));
    return qwen4_test_upload(*context,packed);
  };
  refusals(*context,moe,s);
  // The trunk's formats (IQ4_XS gate and up, Q4_K down, Q8_0 shared expert), then Q5_K everywhere as in the
  // MTP block.
  for (const bool q5k:{false,true}) {
    const size_t rows=size_t(s.experts)*s.width;
    const GgufType gate_type=q5k?GgufType::Q5_K:GgufType::IQ4_XS, down_type=q5k?GgufType::Q5_K:GgufType::Q4_K,
        shared_type=q5k?GgufType::Q5_K:GgufType::Q8_0;
    const auto k_quant=[&](size_t count, float scale) { return blocks(count,176,{0,2},scale); };
    const auto gate=q5k?k_quant(rows*(s.hidden/256),2e-5f):blocks(rows*(s.hidden/256),136,{0},2e-5f),
        up=q5k?k_quant(rows*(s.hidden/256),2e-5f):blocks(rows*(s.hidden/256),136,{0},2e-5f);
    const auto down=q5k?k_quant(size_t(s.experts)*s.hidden*(s.width/256),2e-4f)
                       :blocks(size_t(s.experts)*s.hidden*(s.width/256),144,{0,2},2e-4f);
    const auto sg=q5k?k_quant(size_t(s.shared_width)*(s.hidden/256),2e-4f):blocks(size_t(s.shared_width)*(s.hidden/32),34,{0},2e-4f),
        su=q5k?k_quant(size_t(s.shared_width)*(s.hidden/256),2e-4f):blocks(size_t(s.shared_width)*(s.hidden/32),34,{0},2e-4f),
        sd=q5k?k_quant(size_t(s.hidden)*(s.shared_width/256),2e-4f):blocks(size_t(s.hidden)*(s.shared_width/32),34,{0},2e-4f);
    // IQ4_XS gate and up interleaved in groups of eight rows, as the loader stores them.
    const auto experts_in=[&](const std::vector<uint8_t>& raw) {
      if (q5k) return pack(gate_type,raw);
      std::vector<uint8_t> mixed(raw.size());
      test_ok(qwen4_ze_interleave_iq4xs(raw,rows,s.hidden,mixed));
      return qwen4_test_upload(*context,mixed);
    };
    const auto gate_b=experts_in(gate), up_b=experts_in(up), down_b=[&] {
      if (q5k) return pack(down_type,down);
      std::vector<uint8_t> mixed(down.size());
      test_ok(qwen4_ze_interleave_q4k(down,size_t(s.experts)*s.hidden,s.width,mixed));
      return qwen4_test_upload(*context,mixed);
    }();
    // Q8_0 shared matrices split into words and scales; Q5_K ones are packed whole into the words.
    const auto words=[&](const std::vector<uint8_t>& raw, size_t width) {
      return q5k?pack(shared_type,raw):qwen4_test_upload(*context,test_value(pack_q8_tiles(raw,width)).payload);
    };
    const auto scales=[&](const std::vector<uint8_t>& raw, size_t width) {
      if (q5k) return qwen4_test_zeros(*context,4);
      return qwen4_test_upload(*context,test_value(pack_q8_tiles(raw,width)).scales);
    };
    const auto bound=[&](const ZeBuffer& words_of, const ZeBuffer& scales_of) {
      return q5k?Qwen4ZeMatrix::q5k(words_of):Qwen4ZeMatrix::q8(words_of,scales_of);
    };
    const auto gw=words(sg,s.hidden), gs=scales(sg,s.hidden), uw=words(su,s.hidden), us=scales(su,s.hidden),
        dw=words(sd,s.shared_width), ds=scales(sd,s.shared_width);
    const auto router=noise(size_t(s.experts)*s.hidden,0.05f), shared_row=noise(s.hidden,0.05f);
    const auto router_b=qwen4_test_upload(*context,router), shared_row_b=qwen4_test_upload(*context,shared_row);
    const auto zeros=[&](size_t n) { return qwen4_test_upload(*context,std::vector<float>(n)); };
    const size_t acts=size_t(s.used)*s.width;
    const auto logits=zeros(s.experts), routes=zeros(2*s.used), gate_sum=zeros(1),
        act=zeros(acts), outputs=zeros(size_t(s.used)*s.hidden), g_s=zeros(s.shared_width), u_s=zeros(s.shared_width),
        act_s=zeros(s.shared_width), shared=zeros(s.hidden), x_b=zeros(s.hidden), y_b=zeros(s.hidden);
    const auto step=qwen4_test_upload(*context,std::vector<uint32_t>{0,1,0,0});
    auto batch=test_value(ZeBatch::create(*context,16));
    const Qwen4ZeMoe::Weights weights{router_b,shared_row_b,gate_b,up_b,down_b,bound(gw,gs),bound(uw,us),bound(dw,ds),q5k};
    const Qwen4ZeMoe::Scratch scratch{logits,routes,gate_sum,act,outputs,g_s,u_s,act_s,shared};
    test_ok(moe.record(batch,s,x_b,y_b,weights,scratch,step));
    test_ok(batch.prepare());
    // With cached experts a route's slot, not its expert, names the planes it runs; its weight stays the route's.
    std::vector<uint32_t> slots(s.used);
    for (uint32_t slot=0;slot<s.used;++slot) slots[slot]=s.experts-1-3*slot;
    const auto slots_b=qwen4_test_upload(*context,slots);
    uint32_t prepared=0;
    auto cached=test_value(ZeBatch::create(*context,16));
    if (!q5k) {
      auto remapped=weights;
      remapped.slots=&slots_b;
      remapped.capacity=s.experts;
      remapped.prepare=[&]{ ++prepared; return Status{}; };
      test_ok(moe.record(cached,s,x_b,y_b,remapped,scratch,step));
      test_require(prepared==1,"the cache was not asked to prepare its slots");
      test_ok(cached.prepare());
    }

    std::set<uint32_t> seen;
    for (int token=0;token<4;++token) {
      const auto x=noise(s.hidden,1.f);
      std::memcpy(x_b.mapped(),x.data(),x.size()*sizeof(float));
      test_ok(batch.run());
      const auto block=[&](std::span<const float> gates, std::vector<float> ups) {
        for (size_t i=0;i<ups.size();++i) ups[i]*=gates[i]/(1.f+std::exp(-gates[i]));
        return ups;
      };
      std::vector<float> scores(s.experts);
      float shared_logit=0;
      for (uint32_t i=0;i<s.hidden;++i) shared_logit+=shared_row[i]*x[i];
      for (uint32_t e=0;e<s.experts;++e) {
        double sum=0;
        for (uint32_t i=0;i<s.hidden;++i) sum+=double(router[size_t(e)*s.hidden+i])*x[i];
        scores[e]=float(sum);
      }
      const auto chosen=test_value(qwen4_route(scores,s.used));
      auto y=qwen4_test_mul(shared_type,sd,block(qwen4_test_mul(shared_type,sg,x,s.shared_width),qwen4_test_mul(shared_type,su,x,s.shared_width)),
          s.hidden);
      for (float& v:y) v/=1.f+std::exp(-shared_logit);
      const std::string at=" for input "+std::to_string(token)+(q5k?" (Q5_K)":"");
      for (uint32_t slot=0;slot<s.used;++slot) {
        const uint32_t e=chosen[slot].expert;
        seen.insert(e);
        test_require(routes.data<uint32_t>()[slot]==e,"routed expert differs"+at);
        test_require(std::abs(routes.data<float>()[s.used+slot]-chosen[slot].weight)<1e-5f,"route weight differs"+at);
        const auto inner=block(qwen4_test_mul(gate_type,gate,x,s.width,size_t(e)*s.width),
            qwen4_test_mul(gate_type,up,x,s.width,size_t(e)*s.width));
        const auto out=qwen4_test_mul(down_type,down,inner,s.hidden,size_t(e)*s.hidden);
        qwen4_test_close("expert activations"+at,{act.data<float>()+size_t(slot)*s.width,s.width},inner);
        qwen4_test_close("expert output"+at,{outputs.data<float>()+size_t(slot)*s.hidden,s.hidden},out);
        for (uint32_t i=0;i<s.hidden;++i) y[i]+=chosen[slot].weight*out[i];
      }
      qwen4_test_close("output"+at,{y_b.data<float>(),s.hidden},y);
      if (q5k) continue;
      test_ok(cached.run());
      auto remapped=qwen4_test_mul(shared_type,sd,block(qwen4_test_mul(shared_type,sg,x,s.shared_width),
          qwen4_test_mul(shared_type,su,x,s.shared_width)),s.hidden);
      for (float& v:remapped) v/=1.f+std::exp(-shared_logit);
      for (uint32_t slot=0;slot<s.used;++slot) {
        const size_t e=slots[slot];
        const auto inner=block(qwen4_test_mul(gate_type,gate,x,s.width,e*s.width),
            qwen4_test_mul(gate_type,up,x,s.width,e*s.width));
        const auto out=qwen4_test_mul(down_type,down,inner,s.hidden,e*s.hidden);
        for (uint32_t i=0;i<s.hidden;++i) remapped[i]+=chosen[slot].weight*out[i];
      }
      qwen4_test_close("cached-expert output"+at,{y_b.data<float>(),s.hidden},remapped);
    }
    test_require(seen.size()>s.used,"the inputs never changed the routed experts");
    // All scores tied: the lowest indices win, with equal weights.
    std::memset(router_b.mapped(),0,router_b.size());
    test_ok(batch.run());
    for (uint32_t slot=0;slot<s.used;++slot) {
      test_require(routes.data<uint32_t>()[slot]==slot,"tied scores must pick the lowest indices");
      test_require(std::abs(routes.data<float>()[s.used+slot]-1.f/float(s.used))<1e-6f,"tied weights differ");
    }
  }
}
