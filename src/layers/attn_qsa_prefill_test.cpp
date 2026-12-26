// Sparse prompt attention in one kernel must write the scales and tiles of attn_qsa_nvfp4 followed by attn_merge_q16_compact.
#include "layers/attn_policy.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <numeric>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: attn_qsa_prefill_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const auto load=[&](const char* name) { return test_value(Qwen4ZeKernel::load(c,argv[1],name)); };
  const auto qsa=load("attn_qsa_nvfp4"), merge=load("attn_merge_q16_compact"), fused=load("attn_qsa_prefill_nvfp4");
  const auto info=fused.kernel.info();
  test_require(info.registers==256 && info.subgroup_size==8 && !info.spill_bytes && !info.private_bytes,"unexpected sparse attention resources");
  std::mt19937 rng(31);
  const auto device=[&](const auto& data) {
    auto b=test_value(ZeBuffer::create(c,data.size()*4,ZeMemory::device));
    test_ok(c.copy(b.mapped(),data.data(),data.size()*4));
    return b;
  };
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  constexpr uint32_t kept=qwen4_attn_qsa_blocks, width=qwen4_qsa_row(kept), runs=qwen4_attn_segments;
  struct Shape { uint32_t position, tokens, kv, first, m; };
  // A slice that starts to select on its way, lists of 2,048 to 2,051 keys (one or two chunks a run), short lists, one key head,
  // slices inside a wider chunk.
  for (const auto s:{Shape{2044,12,2,8,24},Shape{3841,40,2,216,256},Shape{57,16,2,0,16},Shape{6000,8,1,0,8}}) {
    const uint32_t heads=8*s.kv, blocks=8*heads, rows=s.position+s.tokens;
    const auto cache=[&] {
      std::vector<uint32_t> words(size_t(rows)*s.kv*36);
      auto* p=reinterpret_cast<uint8_t*>(words.data());
      for (size_t r=0;r<size_t(rows)*s.kv;++r)
        for (size_t i=0;i<144;++i) p[r*144+i]=uint8_t(i<128?rng():r%9?24+rng()%24:rng()%127);
      return device(words);
    };
    const auto q=device(qwen4_test_noise(rng,size_t(s.tokens)*heads*256,1.f)), keys=cache(), values=cache();
    auto gate=qwen4_test_noise(rng,size_t(s.tokens)*heads*512,2.f);
    std::fill_n(gate.begin()+256,32,-1000.f);  // a closed block: scale and codes 0
    const auto qg=device(gate);
    // As qsa_select writes them; what lies behind a list must not matter.
    std::vector<uint32_t> cells(size_t(s.tokens)*width,0xFFFFFFFFu);
    for (uint32_t t=0;t<s.tokens;++t) {
      uint32_t* row=&cells[size_t(t)*width];
      const uint32_t at=s.position+t, whole=(at+1)/4;
      std::vector<uint32_t> picked(whole);
      std::iota(picked.begin(),picked.end(),0u);
      std::ranges::shuffle(picked,rng);
      picked.resize(std::min(whole,kept));
      std::ranges::sort(picked);
      uint32_t n=0;
      for (const uint32_t b:picked) for (uint32_t i=0;i<4;++i) row[1+n++]=b*4+i;
      for (uint32_t i=whole*4;i<=at;++i) row[1+n++]=i;
      row[0]=n;
    }
    const auto selected=device(cells), closed=device(std::vector<uint32_t>{0,0,0});
    const std::vector<uint32_t> fill(size_t(s.m)*blocks*17+16,0xA5A5A5A5u);  // guards behind the tiles
    const auto partials=device(std::vector<uint32_t>(size_t(s.tokens)*heads*runs*258));
    const auto want=device(fill), got=device(fill);
    auto a=test_value(ZeBatch::create(c,2)), b=test_value(ZeBatch::create(c,1));
    test_ok(a.add("attn_qsa",qsa.kernel,{s.kv,s.tokens,runs},{128,1,1},{q,partials,keys,values,selected,u(width),u(s.kv)}));
    test_ok(a.add("attn_merge",merge.kernel,{heads,s.tokens,1},{64,1,1},{partials,qg,want,u(s.m),u(heads),u(s.first),closed}));
    test_ok(b.add("attn_qsa_prefill",fused.kernel,{s.kv,s.tokens,1},{128,1,1},
        {q,qg,keys,values,selected,partials,got,u(width),u(s.kv),u(s.m),u(s.first)}));
    test_ok(a.prepare());
    test_ok(b.prepare());
    test_ok(a.run());
    std::vector<uint32_t> x(fill.size()), y(fill.size());
    test_ok(c.copy(x.data(),want.mapped(),x.size()*4));
    test_require(x!=fill,"the old pair wrote nothing");
    for (int round=0;round<3;++round) {
      test_ok(c.copy(got.mapped(),fill.data(),fill.size()*4));
      test_ok(b.run());
      test_ok(c.copy(y.data(),got.mapped(),y.size()*4));
      test_require(x==y,"sparse attention differs at position "+std::to_string(s.position)+", "+std::to_string(s.tokens)+" tokens");
    }
  }
  // Short pieces take this kernel before their tokens select. qsa_select then lists every position without reading the scores, and the
  // result is that of dense attention.
  const auto select=load("qsa_select"), g8=load("attn_g8_nvfp4"), full=load("attn_full_prefill_nvfp4");
  for (const auto& [position,tokens]:{std::pair{16u,8u},std::pair{1000u,8u},std::pair{1500u,24u},std::pair{2016u,32u}}) {
    constexpr uint32_t kv=2, heads=16, blocks=128;
    const uint32_t m=tokens, rows=position+tokens;
    const auto cache=[&] {
      std::vector<uint32_t> words(size_t(rows)*kv*36);
      auto* p=reinterpret_cast<uint8_t*>(words.data());
      for (size_t i=0;i<words.size()*4;++i) p[i]=uint8_t(i%144<128?rng():24+rng()%24);
      return device(words);
    };
    const auto q=device(qwen4_test_noise(rng,size_t(tokens)*heads*256,1.f)), qg=device(qwen4_test_noise(rng,size_t(tokens)*heads*512,2.f));
    const auto keys=cache(), values=cache();
    std::vector<uint32_t> entries(size_t(tokens)*4);
    for (uint32_t t=0;t<tokens;++t) entries[t*4]=position+t;
    const auto steps=device(entries), scores=device(std::vector<uint32_t>(size_t(tokens)*kept,0x7FC00000u));
    const auto cells=device(std::vector<uint32_t>(size_t(tokens)*width,0xFFFFFFFFu));
    const auto partials=device(std::vector<uint32_t>(size_t(tokens)*heads*runs*258));
    const std::vector<uint32_t> fill(size_t(m)*blocks*17+16,0xA5A5A5A5u);
    const auto want=device(fill), got=device(fill), open=device(std::vector<uint32_t>{kv,tokens,runs});
    auto a=test_value(ZeBatch::create(c,2)), b=test_value(ZeBatch::create(c,2));
    if (tokens%16) {
      test_ok(a.add("attn_g8",g8.kernel,{kv,tokens,runs},{128,1,1},{q,partials,keys,values,steps,u(kv)}));
      test_ok(a.add("attn_merge",merge.kernel,{heads,tokens,1},{64,1,1},{partials,qg,want,u(m),u(heads),u(0),open}));
    } else test_ok(a.add("attn_full",full.kernel,{kv,tokens/8,1},{128,1,1},{q,qg,keys,values,steps,partials,want,u(kv),u(m),u(0)}));
    test_ok(b.add("qsa_select",select.kernel,{tokens,1,1},{128,1,1},{scores,cells,steps,u(kept),u(kept),u(width)}));
    test_ok(b.add("attn_qsa_prefill",fused.kernel,{kv,tokens,1},{128,1,1},
        {q,qg,keys,values,cells,partials,got,u(width),u(kv),u(m),u(0)}));
    test_ok(a.prepare());
    test_ok(b.prepare());
    test_ok(a.run());
    test_ok(b.run());
    std::vector<uint32_t> x(fill.size()), y(fill.size());
    test_ok(c.copy(x.data(),want.mapped(),x.size()*4));
    test_ok(c.copy(y.data(),got.mapped(),y.size()*4));
    test_require(x!=fill && x==y,"a list of every position differs from dense attention at "+std::to_string(position));
  }
  test_require(qwen4_attn_qsa_early(8,7) && qwen4_attn_qsa_early(16,1000) && qwen4_attn_qsa_early(32,415) &&
               !qwen4_attn_qsa_early(32,414) && qwen4_attn_qsa_early(48,1900) && !qwen4_attn_qsa_early(56,1900) &&
               !qwen4_attn_qsa_early(256,2047) && !qwen4_attn_qsa_early(7,2000),"short pieces that take a list early");
  test_require(qwen4_attn_qsa_width(8) && qwen4_attn_qsa_width(1024) && !qwen4_attn_qsa_width(1) && !qwen4_attn_qsa_width(7),"sparse attention widths");
}
