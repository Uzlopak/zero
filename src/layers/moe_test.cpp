// The Level Zero mixture of experts against the CPU reference operations, for
// several inputs so that different experts are routed.
#include "format/q8_codec.hpp"
#include "format/qwen4_decode.hpp"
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
// Check every original codebook index independently of the SIMD packer.
void iq4xs_layout() {
  constexpr size_t rows=64, blocks=2;
  std::vector<uint8_t> raw(rows*blocks*136), mixed(raw.size());
  for (size_t i=0;i<raw.size();++i) raw[i]=uint8_t(i*7+i/136);
  test_ok(qwen4_ze_interleave_iq4xs(raw,rows,blocks*256,mixed));
  for (size_t row=0;row<rows;++row)
    for (size_t b=0;b<blocks;++b) {
      const uint8_t* from=raw.data()+(row*blocks+b)*136;
      const uint8_t* strip=mixed.data()+(row/32*blocks+b)*4352;
      const uint8_t* to=strip+(row/8%4)*64;
      const size_t l=row%8;
      const auto equal=[&](size_t at, size_t source, size_t bytes) {
        test_require(!std::memcmp(to+at,from+source,bytes),"IQ4_XS interleave: row "+std::to_string(row)+" block "+
            std::to_string(b)+" byte "+std::to_string(source)+" misplaced");
      };
      equal(2*l,0,2);
      equal(16+2*l,2,2);
      equal(32+4*l,4,4);
      for (size_t i=0;i<256;++i) {
        const size_t byte=i/32*16+i%16;
        const auto* panel=strip+256+i/64*1024+(row/8%4)*256;
        const auto packed=panel[32*(byte%32/4)+4*l+2*(byte/2%2)+i/16%2];
        test_require(((packed>>(4*(i%2)))&15)==((from[8+byte]>>(4*(i/16%2)))&15),"IQ4_XS index");
      }
    }
  test_require(!qwen4_ze_interleave_iq4xs(raw,rows-8,blocks*256,mixed),"IQ4_XS interleave took a wrong size");
  test_require(!qwen4_ze_interleave_iq4xs(std::span(raw).first(raw.size()/2),rows/2+4,blocks*256,
      std::span(mixed).first(raw.size()/2)),"IQ4_XS interleave took rows not a multiple of 8");
  test_require(!qwen4_ze_interleave_iq4xs(raw,rows,blocks*256+32,mixed),"IQ4_XS interleave took a partial block");
}
}

int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_moe_test KERNEL_DIR");
  iq4xs_layout();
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
    return upload(*context,packed);
  };
  {  // What record() refuses, before it records anything.
    const auto b=upload(*context,std::vector<float>(64)), ragged=upload(*context,std::vector<float>(25));
    auto refused=test_value(ZeBatch::create(*context,16));
    const auto recorded=[&](const Qwen4ZeMoeShape& shape, const ZeBuffer& experts, bool q5k) {
      return bool(moe.record(refused,shape,b,b,{b,b,experts,experts,experts,{b,b},{b,b},{b,b},q5k},
          {b,b,b,b,b,b,b,b,b},b));
    };
    for (const Qwen4ZeMoeShape& bad:{Qwen4ZeMoeShape{0,32,8,512,512},{2048,32,8,0,512},{2048,32,8,512,0},
         {2048,32,16,1u<<29,512}})
      for (const bool q5k:{false,true}) test_require(!recorded(bad,b,q5k),"recorded an unusable expert shape");
    test_require(!recorded({256,32,8,512,512},b,true),"recorded Q5_K experts wider than the hidden size");
    test_require(!recorded(s,ragged,false),"recorded an expert tensor that is not whole experts");
    test_require(!recorded({256,4,2,256,256},b,false),"recorded a truncated router");
    test_require(refused.size()==0,"a refused shape recorded dispatches");
  }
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
    return upload(*context,mixed);
  };
  const auto gate_b=experts_in(gate), up_b=experts_in(up), down_b=[&] {
    if (q5k) return pack(down_type,down);
    std::vector<uint8_t> mixed(down.size());
    test_ok(qwen4_ze_interleave_q4k(down,size_t(s.experts)*s.hidden,s.width,mixed));
    return upload(*context,mixed);
  }();
  // Q8_0 shared matrices split into words and scales; Q5_K ones are packed whole into the words.
  const auto words=[&](const std::vector<uint8_t>& raw, size_t width) {
    return q5k?pack(shared_type,raw):upload(*context,test_value(pack_q8_tiles(raw,width)).payload);
  };
  const auto scales=[&](const std::vector<uint8_t>& raw, size_t width) {
    return upload(*context,test_value(q5k?pack_q8_rows(std::vector<uint8_t>(34)):pack_q8_tiles(raw,width)).scales);
  };
  const auto gw=words(sg,s.hidden), gs=scales(sg,s.hidden), uw=words(su,s.hidden), us=scales(su,s.hidden),
      dw=words(sd,s.shared_width), ds=scales(sd,s.shared_width);
  const auto router=noise(size_t(s.experts)*s.hidden,0.05f), shared_row=noise(s.hidden,0.05f);
  const auto router_b=upload(*context,router), shared_row_b=upload(*context,shared_row);
  const auto zeros=[&](size_t n) { return upload(*context,std::vector<float>(n)); };
  const size_t acts=size_t(s.used)*s.width;
  const auto logits=zeros(s.experts), routes=zeros(2*s.used), gate_sum=zeros(1),
      act=zeros(acts), outputs=zeros(size_t(s.used)*s.hidden), g_s=zeros(s.shared_width), u_s=zeros(s.shared_width),
      act_s=zeros(s.shared_width), shared=zeros(s.hidden), x_b=zeros(s.hidden), y_b=zeros(s.hidden);
  const auto step=upload(*context,std::vector<uint32_t>{0,1,0,0});
  auto batch=test_value(ZeBatch::create(*context,16));
  test_ok(moe.record(batch,s,x_b,y_b,{router_b,shared_row_b,gate_b,up_b,down_b,{gw,gs},{uw,us},{dw,ds},q5k},
      {logits,routes,gate_sum,act,outputs,g_s,u_s,act_s,shared},step));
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
    auto y=mul(shared_type,sd,block(mul(shared_type,sg,x,s.shared_width),mul(shared_type,su,x,s.shared_width)),
        s.hidden);
    for (float& v:y) v/=1.f+std::exp(-shared_logit);
    const std::string at=" for input "+std::to_string(token)+(q5k?" (Q5_K)":"");
    for (uint32_t slot=0;slot<s.used;++slot) {
      const uint32_t e=chosen[slot].expert;
      seen.insert(e);
      test_require(routes.data<uint32_t>()[slot]==e,"routed expert differs"+at);
      test_require(std::abs(routes.data<float>()[s.used+slot]-chosen[slot].weight)<1e-5f,"route weight differs"+at);
      const auto inner=block(mul(gate_type,gate,x,s.width,size_t(e)*s.width),
          mul(gate_type,up,x,s.width,size_t(e)*s.width));
      const auto out=mul(down_type,down,inner,s.hidden,size_t(e)*s.hidden);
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
}
