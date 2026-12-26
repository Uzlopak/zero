// The Level Zero hyper-connection chain against the CPU reference operations.
#include "format/q8_codec.hpp"
#include "format/qwen4_decode.hpp"
#include "reference/ops.hpp"
#include "layers/dense.hpp"
#include "layers/hc.hpp"
#include "core/test_support.hpp"

#include <cmath>
#include <cstring>
#include <random>

namespace {
using namespace zero;
void close(const char* what, std::span<const float> got, std::span<const float> want) {
  double largest=0, scale=0;
  for (size_t i=0;i<want.size();++i) {
    largest=std::max(largest,std::abs(double(got[i])-want[i]));
    scale=std::max(scale,std::abs(double(want[i])));
  }
  test_require(largest<=3e-5*scale,std::string(what)+": differs by "+std::to_string(largest)+" at scale "+std::to_string(scale));
}
template<class T> ZeBuffer upload(ZeContext& context, const std::vector<T>& values) {
  auto buffer=test_value(ZeBuffer::create(context,values.size()*sizeof(T)));
  std::memcpy(buffer.mapped(),values.data(),values.size()*sizeof(T));
  return buffer;
}
}
int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_hc_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto hc=test_value(Qwen4ZeHc::create(*context,argv[1]));
  std::mt19937 rng(11);
  const auto noise=[&](size_t n, float scale) {
    std::vector<float> v(n);
    for (float& x:v) x=scale*float(int(rng()%2001)-1000)/1000.f;
    return v;
  };
  const Qwen4ZeHcShape s{2048,4,256,1e-6f};
  const uint32_t wide=s.width*s.streams;
  const auto f16=[&](uint8_t* to, float value) { const _Float16 d=_Float16(value); std::memcpy(to,&d,2); };
  {  // Shapes and weight sets mix() and combine() refuse before recording anything.
    const auto b=upload(*context,std::vector<float>(16));
    auto refused=test_value(ZeBatch::create(*context,16));
    const Qwen4ZeHc::Weights plain{b,b,b,b}, both{b,b,b,b,&b,true}, q8_up{b,b,b,b,&b};
    const Qwen4ZeHc::State state{b,b,b,b,b};
    for (const Qwen4ZeHcShape& bad:{Qwen4ZeHcShape{0,4,256,1e-6f},{1u<<30,4,256,1e-6f},{2048,4,UINT32_MAX-1,1e-6f}})
      test_require(!hc.mix(refused,bad,b,plain,state,true),"mixed an unusable shape");
    test_require(!hc.mix(refused,s,b,both,state,true),"mixed with Q5_K and Q8_0 up weights at once");
    test_require(!hc.mix(refused,{2048,4,100,1e-6f},b,q8_up,state,false),"mixed a Q8_0 up matrix of part blocks");
    // hc_down_decode takes one shape of Q8_0 down matrix.
    for (const Qwen4ZeHcShape& bad:{Qwen4ZeHcShape{1024,4,256,1e-6f},{2048,4,128,1e-6f}})
      test_require(!hc.mix(refused,bad,b,plain,state,true),"mixed a down matrix of another shape");
    for (const Qwen4ZeHcShape& bad:{Qwen4ZeHcShape{0,4,256,1e-6f},{1u<<30,4,256,1e-6f}})
      test_require(!hc.combine(refused,bad,b,b,b),"combined an unusable shape");
    test_require(refused.size()==0,"a refused shape recorded dispatches");
  }
  // Q8_0 down and Q6_K up as in the trunk, then Q5_K for both as in the MTP block.
  for (const bool q5k:{false,true})
  for (const bool inject:{true,false}) {
    const uint32_t rows=s.rank+(inject?s.streams:0);
    const auto residual=noise(wide,2.f), norm=noise(wide,1.5f), block=noise(s.width,1.f);
    const GgufType down_type=q5k?GgufType::Q5_K:GgufType::Q8_0, up_type=q5k?GgufType::Q5_K:GgufType::Q6_K;
    const size_t down_row=test_value(qwen4_row_bytes(down_type,wide)), up_row=test_value(qwen4_row_bytes(up_type,s.rank));
    std::vector<uint8_t> down(rows*down_row), up(wide*up_row);
    for (auto& b:down) b=uint8_t(rng());
    for (auto& b:up) b=uint8_t(rng());
    if (q5k) {
      for (size_t at=0;at<down.size();at+=176) { f16(down.data()+at,0.0004f*float(1+rng()%3)); f16(down.data()+at+2,0.0002f); }
      for (size_t at=0;at<up.size();at+=176) { f16(up.data()+at,0.00002f*float(1+rng()%3)); f16(up.data()+at+2,0.00001f); }
    } else {
      for (size_t at=0;at<down.size();at+=34) f16(down.data()+at,0.0004f*float(1+rng()%3));
      for (size_t at=0;at<up.size();at+=210) f16(up.data()+at+208,0.00002f*float(1+rng()%3));
    }
    const auto packed=test_value(pack_q8_interleaved(q5k?std::vector<uint8_t>(34):down,q5k?32:wide));
    std::vector<uint8_t> down_packed, up_packed(size_t(wide)*test_value(qwen4_ze_block_bytes(up_type)));
    test_ok(qwen4_ze_pack(up_type,up,up_packed));
    if (q5k) {
      down_packed.resize(size_t(rows)*(wide/256)*test_value(qwen4_ze_block_bytes(down_type)));
      test_ok(qwen4_ze_pack(down_type,down,down_packed));
    }
    const auto residual_b=upload(*context,residual), norm_b=upload(*context,norm), block_b=upload(*context,block);
    const auto words=q5k?upload(*context,down_packed):upload(*context,packed.payload);
    const auto scales=upload(*context,packed.scales);
    const auto up_b=upload(*context,up_packed);
    const auto normed=upload(*context,std::vector<float>(wide)), low=upload(*context,std::vector<float>(rows+16)),
        gate=upload(*context,std::vector<float>(wide)), mixed=upload(*context,std::vector<float>(s.width)),
        norms=upload(*context,std::vector<float>(16));
    auto batch=test_value(ZeBatch::create(*context,8));
    test_ok(hc.mix(batch,s,residual_b,{norm_b,words,scales,up_b,nullptr,q5k},{normed,low,gate,mixed,norms},inject));
    if (inject) test_ok(hc.combine(batch,s,residual_b,block_b,low));
    test_ok(batch.prepare());
    test_ok(batch.run());

    // The same chain with the reference operations.
    std::vector<float> n=residual, l(rows), g(wide), m(s.width), row(wide), narrow(s.rank);
    test_ok(qwen4_stream_norm(n,norm,s.streams,s.epsilon));
    std::vector<float> rms(s.streams);
    for (uint32_t t=0;t<s.streams;++t) {
      double sum=0;
      for (uint32_t i=0;i<s.width;++i) sum+=double(residual[t*s.width+i])*residual[t*s.width+i];
      rms[t]=float(1/std::sqrt(sum/s.width+s.epsilon));
    }
    for (uint32_t r=0;r<rows;++r) {
      test_ok(qwen4_decode_row(down_type,std::span(down).subspan(r*down_row,down_row),row));
      double sum=0;
      for (uint32_t i=0;i<wide;++i) sum+=double(row[i])*n[i];
      l[r]=float(sum)/float(s.streams);
      if (r<s.rank) l[r]/=1.f+std::exp(-l[r]);
    }
    for (uint32_t r=0;r<wide;++r) {
      test_ok(qwen4_decode_row(up_type,std::span(up).subspan(r*up_row,up_row),narrow));
      double sum=0;
      for (uint32_t i=0;i<s.rank;++i) sum+=double(narrow[i])*l[i];
      g[r]=float(sum);
    }
    test_ok(qwen4_hc_mix(n,g,m));
    const std::string at=q5k?" (Q5_K)":"";
    // The trunk keeps the norm and the gates inside its kernels; hc_down_decode stores the per-stream norms for the
    // mix. The Q5_K path writes the normed streams and the gates.
    if (q5k) {
      close(("normed"+at).c_str(),{normed.data<float>(),wide},n);
      close(("gate"+at).c_str(),{gate.data<float>(),wide},g);
    } else {
      close("norms",{norms.data<float>(),s.streams},rms);
    }
    close(("low rank"+at).c_str(),{low.data<float>(),rows},l);
    close(("mixed"+at).c_str(),{mixed.data<float>(),s.width},m);
    if (inject) {
      std::vector<float> combined=residual;
      test_ok(qwen4_hc_combine(combined,block,std::span(l).subspan(s.rank)));
      close(("combined"+at).c_str(),{residual_b.data<float>(),wide},combined);
    }
  }
}
