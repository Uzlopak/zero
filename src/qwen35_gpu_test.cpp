// Each Qwen3.5 kernel against the independent CPU ops, over several tokens.
#include "non_moe_gpu.hpp"
#include "gguf.hpp"
#include "qwen35_gpu.hpp"
#include "q8_codec.hpp"
#include "qwen35_ops.hpp"
#include "draft_length.hpp"
#include "qwen35_step.hpp"
#include "qwen35_screen.hpp"
#include "vk_device.hpp"
#include "specialization_ids.hpp"
#include "test_support.hpp"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <cstring>
#include <random>
#include <vector>

namespace {
using namespace zero;
// Graphs are wider than the live token count; padding rows must not touch state.
constexpr uint32_t kTokens=3, kWidth=5;
struct Step { uint32_t position=0,count=kTokens; float epsilon=1e-6f, rope_base=1e7f; };

std::vector<float> noise(size_t count, uint32_t seed, float scale=1.f) {
  std::mt19937 rng(seed);
  std::uniform_real_distribution<float> uniform(-scale,scale);
  std::vector<float> values(count);
  for (float& v:values) v=uniform(rng);
  return values;
}
Buffer upload(VkDeviceContext& ctx, const std::vector<float>& values) {
  return test_value(kernel_upload(ctx,std::span<const float>(values)));
}
Buffer zeros(VkDeviceContext& ctx, size_t count) { return upload(ctx,std::vector<float>(count,0.f)); }

void close(const Buffer& actual, std::span<const float> expected, const char* what, float limit=2e-4f) {
  const std::span<const float> got(actual.data<float>(),expected.size());
  for (size_t i=0;i<expected.size();++i)
    if (!(std::fabs(got[i]-expected[i])<=limit*std::max(1.f,std::fabs(expected[i])))) {
      std::cerr<<what<<" element "<<i<<": "<<got[i]<<" expected "<<expected[i]<<'\n';
      std::exit(1);
    }
}

void run(KernelBatch& batch) { test_value(batch.prepare()); test_value(batch.run()); }

void norm(VkDeviceContext& ctx, const Buffer& step) {
  constexpr uint32_t width=4096;  // the production hidden size, for register gates
  auto h=noise(kWidth*width,1), delta=noise(kWidth*width,2);
  const auto w=noise(width,3);
  Buffer gh=upload(ctx,h),gd=upload(ctx,delta),gw=upload(ctx,w),y=zeros(ctx,h.size());
  auto batch=test_value(KernelBatch::create(ctx,1));
  test_value(batch.add("norm","qwen35_norm",{kWidth,width,1,1,1},{kWidth,1,1},
      {{0,gd},{1,gw},{3,y,true},{4,gh,true},{10,step}}));
  run(batch);
  for (size_t i=0;i<kTokens*width;++i) h[i]+=delta[i];
  close(gh,h,"residual stream");
  std::vector<float> normalized(h.size(),0.f);
  std::copy_n(h.begin(),kTokens*width,normalized.begin());
  for (uint32_t t=0;t<kTokens;++t) test_value(qwen35_rms_norm(std::span(normalized).subspan(t*width,width),w,1e-6f));
  close(y,normalized,"RMS norm");
}

void last_row(VkDeviceContext& ctx, const Buffer& step) {
  constexpr uint32_t width=4096;
  auto h=noise(kWidth*width,23);
  const auto w=noise(width,24);
  Buffer gh=upload(ctx,h),gw=upload(ctx,w),y=zeros(ctx,2*width);
  auto batch=test_value(KernelBatch::create(ctx,1));
  test_value(batch.add("last norm","qwen35_norm",{kWidth,width,1,1,4},{1,1,1},{{0,gh},{1,gw},{3,y,true},{4,gh},{10,step}}));
  run(batch);
  std::vector<float> want(2*width,0.f);
  std::copy_n(h.begin()+(kTokens-1)*width,width,want.begin());
  test_value(qwen35_rms_norm(std::span(want).first(width),w,1e-6f));
  close(y,want,"last-row norm");
}

void recurrent(VkDeviceContext& ctx, const Buffer& step) {
  constexpr uint32_t width=128,key_heads=2,value_heads=4,heads=2*key_heads+value_heads,channels=heads*width;
  constexpr uint32_t inner=value_heads*width;
  const auto x=noise(kWidth*channels,4), taps=noise(channels*4,5), dt=noise(value_heads,6);
  auto rate=noise(value_heads,7); for (float& v:rate) v=-std::fabs(v);
  const auto alpha=noise(kWidth*value_heads,8), beta=noise(kWidth*value_heads,9);
  const auto w=noise(width,10), z=noise(kWidth*inner,11);
  auto history=noise(channels*3,12), state=noise(value_heads*width*width,13,.05f);
  Buffer gx=upload(ctx,x),gtaps=upload(ctx,taps),ghist=upload(ctx,history),mixed=zeros(ctx,x.size());
  Buffer gdt=upload(ctx,dt),ga=upload(ctx,rate),galpha=upload(ctx,alpha),gbeta=upload(ctx,beta),gstate=upload(ctx,state);
  Buffer out=zeros(ctx,kWidth*inner),gw=upload(ctx,w),gz=upload(ctx,z),normed=zeros(ctx,kWidth*inner);
  auto batch=test_value(KernelBatch::create(ctx,3));
  test_value(batch.add("conv","qwen35_conv",{kWidth,width,heads,2*key_heads,0+1},{heads,1,1},
      {{0,gx},{1,gtaps},{3,mixed,true},{4,ghist,true},{10,step}}));
  test_value(batch.add("gdn","qwen35_gdn",{kWidth,width,value_heads,key_heads,1},{width/16,value_heads,1},
      {{0,mixed},{1,gdt},{2,ga},{3,out,true},{4,gstate,true},{5,galpha},{6,gbeta},{10,step}}));
  test_value(batch.add("gdn out","qwen35_gdn_out",{kWidth,width,value_heads,1,1},{value_heads,kWidth,1},
      {{0,out},{1,gw},{2,gz},{3,normed,true},{10,step}}));
  run(batch);
  std::vector<float> want_mixed(x.size()),want_out(kWidth*inner),want_normed(kWidth*inner);
  for (uint32_t t=0;t<kTokens;++t) {
    const auto m=std::span(want_mixed).subspan(t*channels,channels);
    test_value(qwen35_conv_step(history,taps,std::span(x).subspan(t*channels,channels),m));
    for (uint32_t h=0;h<2*key_heads;++h) qwen35_l2_norm(m.subspan(h*width,width),1e-6f);
    for (uint32_t h=0;h<value_heads;++h) {
      const float biased=alpha[t*value_heads+h]+dt[h];
      const auto o=std::span(want_out).subspan(t*inner+h*width,width);
      test_value(qwen35_delta_step(std::span(state).subspan(h*width*width,width*width),
          m.subspan((h%key_heads)*width,width),m.subspan((key_heads+h%key_heads)*width,width),
          m.subspan((2*key_heads+h)*width,width),std::log1p(std::exp(biased))*rate[h],
          1.f/(1.f+std::exp(-beta[t*value_heads+h])),o));
      const auto n=std::span(want_normed).subspan(t*inner+h*width,width);
      std::ranges::copy(o,n.begin());
      test_value(qwen35_rms_norm(n,w,1e-6f));
      for (uint32_t i=0;i<width;++i) {
        const float gate=z[t*inner+h*width+i];
        n[i]*=gate/(1.f+std::exp(-gate));
      }
    }
  }
  close(mixed,want_mixed,"convolution");
  close(ghist,history,"convolution history");
  close(out,want_out,"delta rule");
  close(gstate,state,"delta-rule state");
  close(normed,want_normed,"gated head norm");
  // Deferred run: same outputs, no state change. Committing two of the three
  // tokens then equals processing exactly those two.
  const auto old_history=noise(channels*3,12), old_state=noise(value_heads*width*width,13,.05f);
  Buffer dhist=upload(ctx,old_history),dstate=upload(ctx,old_state),dmixed=zeros(ctx,x.size());
  Buffer dout=zeros(ctx,kWidth*inner),deltas=zeros(ctx,kWidth*inner);
  auto verify=test_value(KernelBatch::create(ctx,2));
  test_value(verify.add("conv","qwen35_conv",{kWidth,width,heads,2*key_heads,1+2},{heads,1,1},
      {{0,gx},{1,gtaps},{3,dmixed,true},{4,dhist,true},{10,step}}));
  test_value(verify.add("gdn","qwen35_gdn",{kWidth,width,value_heads,key_heads,1+2},{width/16,value_heads,1},
      {{0,dmixed},{1,gdt},{2,ga},{3,dout,true},{4,dstate,true},{5,galpha},{6,gbeta},{7,deltas,true},{10,step}}));
  run(verify);
  close(dhist,old_history,"deferred convolution history",0.f);
  close(dstate,old_state,"deferred delta-rule state",0.f);
  close(dmixed,want_mixed,"deferred convolution");
  close(dout,want_out,"deferred delta rule");
  constexpr uint32_t accepted=2;
  const Step two{0,accepted,1e-6f,1e7f};
  Buffer commit_step=test_value(kernel_upload(ctx,std::span<const Step>(&two,1)));
  auto commit=test_value(KernelBatch::create(ctx,2));
  test_value(commit.add("conv commit","qwen35_conv_commit",{kWidth,width,heads,1,1},{channels/128,1,1},
      {{0,gx},{4,dhist,true},{10,commit_step}}));
  test_value(commit.add("gdn commit","qwen35_gdn_commit",{kWidth,width,value_heads,key_heads,1},
      {width/8,value_heads,1},{{0,dmixed},{1,gdt},{2,ga},{4,dstate,true},{5,galpha},{6,gbeta},{7,deltas},{10,commit_step}}));
  run(commit);
  auto h2=old_history, s2=old_state;
  std::vector<float> m2(channels), o2(width);
  for (uint32_t t=0;t<accepted;++t) {
    test_value(qwen35_conv_step(h2,taps,std::span(x).subspan(t*channels,channels),m2));
    const std::span<float> m(m2);
    for (uint32_t h=0;h<2*key_heads;++h) qwen35_l2_norm(m.subspan(h*width,width),1e-6f);
    for (uint32_t h=0;h<value_heads;++h)
      test_value(qwen35_delta_step(std::span(s2).subspan(h*width*width,width*width),
          m.subspan((h%key_heads)*width,width),m.subspan((key_heads+h%key_heads)*width,width),
          m.subspan((2*key_heads+h)*width,width),std::log1p(std::exp(alpha[t*value_heads+h]+dt[h]))*rate[h],
          1.f/(1.f+std::exp(-beta[t*value_heads+h])),o2));
  }
  close(dhist,h2,"committed convolution history");
  close(dstate,s2,"committed delta-rule state");
}

void feed_forward(VkDeviceContext& ctx, const Buffer& step) {
  constexpr uint32_t n=384;
  const auto g=noise(kWidth*n,14,4), u=noise(kWidth*n,15);
  Buffer gg=upload(ctx,g),gu=upload(ctx,u),y=zeros(ctx,g.size());
  auto batch=test_value(KernelBatch::create(ctx,1));
  test_value(batch.add("swiglu","qwen35_swiglu",{kWidth,1,n,1,1},{2,1,1},{{0,gg},{1,gu},{3,y,true},{10,step}}));
  run(batch);
  std::vector<float> want(g.size());
  for (size_t i=0;i<kTokens*n;++i) want[i]=g[i]/(1.f+std::exp(-g[i]))*u[i];
  close(y,want,"SwiGLU");
}

// Keys are split into `segments` runs of 64-key chunks that a second kernel
// merges. `first` places the live rows deep enough to cross chunks and segments.
void attention(VkDeviceContext& ctx, uint32_t heads, uint32_t first, uint32_t segments) {
  constexpr uint32_t d=256,kv=2,rope=64;
  const uint32_t positions=first+kWidth;
  const Step at{first,kTokens,1e-6f,1e7f};
  Buffer step=test_value(kernel_upload(ctx,std::span<const Step>(&at,1)));
  const auto qg=noise(kWidth*heads*2*d,16), k=noise(kWidth*kv*d,17), v=noise(kWidth*kv*d,18);
  const auto qw=noise(d,19), kw=noise(d,20);
  auto keys=noise(size_t(positions)*kv*d,21,.25f), values=noise(size_t(positions)*kv*d,22);
  Buffer gqg=upload(ctx,qg),gk=upload(ctx,k),gv=upload(ctx,v),gqw=upload(ctx,qw),gkw=upload(ctx,kw);
  Buffer gkeys=upload(ctx,keys),gvalues=upload(ctx,values),q=zeros(ctx,kWidth*heads*d),y=zeros(ctx,kWidth*heads*d);
  Buffer parts=zeros(ctx,size_t(kWidth)*heads*segments*(d+2));
  auto batch=test_value(KernelBatch::create(ctx,3));
  test_value(batch.add("prep","qwen35_attn_prep",{kWidth,d,heads,kv,rope},{heads+kv,kWidth,1},
      {{0,gqg},{1,gqw},{2,gkw},{3,q,true},{4,gk},{5,gv},{6,gkeys,true},{7,gvalues,true},{10,step}}));
  test_value(batch.add("attention","qwen35_attn",{kWidth,d,heads,kv,1},{kWidth,kv,segments},
      {{0,q},{3,parts,true},{6,gkeys},{7,gvalues},{10,step}}));
  test_value(batch.add("merge","qwen35_attn_merge",{kWidth,d,heads,kv,segments},{heads,kWidth,1},
      {{0,parts},{1,gqg},{3,y,true},{10,step}}));
  run(batch);
  std::vector<float> want_q(kWidth*heads*d),want(kWidth*heads*d,0.f);
  for (uint32_t t=0;t<kTokens;++t) {
    for (uint32_t h=0;h<heads;++h) {
      const auto head=std::span(want_q).subspan((t*heads+h)*d,d);
      std::copy_n(qg.begin()+(t*heads+h)*2*d,d,head.begin());
      test_value(qwen35_rms_norm(head,qw,1e-6f));
      test_value(qwen35_rope(head,first+t,rope,1e7f));
    }
    for (uint32_t h=0;h<kv;++h) {
      const auto head=std::span(keys).subspan(size_t((first+t)*kv+h)*d,d);
      std::copy_n(k.begin()+(t*kv+h)*d,d,head.begin());
      test_value(qwen35_rms_norm(head,kw,1e-6f));
      test_value(qwen35_rope(head,first+t,rope,1e7f));
      std::copy_n(v.begin()+(t*kv+h)*d,d,values.begin()+size_t((first+t)*kv+h)*d);
    }
  }
  close(q,want_q,"rotary query");
  close(gkeys,keys,"key cache");
  close(gvalues,values,"value cache");
  for (uint32_t t=0;t<kTokens;++t) {
    const size_t count=size_t(first+t+1)*kv*d;
    const auto out=std::span(want).subspan(t*heads*d,heads*d);
    test_value(qwen35_attend(std::span(want_q).subspan(t*heads*d,heads*d),std::span(keys).first(count),
        std::span(values).first(count),heads,kv,d,out));
    for (uint32_t i=0;i<heads*d;++i) out[i]/=1.f+std::exp(-qg[(t*heads+i/d)*2*d+d+i%d]);
  }
  close(y,want,"gated attention",1e-3f);  // padding rows stay zero
  if (segments==1) {
    // Two tokens per workgroup share each key and value read, with the same arithmetic.
    Buffer parts2=zeros(ctx,size_t(kWidth)*heads*(d+2)),y2=zeros(ctx,kWidth*heads*d);
    auto pairs=test_value(KernelBatch::create(ctx,2));
    test_value(pairs.add("attention pairs","qwen35_attn",{kWidth,d,heads,kv,2},{(kWidth+1)/2,kv,1},
        {{0,q},{3,parts2,true},{6,gkeys},{7,gvalues},{10,step}}));
    test_value(pairs.add("merge pairs","qwen35_attn_merge",{kWidth,d,heads,kv,1},{heads,kWidth,1},
        {{0,parts2},{1,gqg},{3,y2,true},{10,step}}));
    run(pairs);
    test_require(std::memcmp(y.data<float>(),y2.data<float>(),y.size())==0,"paired attention differs from one token per group");
  }
  if (segments==1) {
    Buffer parts4=zeros(ctx,size_t(kWidth)*heads*(d+2)),y4=zeros(ctx,kWidth*heads*d);
    auto quads=test_value(KernelBatch::create(ctx,2));
    test_value(quads.add("attention quads","qwen35_attn",{kWidth,d,heads,kv,4},{(kWidth+3)/4,kv,1},
        {{0,q},{3,parts4,true},{6,gkeys},{7,gvalues},{10,step}}));
    test_value(quads.add("merge quads","qwen35_attn_merge",{kWidth,d,heads,kv,1},{heads,kWidth,1},
        {{0,parts4},{1,gqg},{3,y4,true},{10,step}}));
    run(quads);
    test_require(std::memcmp(y.data<float>(),y4.data<float>(),y.size())==0,"four-token attention differs from one token per group");
  }
}

// The draft step's glue: join, store, carry and the accept decision.
void draft_glue(VkDeviceContext& ctx) {
  constexpr uint32_t width=4096, vocab=16, rows=4, live=3, blocks=width/32;
  const Step three{7,live,1e-6f,1e7f};  // live rows; also pending + two drafts
  Buffer step=test_value(kernel_upload(ctx,std::span<const Step>(&three,1)));
  // Q8_0 embedding rows split into payload and FP16 scales (0.5 or 1).
  std::mt19937 rng(40);
  std::vector<uint32_t> payload(size_t(vocab)*width/4), scales((size_t(vocab)*blocks+1)/2);
  std::vector<float> table(size_t(vocab)*width);
  auto* bytes=reinterpret_cast<int8_t*>(payload.data());
  for (size_t i=0;i<table.size();++i) {
    bytes[i]=int8_t(int(rng()%255)-127);
    const size_t block=i/32;
    const float scale=block%3?0.5f:1.f;
    scales[block/2]|=uint32_t(block%3?0x3800:0x3c00)<<(16*(block&1));
    table[i]=scale*float(bytes[i]);
  }
  const auto enorm=noise(width,41), hnorm=noise(width,42), hidden=noise(rows*width,43), carried=noise(width,44);
  const std::vector<uint32_t> ids{0,0,0,0, 99,5,2,11};
  Buffer gp=test_value(kernel_upload<uint32_t>(ctx,payload)),gs=test_value(kernel_upload<uint32_t>(ctx,scales));
  Buffer gi=test_value(kernel_upload<uint32_t>(ctx,ids)),ge=upload(ctx,enorm),gh=upload(ctx,hnorm);
  Buffer states=upload(ctx,hidden),carry=upload(ctx,carried);
  for (uint32_t mode:{0u,1u}) {
    Buffer joined=zeros(ctx,rows*2*width);
    auto batch=test_value(KernelBatch::create(ctx,1));
    // Token IDs start one slot in; mode 0 takes row 0's state from the carry.
    test_value(batch.add("join","qwen35_draft",{rows,width,vocab,2,mode<<2},{rows,1,1},
        {{0,gi},{1,gp},{2,gs},{3,joined,true},{4,ge},{5,gh},{6,carry},{7,states},{10,step}}));
    for (const auto& m:batch.measurements())
      test_require(!m.diagnostics.spills && !m.diagnostics.fills,"draft join spilled");
    run(batch);
    std::vector<float> want(rows*2*width,0.f);
    for (uint32_t t=0;t<live;++t) {
      const auto e=std::span(want).subspan(t*2*width,width), s=std::span(want).subspan(t*2*width+width,width);
      std::copy_n(table.begin()+ids[5+t]*width,width,e.begin());
      const float* from=mode?hidden.data()+t*width:t?hidden.data()+(t-1)*width:carried.data();
      std::copy_n(from,width,s.begin());
      test_value(qwen35_rms_norm(e,enorm,1e-6f));
      test_value(qwen35_rms_norm(s,hnorm,1e-6f));
    }
    close(joined,want,mode?"draft join from rows":"draft join from carry");
  }
  // Store a proposal into the ID list, then keep the last live row.
  const int32_t picked=13;
  Buffer result=test_value(kernel_upload(ctx,std::span<const int32_t>(&picked,1)));
  auto batch=test_value(KernelBatch::create(ctx,2));
  test_value(batch.add("store","qwen35_draft",{1,width,vocab,3,1},{1,1,1},{{0,gi,true},{8,result}}));
  test_value(batch.add("keep","qwen35_draft",{1,width,vocab,1,2},{(width+127)/128,1,1},
      {{6,carry,true},{7,states},{10,step}}));
  run(batch);
  test_require(gi.data<uint32_t>()[6]==13 && gi.data<uint32_t>()[5]==5,"stored proposal");
  close(carry,std::span(hidden).subspan((live-1)*width,width),"carried row",0.f);
  // The decision: proposals ids[5..] against the checked tokens, `tokens-1` drafts.
  for (const auto& [checked,good]:{std::pair{std::array<int32_t,4>{5,2,8,1},1u},
       std::pair{std::array<int32_t,4>{4,2,11,1},0u},
       std::pair{std::array<int32_t,4>{5,13,11,1},2u}, std::pair{std::array<int32_t,4>{5,13,8,1},2u}}) {
    const std::vector<uint32_t> proposals{0,0,0,0, 99,5,13,11};
    Buffer gids=test_value(kernel_upload<uint32_t>(ctx,proposals));
    Buffer results=test_value(kernel_upload(ctx,std::span<const int32_t>(checked)));
    Buffer commit=zeros(ctx,4),catchup=zeros(ctx,4);
    auto decide=test_value(KernelBatch::create(ctx,1));
    test_value(decide.add("decide","qwen35_draft",{rows,width,vocab,1,3},{1,1,1},
        {{0,gids},{8,results},{9,commit,true},{10,step},{11,catchup,true}}));
    run(decide);
    const uint32_t expected=good;
    const auto* c=commit.data<Step>(); const auto* d=catchup.data<Step>();
    test_require(c->position==7 && c->count==expected+1 && d->position==8 && d->count==expected &&
        c->epsilon==1e-6f && d->rope_base==1e7f,"accept decision");
  }
}

// The BF16 prompt multiply against FP32 sums. Token tiles are dispatch x; the
// two grid extents differ so a transposed grid fails.
void bf16_dense(VkDeviceContext& ctx) {
  test_require(ctx.xmx_bfloat16_supported() && ctx.xmx_anv_accumulator_layout(),"BF16 matrix units unavailable");
  constexpr uint32_t m=40, live=35, k=96, n=320, blocks=k/32, q8=uint32_t(GgufType::Q8_0);
  const Step at{0,live,0.f,0.f};
  Buffer step=test_value(kernel_upload(ctx,std::span<const Step>(&at,1)));
  const auto x=noise(size_t(m)*k,50,3.f);
  std::mt19937 rng(51);
  std::vector<int8_t> w(size_t(n)*k);
  for (auto& v:w) v=int8_t(int(rng()%255)-127);
  std::vector<uint32_t> payload(w.size()/4), scales((size_t(n)*blocks+1)/2);
  std::memcpy(payload.data(),w.data(),w.size());
  std::vector<float> ws(size_t(n)*blocks);
  for (size_t i=0;i<ws.size();++i) {
    ws[i]=i%3?0.5f:1.f;  // FP16 0x3800 and 0x3c00
    scales[i/2]|=uint32_t(i%3?0x3800:0x3c00)<<(16*(i&1));
  }
  Buffer gx=upload(ctx,x),y=zeros(ctx,size_t(m)*n),pack=zeros(ctx,m+3ull*m*k/2);
  Buffer gw=test_value(kernel_upload(ctx,std::span<const uint32_t>(payload)));
  Buffer gs=test_value(kernel_upload(ctx,std::span<const uint32_t>(scales)));
  constexpr uint32_t rows=(n+INKLING_DENSE_XMX_ROWS-1)/INKLING_DENSE_XMX_ROWS;
  constexpr uint32_t tokens=(m+INKLING_DENSE_XMX_TOKENS-1)/INKLING_DENSE_XMX_TOKENS;
  auto batch=test_value(KernelBatch::create(ctx,3));
  test_value(batch.add("pack","dense_input_pack",{m,k,1,1,q8},{m,1,1},{{0,gx},{10,step},{15,pack,true}}));
  test_value(batch.add("bf16","dense_prefill_xmx",{m,k,n,1,q8},{tokens,rows,1},
      {{1,gw},{2,gs},{3,y,true},{10,step},{15,pack}}));
  run(batch);
  std::vector<float> want(size_t(m)*n,0.f);
  for (uint32_t t=0;t<live;++t) for (uint32_t r=0;r<n;++r) for (uint32_t i=0;i<k;++i)
    want[size_t(t)*n+r]+=x[size_t(t)*k+i]*float(w[size_t(r)*k+i])*ws[size_t(r)*blocks+i/32];
  close(y,want,"BF16 dense",1e-3f);
}

// One int8 activation plane (a max/127 scale per K32 block) against Q8 weights.
void int8_dense(VkDeviceContext& ctx) {
  test_require(ctx.xmx_int8_supported() && ctx.xmx_anv_accumulator_layout(),"int8 matrix units unavailable");
  constexpr uint32_t m=40, live=35, k=128, n=72, blocks=k/32;  // k is a multiple of 64: the kernel takes two blocks per pass
  const Step at{0,live,0.f,0.f};
  Buffer step=test_value(kernel_upload(ctx,std::span<const Step>(&at,1)));
  const auto x=noise(size_t(m)*k,30,3.f);
  std::mt19937 rng(31);
  std::vector<int8_t> w(size_t(n)*k);
  for (auto& v:w) v=int8_t(int(rng()%255)-127);
  std::vector<uint32_t> payload(w.size()/4), scales((size_t(n)*blocks+1)/2);
  std::memcpy(payload.data(),w.data(),w.size());
  std::vector<float> ws(size_t(n)*blocks);
  for (size_t i=0;i<ws.size();++i) {
    ws[i]=i%3?0.5f:1.f;  // FP16 0x3800 and 0x3c00
    scales[i/2]|=uint32_t(i%3?0x3800:0x3c00)<<(16*(i&1));
  }
  Buffer gx=upload(ctx,x),y=zeros(ctx,size_t(m)*n),pack=zeros(ctx,size_t(m)*(blocks+k/4));
  Buffer gw=test_value(kernel_upload(ctx,std::span<const uint32_t>(payload)));
  Buffer gs=test_value(kernel_upload(ctx,std::span<const uint32_t>(scales)));
  auto batch=test_value(KernelBatch::create(ctx,2));
  test_value(batch.add("pack","qwen35_q8_pack",{m,k,1,1,1},{(m*blocks+127)/128,1,1},
      {{0,gx},{3,pack,true},{10,step}}));
  test_value(batch.add("int8","qwen35_q8_xmx",{m,k,n,1,1},{(m+15)/16,(n+63)/64,1},
      {{0,pack},{1,gw},{2,gs},{3,y,true},{10,step}}));
  run(batch);
  std::vector<float> want(size_t(m)*n);
  for (uint32_t t=0;t<live;++t) for (uint32_t b=0;b<blocks;++b) {
    float peak=0.f;
    for (uint32_t i=0;i<32;++i) peak=std::max(peak,std::fabs(x[size_t(t)*k+b*32+i]));
    const float scale=peak/127.f;
    int32_t q[32];
    for (uint32_t i=0;i<32;++i) q[i]=int32_t(std::nearbyint(x[size_t(t)*k+b*32+i]/scale));
    for (uint32_t r=0;r<n;++r) {
      int32_t sum=0;
      for (uint32_t i=0;i<32;++i) sum+=q[i]*w[size_t(r)*k+b*32+i];
      want[size_t(t)*n+r]+=float(sum)*(scale*ws[size_t(r)*blocks+b]);
    }
  }
  close(y,want,"int8 dense",1e-4f);
}

// The draft screen kernels against the CPU reference and the exact Q8_0 head.
void draft_screen(VkDeviceContext& ctx, const Buffer& step) {
  test_require(ctx.integer_dot_supported(),"integer dot products unavailable");
  constexpr uint32_t k=2048, rows=200, hit=173, blocks=k/32, tiles=(rows+15)/16, margin=5;
  std::mt19937 rng(51);
  const auto x=noise(k,50,1.f);
  std::vector<uint8_t> raw(size_t(rows)*blocks*34);
  for (size_t b=0;b<size_t(rows)*blocks;++b) {
    const uint16_t scale=b%3?0x2000:0x2200;  // small FP16 steps
    std::memcpy(raw.data()+b*34,&scale,2);
    for (uint32_t i=0;i<32;++i) raw[b*34+2+i]=uint8_t(int8_t(int(rng()%255)-127));
  }
  for (uint32_t i=0;i<k;++i)
    raw[size_t(hit)*blocks*34+i/32*34+2+i%32]=uint8_t(int8_t(std::nearbyint(x[i]*127.f)));
  const auto packed=test_value(pack_q8_rows(raw));
  Buffer gx=upload(ctx,x);
  Buffer gw=test_value(kernel_upload(ctx,std::span<const uint32_t>(packed.payload)));
  Buffer gs=test_value(kernel_upload(ctx,std::span<const uint32_t>(packed.scales)));
  Buffer codes=zeros(ctx,size_t(tiles)*blocks*32), steps=zeros(ctx,size_t(tiles)*blocks*8);
  Buffer activation=zeros(ctx,blocks+k/4), approx=zeros(ctx,rows), exact=zeros(ctx,rows);
  Buffer partials=zeros(ctx,2), coarse=zeros(ctx,1), result=zeros(ctx,1), one=zeros(ctx,4);
  auto batch=test_value(KernelBatch::create(ctx,8));
  test_value(batch.add("screen pack","qwen35_screen_pack",{1,k,rows,1,1},{blocks*8/128,tiles,1},
      {{1,gw},{2,gs},{3,codes,true},{4,steps,true}}));
  test_value(batch.add("pack","qwen35_q8_pack",{1,k,1,1,1},{1,1,1},{{0,gx},{3,activation,true},{10,step}}));
  test_value(batch.add("screen","qwen35_screen",{1,k,rows,1,1},{(tiles+7)/8,1,1},
      {{0,activation},{1,codes},{2,steps},{3,approx,true}}));
  const auto argmax=[&](const Buffer& from, const Buffer& into) {
    test_value(batch.add("partials","inkling_greedy",{1,rows,rows,1,0},{1,1,1},{{0,from},{1,partials,true},{10,one}}));
    test_value(batch.add("merge","inkling_greedy",{1,rows,rows,1,1},{1,1,1},{{1,partials},{2,into,true},{10,one}}));
  };
  argmax(approx,coarse);
  test_value(batch.add("rescore","qwen35_screen_rescore",{1,k,rows,margin,1},{(rows+7)/8,1,1},
      {{0,gx},{1,gw},{2,gs},{3,exact,true},{4,approx},{5,coarse}}));
  argmax(exact,result);
  for (const auto& m:batch.measurements())
    test_require(!m.diagnostics.spills && !m.diagnostics.fills,"draft screen spilled");
  run(batch);
  std::vector<float> want(rows);
  test_value(qwen35_screen_scores(raw,x,want));
  close(approx,want,"screen scores",2e-3f);
  test_require(coarse.data<int32_t>()[0]==int32_t(hit),"screen argmax");
  uint32_t kept=0;
  for (uint32_t r=0;r<rows;++r) {
    const float got=exact.data<float>()[r];
    const bool keep=approx.data<float>()[r]>=approx.data<float>()[hit]-float(margin);
    if (!keep) { test_require(std::isinf(got) && got<0.f,"screened row not masked"); continue; }
    ++kept;
    const float full=test_value(q8_dot_row(std::span<const uint8_t>(raw).subspan(size_t(r)*blocks*34,blocks*34),x));
    test_require(std::fabs(got-full)<=1e-4f*std::max(1.f,std::fabs(full)),"rescored logit");
  }
  test_require(kept>=1 && kept<rows,"screen kept everything or nothing");
  test_require(result.data<int32_t>()[0]==int32_t(hit),"rescored argmax");
}


// Draft stopping: the proposal's probability, the gate over the next step's
// dispatches and the minimum draft length.
void draft_gate(VkDeviceContext& ctx) {
  constexpr uint32_t rows=3000, width=128, tiles=(rows+1023)/1024;
  auto approx=noise(rows,70,3.f);
  std::vector<float> exact(rows,-INFINITY);
  exact[1234]=9.f; exact[2000]=7.f;  // rescored rows replace their screen scores
  double total=0.0;
  for (uint32_t r=0;r<rows;++r) total+=std::exp(double(std::isfinite(exact[r])?exact[r]:approx[r])-9.0);
  const float probability=float(1.0/total);
  Buffer ga=upload(ctx,approx), ge=upload(ctx,exact);
  const int32_t best_row=1234;
  Buffer best=test_value(kernel_upload(ctx,std::span<const int32_t>(&best_row,1)));
  Buffer from=upload(ctx,noise(width,71));
  const Step one{0,1,0.f,0.f};
  Buffer live=test_value(kernel_upload(ctx,std::span<const Step>(&one,1)));
  for (const bool stop:{false,true}) {
    Buffer partials=zeros(ctx,tiles), carry=zeros(ctx,width), verify=zeros(ctx,4), ids=zeros(ctx,8);
    auto gate=test_value(KernelGate::create(ctx));
    Qwen35DraftGate state{};
    state.p_min=stop?probability*1.01f:probability*0.99f;
    state.n_min=1;
    Buffer gs=test_value(kernel_upload(ctx,std::span<const Qwen35DraftGate>(&state,1)));
    auto batch=test_value(KernelBatch::create(ctx,4));
    const auto pass=[&](const char* name, uint32_t mode, uint32_t grid) {
      test_value(batch.add(name,"qwen35_draft_gate",{1,KernelGate::kSlots,rows,1,mode},{grid,1,1},
          {{0,ga},{1,ge},{2,best},{3,partials,true},{4,gs,true},{5,gate.args,true},{6,gate.grids},
           {7,verify,true},{8,ids,true}}));
    };
    pass("probability",0,tiles);
    pass("decide",1,1);
    batch.set_gate(&gate);
    test_value(batch.add("gated copy","qwen35_draft",{1,width,rows,1,2},{1,1,1},
        {{6,carry,true},{7,from},{10,live}}));
    batch.set_gate(nullptr);
    pass("finish",2,1);
    for (const auto& m:batch.measurements())
      test_require(!m.diagnostics.spills && !m.diagnostics.fills,"draft gate spilled");
    run(batch);
    const auto& after=*gs.data<Qwen35DraftGate>();
    test_require(std::fabs(after.probability[0]-probability)<=1e-3f*probability,"draft probability");
    test_require(after.count==(stop?0u:1u) && after.stopped==(stop?1u:0u),"draft gate decision");
    test_require(verify.data<uint32_t>()[1]==after.count+1 && ids.data<uint32_t>()[1]==after.count+1,
        "draft row count");
    test_require((carry.data<float>()[5]==from.data<float>()[5])!=stop,"gated dispatch");
  }
  // A draft shorter than the minimum is dropped.
  Qwen35DraftGate state{};
  state.count=2; state.n_min=3;
  Buffer gs=test_value(kernel_upload(ctx,std::span<const Qwen35DraftGate>(&state,1)));
  Buffer partials=zeros(ctx,tiles), verify=zeros(ctx,4), ids=zeros(ctx,8);
  auto gate=test_value(KernelGate::create(ctx));
  auto batch=test_value(KernelBatch::create(ctx,1));
  test_value(batch.add("finish","qwen35_draft_gate",{1,KernelGate::kSlots,rows,1,2},{1,1,1},
      {{0,ga},{1,ge},{2,best},{3,partials,true},{4,gs,true},{5,gate.args,true},{6,gate.grids},
       {7,verify,true},{8,ids,true}}));
  run(batch);
  test_require(verify.data<uint32_t>()[1]==1 && ids.data<uint32_t>()[1]==1,"minimum draft length");
}

// Many tokens through the delta rule alone: several staging tiles and a ragged tail.
void gdn_tiles(VkDeviceContext& ctx) {
  constexpr uint32_t width=128,key_heads=2,value_heads=4,heads=2*key_heads+value_heads,channels=heads*width;
  constexpr uint32_t inner=value_heads*width,tokens=37,batch=40;
  auto x=noise(batch*channels,31,.5f);
  const auto dt=noise(value_heads,32);
  auto rate=noise(value_heads,33); for (float& v:rate) v=-std::fabs(v);
  const auto alpha=noise(batch*value_heads,34), beta=noise(batch*value_heads,35);
  auto state=noise(value_heads*width*width,36,.05f);
  const Step live{0,tokens,1e-6f,1e7f};
  Buffer step=test_value(kernel_upload(ctx,std::span<const Step>(&live,1)));
  Buffer gx=upload(ctx,x),gdt=upload(ctx,dt),ga=upload(ctx,rate),galpha=upload(ctx,alpha),gbeta=upload(ctx,beta);
  Buffer gstate=upload(ctx,state),out=zeros(ctx,batch*inner);
  auto kernels=test_value(KernelBatch::create(ctx,1));
  test_value(kernels.add("gdn tiles","qwen35_gdn",{batch,width,value_heads,key_heads,1},{width/16,value_heads,1},
      {{0,gx},{1,gdt},{2,ga},{3,out,true},{4,gstate,true},{5,galpha},{6,gbeta},{10,step}}));
  run(kernels);
  std::vector<float> want(tokens*inner);
  for (uint32_t t=0;t<tokens;++t) {
    const auto m=std::span(x).subspan(t*channels,channels);
    for (uint32_t h=0;h<value_heads;++h)
      test_value(qwen35_delta_step(std::span(state).subspan(h*width*width,width*width),
          m.subspan((h%key_heads)*width,width),m.subspan((key_heads+h%key_heads)*width,width),
          m.subspan((2*key_heads+h)*width,width),std::log1p(std::exp(alpha[t*value_heads+h]+dt[h]))*rate[h],
          1.f/(1.f+std::exp(-beta[t*value_heads+h])),std::span(want).subspan(t*inner+h*width,width)));
  }
  close(out,want,"delta rule over tiles");
  close(gstate,state,"delta-rule state over tiles");
  for (size_t i=tokens*inner;i<batch*inner;++i) test_require(out.data<float>()[i]==0.f,"padding rows written");
}
// SwiGLU folded into the activation pack gives the packed words of the two kernels run in turn.
void swiglu_pack(VkDeviceContext& ctx) {
  constexpr uint32_t m=40, live=35, k=1024, blocks=k/32;
  const Step at{0,live,0.f,0.f};
  Buffer step=test_value(kernel_upload(ctx,std::span<const Step>(&at,1)));
  Buffer gate=upload(ctx,noise(size_t(m)*k,60,4.f)), up=upload(ctx,noise(size_t(m)*k,61,2.f));
  Buffer act=zeros(ctx,size_t(m)*k), separate=zeros(ctx,size_t(m)*(blocks+k/4)), fused=zeros(ctx,size_t(m)*(blocks+k/4));
  auto unfused=test_value(KernelBatch::create(ctx,2));
  test_value(unfused.add("swiglu","qwen35_swiglu",{m,1,k,1,1},{(m*k+127)/128,1,1},
      {{0,gate},{1,up},{3,act,true},{10,step}}));
  test_value(unfused.add("pack","qwen35_q8_pack",{m,k,1,1,1},{(m*blocks+127)/128,1,1},{{0,act},{3,separate,true},{10,step}}));
  run(unfused);
  auto folded=test_value(KernelBatch::create(ctx,1));
  test_value(folded.add("swiglu pack","qwen35_q8_pack",{m,k,1,1,3},{(m*blocks+127)/128,1,1},
      {{0,gate},{1,up},{3,fused,true},{10,step}}));
  for (const auto& measurement:folded.measurements())
    test_require(!measurement.diagnostics.spills && !measurement.diagnostics.fills,"swiglu pack spilled");
  run(folded);
  test_require(std::memcmp(separate.data<uint32_t>(),fused.data<uint32_t>(),separate.size())==0,
      "folded SwiGLU pack differs from SwiGLU then pack");
}

// The host opens and closes a gate between submissions of one recording.
void host_gate(VkDeviceContext& ctx) {
  constexpr uint32_t rows=3000, width=128;
  Buffer from=upload(ctx,noise(width,71)), carry=zeros(ctx,width);
  const Step one{0,1,0.f,0.f};
  Buffer live=test_value(kernel_upload(ctx,std::span<const Step>(&one,1)));
  auto gate=test_value(KernelGate::create(ctx));
  auto batch=test_value(KernelBatch::create(ctx,1));
  batch.set_gate(&gate);
  test_value(batch.add("gated copy","qwen35_draft",{1,width,rows,1,2},{1,1,1},{{6,carry,true},{7,from},{10,live}}));
  batch.set_gate(nullptr);
  test_value(batch.prepare());
  gate.close();
  test_value(batch.run());
  test_require(carry.data<float>()[5]!=from.data<float>()[5],"closed gate ran");
  gate.open();
  test_value(batch.run());
  test_require(carry.data<float>()[5]==from.data<float>()[5],"open gate skipped");
  gate.close();
  std::fill_n(carry.data<float>(),width,0.f);
  test_value(batch.run());
  test_require(carry.data<float>()[5]!=from.data<float>()[5],"reclosed gate ran");
}
}

int main() {
  test_require(Qwen35Options{}.int8,"Qwen3.5 prompts default to int8");
  test_require(test_value(parse_draft_length("1"))==1 && test_value(parse_draft_length("7"))==7,"draft length");
  for (const char* bad:{"0","8","-1","3x",""}) test_require(!parse_draft_length(bad),"accepted a bad draft length");
  test_require(test_value(parse_draft_minimum("0"))==0 && test_value(parse_draft_probability("0.75"))==0.75f,"draft limits");
  for (const char* bad:{"1.5","-0.1","nan","x",""}) test_require(!parse_draft_probability(bad),"accepted a bad probability");
  auto context=test_value(VkDeviceContext::create(false));
  const Step first{};
  Buffer step=test_value(kernel_upload(context,std::span<const Step>(&first,1)));
  norm(context,step); last_row(context,step); recurrent(context,step); feed_forward(context,step);
  attention(context,4,13,1); attention(context,4,62,1); attention(context,4,63,1); attention(context,8,13,1); attention(context,8,63,1); attention(context,8,13,5); attention(context,8,300,3); attention(context,4,1000,16);
  draft_glue(context); int8_dense(context); bf16_dense(context);
  draft_screen(context,step);
  host_gate(context);
  swiglu_pack(context);
  gdn_tiles(context);
  draft_gate(context);
  return 0;
}
