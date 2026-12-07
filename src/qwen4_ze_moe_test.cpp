// The Level Zero mixture of experts against the CPU reference operations, for
// several inputs so that different experts are routed.
#include "q8_codec.hpp"
#include "qwen4_decode.hpp"
#include "qwen4_ops.hpp"
#include "qwen4_ze_dense.hpp"
#include "qwen4_ze_moe.hpp"
#include "test_support.hpp"

#include <bit>
#include <cmath>
#include <cstring>
#include <random>
#include <set>

namespace {
using namespace zero;
void close(const std::string& what, std::span<const float> got, std::span<const float> want) {
  double largest=0, scale=0;
  for (size_t i=0;i<want.size();++i) {
    largest=std::max(largest,std::abs(double(got[i])-want[i]));
    scale=std::max(scale,std::abs(double(want[i])));
  }
  test_require(scale>0 && largest<=1e-4*scale,
      what+": differs by "+std::to_string(largest)+" at scale "+std::to_string(scale));
}
template<class T> ZeBuffer upload(ZeContext& context, const std::vector<T>& values) {
  auto buffer=test_value(ZeBuffer::create(context,values.size()*sizeof(T)));
  std::memcpy(buffer.mapped(),values.data(),values.size()*sizeof(T));
  return buffer;
}
// Rows [first, first+n) of a quantized matrix times x.
std::vector<float> mul(GgufType type, std::span<const uint8_t> w, std::span<const float> x, size_t n, size_t first=0) {
  const size_t bytes=test_value(qwen4_row_bytes(type,x.size()));
  std::vector<float> row(x.size()), y(n);
  for (size_t r=0;r<n;++r) {
    test_ok(qwen4_decode_row(type,w.subspan((first+r)*bytes,bytes),row));
    double sum=0;
    for (size_t i=0;i<x.size();++i) sum+=double(row[i])*x[i];
    y[r]=float(sum);
  }
  return y;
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
  const size_t rows=size_t(s.experts)*s.width;
  const auto gate=blocks(rows*(s.hidden/256),136,{0},2e-5f), up=blocks(rows*(s.hidden/256),136,{0},2e-5f);
  const auto down=blocks(size_t(s.experts)*s.hidden*(s.width/256),144,{0,2},2e-4f);
  const auto sg=blocks(size_t(s.shared_width)*(s.hidden/32),34,{0},2e-4f),
      su=blocks(size_t(s.shared_width)*(s.hidden/32),34,{0},2e-4f),
      sd=blocks(size_t(s.hidden)*(s.shared_width/32),34,{0},2e-4f);
  const auto pack=[&](GgufType type, const std::vector<uint8_t>& raw) {
    std::vector<uint8_t> packed(raw.size());
    test_ok(qwen4_ze_pack(type,raw,packed));
    return upload(*context,packed);
  };
  const auto gate_b=pack(GgufType::IQ4_XS,gate), up_b=pack(GgufType::IQ4_XS,up), down_b=[&] {
    std::vector<uint8_t> mixed(down.size());
    test_ok(qwen4_ze_interleave_q4k(down,size_t(s.experts)*s.hidden,s.width,mixed));
    return upload(*context,mixed);
  }();
  const auto pg=test_value(pack_q8_rows(sg)), pu=test_value(pack_q8_rows(su)), pd=test_value(pack_q8_rows(sd));
  const auto gw=upload(*context,pg.payload), gs=upload(*context,pg.scales), uw=upload(*context,pu.payload),
      us=upload(*context,pu.scales), dw=upload(*context,pd.payload), ds=upload(*context,pd.scales);
  const auto router=noise(size_t(s.experts)*s.hidden,0.05f), shared_row=noise(s.hidden,0.05f);
  const auto router_b=upload(*context,router), shared_row_b=upload(*context,shared_row);
  const auto zeros=[&](size_t n) { return upload(*context,std::vector<float>(n)); };
  const size_t acts=size_t(s.used)*s.width;
  const auto logits=zeros(s.experts), routes=zeros(2*s.used), gate_sum=zeros(1), g=zeros(acts), u=zeros(acts),
      act=zeros(acts), outputs=zeros(size_t(s.used)*s.hidden), g_s=zeros(s.shared_width), u_s=zeros(s.shared_width),
      act_s=zeros(s.shared_width), shared=zeros(s.hidden), x_b=zeros(s.hidden), y_b=zeros(s.hidden);
  const auto step=upload(*context,std::vector<uint32_t>{0,1,0,0});
  auto batch=test_value(ZeBatch::create(*context,16));
  test_ok(moe.record(batch,s,x_b,y_b,{router_b,shared_row_b,gate_b,up_b,down_b,{gw,gs},{uw,us},{dw,ds}},
      {logits,routes,gate_sum,g,u,act,outputs,g_s,u_s,act_s,shared},step));
  test_ok(batch.prepare());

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
    auto y=mul(GgufType::Q8_0,sd,block(mul(GgufType::Q8_0,sg,x,s.shared_width),mul(GgufType::Q8_0,su,x,s.shared_width)),
        s.hidden);
    for (float& v:y) v/=1.f+std::exp(-shared_logit);
    const std::string at=" for input "+std::to_string(token);
    for (uint32_t slot=0;slot<s.used;++slot) {
      const uint32_t e=chosen[slot].expert;
      seen.insert(e);
      test_require(routes.data<uint32_t>()[slot]==e,"routed expert differs"+at);
      test_require(std::abs(routes.data<float>()[s.used+slot]-chosen[slot].weight)<1e-5f,"route weight differs"+at);
      const auto inner=block(mul(GgufType::IQ4_XS,gate,x,s.width,size_t(e)*s.width),
          mul(GgufType::IQ4_XS,up,x,s.width,size_t(e)*s.width));
      const auto out=mul(GgufType::Q4_K,down,inner,s.hidden,size_t(e)*s.hidden);
      close("expert activations"+at,{act.data<float>()+size_t(slot)*s.width,s.width},inner);
      close("expert output"+at,{outputs.data<float>()+size_t(slot)*s.hidden,s.hidden},out);
      for (uint32_t i=0;i<s.hidden;++i) y[i]+=chosen[slot].weight*out[i];
    }
    close("output"+at,{y_b.data<float>(),s.hidden},y);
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
