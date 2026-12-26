// The Level Zero hyper-connection chain against the CPU reference operations.
#include "runner/test_support.hpp"
#include "format/q8_codec.hpp"
#include "format/gguf_decode.hpp"
#include "reference/ops.hpp"
#include "layers/dense.hpp"
#include "layers/hc.hpp"
#include "core/test_support.hpp"

#include <cmath>
#include <cstring>
#include <random>

namespace {
using namespace zero;
// What check(), mix() and combine() refuse, before they record anything.
void refusals(ZeContext& context, const Qwen4ZeHc& hc, const Qwen4ZeHcShape& s) {
  // Large enough for every operand of the shape, so that each refusal has one cause.
  const auto big=qwen4_test_zeros(context,4u<<20), little=qwen4_test_zeros(context,16);
  const auto q8=Qwen4ZeMatrix::q8(big,big), q5k=Qwen4ZeMatrix::q5k(big), q6k=Qwen4ZeMatrix::q6k(big);
  const Qwen4ZeHc::Weights trunk{big,q8,q6k}, mixer{big,q8,q8}, block{big,q5k,q5k};
  const Qwen4ZeHc::State state{big,big,big,big,big};
  auto refused=test_value(ZeBatch::create(context,16));
  const auto refuses=[&](const std::string& what, const Qwen4ZeHcShape& shape, const ZeBuffer& residual,
      const Qwen4ZeHc::Weights& w, const Qwen4ZeHc::State& to, bool inject) {
    test_require(!hc.check(shape,residual,w,to,inject),"checked "+what);
    test_require(!hc.mix(refused,shape,residual,w,to,inject),"mixed "+what);
  };
  for (const auto* w:{&trunk,&mixer,&block}) test_ok(hc.check(s,big,*w,state,true));
  for (const Qwen4ZeHcShape& bad:{Qwen4ZeHcShape{0,4,256,1e-6f},{1u<<30,4,256,1e-6f},{2048,4,UINT32_MAX-1,1e-6f},
       {2048,4,256,0.f},{2048,4,256,-1.f},{2048,4,256,std::numeric_limits<float>::quiet_NaN()}})
    refuses("an unusable shape",bad,big,trunk,state,true);
  for (const auto& [down,up]:{std::pair{q5k,q8},{q8,q5k},{q5k,q6k},{q6k,q6k}})
    refuses("these weight formats",s,big,{big,down,up},state,true);
  // hc_down_decode takes one shape of Q8_0 down matrix, with a Q6_K up matrix and without.
  for (const Qwen4ZeHcShape& bad:{Qwen4ZeHcShape{1024,4,256,1e-6f},{2048,4,128,1e-6f}})
    for (const auto* w:{&trunk,&mixer}) refuses("a down matrix of another shape",bad,big,*w,state,true);
  refuses("a Q5_K rank of part blocks",{2048,4,100,1e-6f},big,block,state,true);
  refuses("a short residual",s,little,trunk,state,true);
  refuses("a short norm",s,big,{little,q8,q6k},state,true);
  refuses("a short down matrix",s,big,{big,Qwen4ZeMatrix::q8(little,big),q6k},state,true);
  refuses("short down scales",s,big,{big,Qwen4ZeMatrix::q8(big,little),q6k},state,true);
  refuses("a short up matrix",s,big,{big,q8,Qwen4ZeMatrix::q6k(little)},state,true);
  refuses("a short Q5_K matrix",s,big,{big,Qwen4ZeMatrix::q5k(little),q5k},state,true);
  refuses("a short low buffer",s,big,trunk,{big,little,big,big,big},true);
  refuses("a short mixed buffer",s,big,trunk,{big,big,big,little,big},true);
  refuses("a short norms buffer",s,big,trunk,{big,big,big,big,qwen4_test_zeros(context,12)},true);
  refuses("a short normed buffer",s,big,mixer,{little,big,big,big,big},true);
  refuses("a short gate buffer",s,big,block,{big,big,little,big,big},true);
  for (const Qwen4ZeHcShape& bad:{Qwen4ZeHcShape{0,4,256,1e-6f},{1u<<30,4,256,1e-6f}})
    test_require(!hc.combine(refused,bad,big,big,big),"combined an unusable shape");
  test_require(!hc.combine(refused,s,little,big,big),"combined a short residual");
  test_require(!hc.combine(refused,s,big,little,big),"combined a short block");
  test_require(!hc.combine(refused,s,big,big,little),"combined short gates");
  test_require(refused.size()==0,"a refused call recorded dispatches");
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
  refusals(*context,hc,s);
  // Q8_0 down and Q6_K up as in the trunk, then Q5_K for both as in the MTP block.
  for (const bool q5k:{false,true})
  for (const bool inject:{true,false}) {
    const uint32_t rows=s.rank+(inject?s.streams:0);
    const auto residual=noise(wide,2.f), norm=noise(wide,1.5f), block=noise(s.width,1.f);
    const GgufType down_type=q5k?GgufType::Q5_K:GgufType::Q8_0, up_type=q5k?GgufType::Q5_K:GgufType::Q6_K;
    const size_t down_row=test_value(gguf_row_bytes(down_type,wide)), up_row=test_value(gguf_row_bytes(up_type,s.rank));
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
    std::vector<uint8_t> down_packed, up_packed(size_t(wide)*test_value(qwen4_ze_block_bytes(up_type)));
    test_ok(qwen4_ze_pack(up_type,up,up_packed));
    if (q5k) {
      down_packed.resize(size_t(rows)*(wide/256)*test_value(qwen4_ze_block_bytes(down_type)));
      test_ok(qwen4_ze_pack(down_type,down,down_packed));
    }
    const auto residual_b=qwen4_test_upload(*context,residual), norm_b=qwen4_test_upload(*context,norm), block_b=qwen4_test_upload(*context,block);
    ZeBuffer words, scales;
    if (q5k) words=qwen4_test_upload(*context,down_packed);
    else {
      const auto packed=test_value(pack_q8_interleaved(down,wide));
      words=qwen4_test_upload(*context,packed.payload);
      scales=qwen4_test_upload(*context,packed.scales);
    }
    const auto up_b=qwen4_test_upload(*context,up_packed);
    const auto normed=qwen4_test_upload(*context,std::vector<float>(wide)), low=qwen4_test_upload(*context,std::vector<float>(rows+16)),
        gate=qwen4_test_upload(*context,std::vector<float>(wide)), mixed=qwen4_test_upload(*context,std::vector<float>(s.width)),
        norms=qwen4_test_upload(*context,std::vector<float>(16));
    auto batch=test_value(ZeBatch::create(*context,8));
    const Qwen4ZeHc::Weights weights{norm_b,q5k?Qwen4ZeMatrix::q5k(words):Qwen4ZeMatrix::q8(words,scales),
        q5k?Qwen4ZeMatrix::q5k(up_b):Qwen4ZeMatrix::q6k(up_b)};
    test_ok(hc.mix(batch,s,residual_b,weights,{normed,low,gate,mixed,norms},inject));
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
      test_ok(gguf_decode_row(down_type,std::span(down).subspan(r*down_row,down_row),row));
      double sum=0;
      for (uint32_t i=0;i<wide;++i) sum+=double(row[i])*n[i];
      l[r]=float(sum)/float(s.streams);
      if (r<s.rank) l[r]/=1.f+std::exp(-l[r]);
    }
    for (uint32_t r=0;r<wide;++r) {
      test_ok(gguf_decode_row(up_type,std::span(up).subspan(r*up_row,up_row),narrow));
      double sum=0;
      for (uint32_t i=0;i<s.rank;++i) sum+=double(narrow[i])*l[i];
      g[r]=float(sum);
    }
    test_ok(qwen4_hc_mix(n,g,m));
    const std::string at=q5k?" (Q5_K)":"";
    // The trunk keeps the norm and the gates inside its kernels; hc_down_decode stores the per-stream norms for the
    // mix. The Q5_K path writes the normed streams and the gates.
    if (q5k) {
      qwen4_test_close(("normed"+at).c_str(),{normed.data<float>(),wide},n,3e-5);
      qwen4_test_close(("gate"+at).c_str(),{gate.data<float>(),wide},g,3e-5);
    } else {
      qwen4_test_close("norms",{norms.data<float>(),s.streams},rms,3e-5);
    }
    qwen4_test_close(("low rank"+at).c_str(),{low.data<float>(),rows},l,3e-5);
    qwen4_test_close(("mixed"+at).c_str(),{mixed.data<float>(),s.width},m,3e-5);
    if (inject) {
      std::vector<float> combined=residual;
      test_ok(qwen4_hc_combine(combined,block,std::span(l).subspan(s.rank)));
      qwen4_test_close(("combined"+at).c_str(),{residual_b.data<float>(),wide},combined,3e-5);
    }
  }
}
