// The Level Zero delta-net layer against the CPU reference operations, over
// several tokens so that the convolution history and the state are carried.
#include "runner/test_support.hpp"
#include "format/q8_codec.hpp"
#include "reference/base/ops.hpp"
#include "format/gguf_decode.hpp"
#include "layers/dense.hpp"
#include "layers/gdn.hpp"
#include "core/test_support.hpp"

#include <bit>
#include <cmath>
#include <cstring>
#include <random>

namespace {
using namespace zero;
}
int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_gdn_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto gdn=test_value(Qwen4ZeGdn::create(*context,argv[1]));
  auto generic=test_value(Qwen4ZeKernel::load(*context,argv[1],"dense_q5k"));
  auto q8_kernel=test_value(Qwen4ZeKernel::load(*context,argv[1],"dense_proj_q8"));
  auto fused=test_value(Qwen4ZeKernel::load(*context,argv[1],"dense_q5k_gdn"));
  const auto& info=fused.kernel.info();
  test_require(info.subgroup_size==8 && info.registers==256 && !info.spill_bytes && !info.private_bytes &&
               !info.local_bytes,"unexpected GDN input projection resources");
  auto proj=test_value(Qwen4ZeKernel::load(*context,argv[1],"gdn_proj"));
  auto combine=test_value(Qwen4ZeKernel::load(*context,argv[1],"hc_combine"));
  const auto& output=proj.kernel.info();
  test_require(output.subgroup_size==8 && output.registers==128 && !output.spill_bytes &&
               !output.private_bytes && !output.local_bytes,"unexpected GDN output projection resources");
  std::mt19937 rng(13);
  const auto noise=[&](size_t n, float scale) {
    std::vector<float> v(n);
    for (float& x:v) x=scale*float(int(rng()%2001)-1000)/1000.f;
    return v;
  };
  // Eight value heads fill only part of gdn_out_sigmoid's and dense_proj_q8's groups of sixteen rows.
  for (const Qwen4ZeGdnShape s:{Qwen4ZeGdnShape{2048,16,32},{2048,4,8}}) {
    const uint32_t width=128, keys=s.key_heads*width, inner=s.value_heads*width, channels=2*keys+inner;
    const float epsilon=1e-6f;
    const auto random_blocks=[&](size_t blocks, size_t block, size_t scale_at, float scale) {
      std::vector<uint8_t> raw(blocks*block);
      for (auto& b:raw) b=uint8_t(rng());
      for (size_t at=0;at<raw.size();at+=block) {
        const _Float16 d=_Float16(scale*float(1+rng()%3));
        std::memcpy(raw.data()+at+scale_at,&d,2);
        if (block==176) { const _Float16 low=_Float16(scale); std::memcpy(raw.data()+at+2,&low,2); }  // Q5_K minimum
      }
      return raw;
    };
    // Q5_K: [d, min] f16, then scale bytes and 5-bit values, 176 bytes per 256.
    const auto qkv=random_blocks(size_t(channels+inner)*(s.hidden/256),176,0,2e-5f);
    const auto beta_alpha=random_blocks(size_t(2*s.value_heads)*(s.hidden/32),34,0,2e-4f);
    const auto out=random_blocks(size_t(s.hidden)*(inner/32),34,0,2e-4f);
    std::vector<uint8_t> qkv_packed(qkv.size());
    test_ok(qwen4_ze_pack(GgufType::Q5_K,qkv,qkv_packed));
    std::vector<uint8_t> qkv_mixed(qkv.size());
    test_ok(qwen4_ze_interleave_q5k(qkv,channels+inner,s.hidden,qkv_mixed));
    const auto ba=test_value(pack_q8_tiles(beta_alpha,s.hidden)), o=test_value(pack_q8_tiles(out,inner));
    const auto conv=noise(size_t(channels)*4,0.6f), norm=noise(width,1.5f), dt=noise(s.value_heads,1.f);
    std::vector<float> a=noise(s.value_heads,0.5f);
    for (float& v:a) v=-std::abs(v)-0.05f;
    const auto qkv_b=qwen4_test_upload(*context,qkv_mixed), qkv_rows=qwen4_test_upload(*context,qkv_packed);
    const auto ba_w=qwen4_test_upload(*context,ba.payload), ba_s=qwen4_test_upload(*context,ba.scales);
    const auto out_w=qwen4_test_upload(*context,o.payload), out_s=qwen4_test_upload(*context,o.scales);
    const auto conv_b=qwen4_test_upload(*context,conv), dt_b=qwen4_test_upload(*context,dt), a_b=qwen4_test_upload(*context,a), norm_b=qwen4_test_upload(*context,norm);
    const auto history=qwen4_test_upload(*context,std::vector<float>(size_t(channels)*3));
    const auto memory=qwen4_test_upload(*context,std::vector<float>(size_t(s.value_heads)*width*width));
    const auto projected=qwen4_test_upload(*context,std::vector<float>(channels+inner)), small=qwen4_test_upload(*context,std::vector<float>((2*s.value_heads+15)/16*16));
    const auto mixed=qwen4_test_upload(*context,std::vector<float>(channels)), attended=qwen4_test_upload(*context,std::vector<float>(inner)),
        gated=qwen4_test_upload(*context,std::vector<float>(inner));
    const auto x_b=qwen4_test_upload(*context,std::vector<float>(s.hidden)), y_b=qwen4_test_upload(*context,std::vector<float>(s.hidden));
    const auto step=qwen4_test_upload(*context,std::vector<uint32_t>{0,1,std::bit_cast<uint32_t>(epsilon),0});
    const bool full=s.key_heads==16 && s.value_heads==32;
    const auto residual=noise(4*s.hidden,1.f);
    const auto expected=qwen4_test_upload(*context,residual), combined=qwen4_test_upload(*context,residual);
    const auto low=qwen4_test_upload(*context,std::vector<float>(260));
    {  // What record() refuses, before it records anything.
      auto refused=test_value(ZeBatch::create(*context,8));
      const auto recorded=[&](const Qwen4ZeGdnShape& shape, const Qwen4ZeGdn::Scratch& scratch) {
        return bool(gdn.record(refused,shape,x_b,y_b,{qkv_b,ba_w,ba_s,out_w,out_s,conv_b,dt_b,a_b,norm_b},{history,memory},
            scratch,step));
      };
      const Qwen4ZeGdn::Scratch whole{projected,small,mixed,attended,gated};
      for (const Qwen4ZeGdnShape& bad:{Qwen4ZeGdnShape{0,s.key_heads,s.value_heads},{2048,16,1u<<23}})
        test_require(!recorded(bad,whole),"recorded an unusable delta-net shape");
      const auto one=qwen4_test_upload(*context,std::vector<float>(1));
      for (const Qwen4ZeGdn::Scratch& short_one:{Qwen4ZeGdn::Scratch{one,small,mixed,attended,gated},
           {projected,one,mixed,attended,gated},{projected,small,one,attended,gated},
           {projected,small,mixed,one,gated},{projected,small,mixed,attended,one}})
        test_require(!recorded(s,short_one),"recorded into a scratch buffer too small for the shape");
      test_require(!gdn.record(refused,s,x_b,combined,{qkv_b,ba_w,ba_s,out_w,out_s,conv_b,dt_b,a_b,norm_b},
          {history,memory},whole,step,&one),"accepted a short injection buffer");
      // Every other operand, one short at a time.
      const auto refuses=[&](const std::string& what, const ZeBuffer& x, const ZeBuffer& y,
          const Qwen4ZeGdn::Weights& w, const Qwen4ZeGdn::State& state, const ZeBuffer& steps) {
        test_require(!gdn.record(refused,s,x,y,w,state,whole,steps),"accepted a short "+what);
      };
      const Qwen4ZeGdn::Weights weights{qkv_b,ba_w,ba_s,out_w,out_s,conv_b,dt_b,a_b,norm_b};
      const Qwen4ZeGdn::State state{history,memory};
      refuses("input",one,y_b,weights,state,step);
      refuses("output",x_b,one,weights,state,step);
      refuses("qkv and gate matrix",x_b,y_b,{one,ba_w,ba_s,out_w,out_s,conv_b,dt_b,a_b,norm_b},state,step);
      refuses("beta and alpha words",x_b,y_b,{qkv_b,one,ba_s,out_w,out_s,conv_b,dt_b,a_b,norm_b},state,step);
      refuses("beta and alpha scales",x_b,y_b,{qkv_b,ba_w,one,out_w,out_s,conv_b,dt_b,a_b,norm_b},state,step);
      refuses("output words",x_b,y_b,{qkv_b,ba_w,ba_s,one,out_s,conv_b,dt_b,a_b,norm_b},state,step);
      refuses("output scales",x_b,y_b,{qkv_b,ba_w,ba_s,out_w,one,conv_b,dt_b,a_b,norm_b},state,step);
      refuses("conv",x_b,y_b,{qkv_b,ba_w,ba_s,out_w,out_s,one,dt_b,a_b,norm_b},state,step);
      refuses("dt",x_b,y_b,{qkv_b,ba_w,ba_s,out_w,out_s,conv_b,one,a_b,norm_b},state,step);
      refuses("a",x_b,y_b,{qkv_b,ba_w,ba_s,out_w,out_s,conv_b,dt_b,one,norm_b},state,step);
      refuses("norm",x_b,y_b,{qkv_b,ba_w,ba_s,out_w,out_s,conv_b,dt_b,a_b,one},state,step);
      refuses("history",x_b,y_b,weights,{one,memory},step);
      refuses("memory",x_b,y_b,weights,{history,one},step);
      refuses("step",x_b,y_b,weights,state,one);
      test_require(refused.size()==0,"a refused call recorded dispatches");
    }
    auto batch=test_value(ZeBatch::create(*context,8));
    test_ok(gdn.record(batch,s,x_b,full?combined:y_b,{qkv_b,ba_w,ba_s,out_w,out_s,conv_b,dt_b,a_b,norm_b},{history,memory},
        {projected,small,mixed,attended,gated},step,full?&low:nullptr));
    test_require(batch.size()>1 && batch.name(0)==(full?"dense_q5k_gdn":"gdn_beta_alpha") &&
                 batch.name(1)==(full?"gdn_conv":"dense_q5k_gdn_verify"),"unexpected GDN input projections");
    // The CPU reference tolerates rounding differences. Compare every bit before the convolution, too.
    const auto original=qwen4_test_upload(*context,std::vector<float>(channels+inner));
    const auto original_rates=qwen4_test_upload(*context,std::vector<float>(2*s.value_heads));
    auto projection=test_value(ZeBatch::create(*context,4));
    test_ok(projection.add("rates",q8_kernel.kernel,{(2*s.value_heads+15)/16,1,1},{128,1,1},
        {x_b,ba_w,ba_s,original_rates,ZeArg::u32(s.hidden),ZeArg::u32(2*s.value_heads)}));
    test_ok(qwen4_ze_dense(projection,generic.kernel,x_b,qkv_rows,original,s.hidden,channels+inner));
    if (full) {
      // Reconstruct the two original dispatches, including their intermediate FP32 rounding.
      test_ok(projection.add("dense_proj_q8",q8_kernel.kernel,{128,1,1},{128,1,1},
          {gated,out_w,out_s,y_b,ZeArg::u32(inner),ZeArg::u32(s.hidden)}));
      test_ok(projection.add("hc_combine",combine.kernel,{16,4,1},{128,1,1},
          {expected,y_b,ZeArg(low,256*sizeof(float)),ZeArg::u32(s.hidden),ZeArg::u32(4),ZeArg::u32(0)}));
    }
    test_ok(projection.prepare());
    test_ok(batch.prepare());

    std::vector<float> past(size_t(channels)*3), state(size_t(s.value_heads)*width*width);
    for (uint32_t token=0;token<5;++token) {
      const auto x=noise(s.hidden,1.f);
      std::memcpy(x_b.mapped(),x.data(),x.size()*sizeof(float));
      *step.data<uint32_t>()=token;
      const float gates[][4]={{0.f,1.f,-1.f,0.5f},{-120.f,120.f,-84.f,84.f},
                              {-0.03f,-7.f,3.8f,1.9f},{0.7f,-2.f,8.f,-0.5f},{6.f,-4.f,0.2f,-1.3f}};
      std::memcpy(low.data<float>()+256,gates[token],sizeof(gates[token]));
      test_ok(batch.run());
      test_ok(projection.run());
      if (full)
        test_require(std::memcmp(combined.mapped(),expected.mapped(),expected.size())==0,"GDN residual changed");
      test_require(std::memcmp(projected.mapped(),original.mapped(),original.size())==0,"Q5_K projection changed");
      test_require(std::memcmp(small.mapped(),original_rates.mapped(),original_rates.size())==0,"GDN rates changed");

      const auto all=qwen4_test_mul(GgufType::Q5_K,qkv,x,channels+inner);
      const auto rates=qwen4_test_mul(GgufType::Q8_0,beta_alpha,x,2*s.value_heads);
      std::vector<float> m(channels), heads(inner);
      test_ok(ref_conv_step(past,conv,std::span(all).first(channels),m));
      const std::span<float> mv(m);
      for (size_t at=0;at<2*keys;at+=width) ref_l2_norm(mv.subspan(at,width),epsilon);
      for (uint32_t h=0;h<s.value_heads;++h) {
        const size_t key=size_t(h%s.key_heads)*width;
        const float biased=rates[s.value_heads+h]+dt[h];
        const float softplus=biased>20.f?biased:std::log1p(std::exp(biased));
        const auto head=std::span(heads).subspan(h*width,width);
        test_ok(ref_delta_step(std::span(state).subspan(size_t(h)*width*width,width*width),mv.subspan(key,width),
            mv.subspan(keys+key,width),mv.subspan(2*keys+h*width,width),softplus*a[h],1.f/(1.f+std::exp(-rates[h])),head));
        test_ok(ref_rms_norm(head,norm,epsilon));
        for (size_t i=0;i<width;++i) head[i]/=1.f+std::exp(-all[channels+h*width+i]);
      }
      const auto y=qwen4_test_mul(GgufType::Q8_0,out,heads,s.hidden);
      const std::string at=" at token "+std::to_string(token);
      qwen4_test_close("projected"+at,{projected.data<float>(),all.size()},all);
      qwen4_test_close("beta, alpha"+at,{small.data<float>(),rates.size()},rates);
      qwen4_test_close("mixed"+at,{mixed.data<float>(),m.size()},m);
      qwen4_test_close("state"+at,{memory.data<float>(),state.size()},state);
      qwen4_test_close("gated"+at,{gated.data<float>(),heads.size()},heads);
      qwen4_test_close("output"+at,{y_b.data<float>(),y.size()},y);
    }
  }
}
