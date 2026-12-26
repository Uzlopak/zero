// Dense prompt attention in one kernel must write the scales and tiles of attn_g8_nvfp4 followed by attn_merge_q16_compact.
#include "layers/attn_policy.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: attn_full_prefill_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const auto load=[&](const char* name) { return test_value(Qwen4ZeKernel::load(c,argv[1],name)); };
  const auto g8=load("attn_g8_nvfp4"), merge=load("attn_merge_q16_compact"), full=load("attn_full_prefill_nvfp4");
  const auto info=full.kernel.info();
  test_require(info.registers==256 && info.subgroup_size==8 && !info.spill_bytes && !info.private_bytes,"unexpected full attention resources");
  std::mt19937 rng(29);
  const auto device=[&](const auto& data) {
    auto b=test_value(ZeBuffer::create(c,data.size()*4,ZeMemory::device));
    test_ok(c.copy(b.mapped(),data.data(),data.size()*4));
    return b;
  };
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  struct Shape { uint32_t position, tokens, stride, kv, first, m; };
  // Key counts at both sides of a 64-key chunk, tokens of one group in different chunks, the last allowed position,
  // slices inside a wider chunk, one key head.
  for (const auto s:{Shape{0,8,1,2,0,8},Shape{57,32,1,2,0,32},Shape{0,16,21,2,16,32},Shape{3,248,8,2,8,256},
                     Shape{qwen4_attn_full_keys-32,32,1,2,224,256},Shape{700,40,3,1,0,40}}) {
    const uint32_t heads=8*s.kv, blocks=8*heads, rows=s.position+(s.tokens-1)*s.stride+1, runs=(rows+63)/64;
    // Rows as the encoder writes them: codes, then scales that are never NaN; one row in nine spans the whole range.
    const auto cache=[&] {
      std::vector<uint32_t> words(size_t(rows)*s.kv*36);
      auto* p=reinterpret_cast<uint8_t*>(words.data());
      for (size_t r=0;r<size_t(rows)*s.kv;++r)
        for (size_t i=0;i<144;++i) p[r*144+i]=uint8_t(i<128?rng():r%9?24+rng()%24:rng()%127);
      return device(words);
    };
    const auto q=device(qwen4_test_noise(rng,size_t(s.tokens)*heads*256,1.f)), keys=cache(), values=cache();
    // A gate far below zero closes a whole block: its scale and codes are 0.
    auto gate=qwen4_test_noise(rng,size_t(s.tokens)*heads*512,2.f);
    std::fill_n(gate.begin()+256,32,-1000.f);
    const auto qg=device(gate);
    std::vector<uint32_t> steps(s.tokens*4);
    for (uint32_t t=0;t<s.tokens;++t) steps[t*4]=s.position+t*s.stride;
    const auto step=device(steps), dense=device(std::vector<uint32_t>{s.kv,s.tokens,runs});
    const std::vector<uint32_t> fill(size_t(s.m)*blocks*17+16,0xA5A5A5A5u);  // guards behind the tiles
    const auto partials=device(std::vector<uint32_t>(size_t(s.tokens)*heads*qwen4_attn_segments*258));
    const auto want=device(fill), got=device(fill);
    auto a=test_value(ZeBatch::create(c,2)), b=test_value(ZeBatch::create(c,1));
    test_ok(a.add("attn_g8",g8.kernel,{s.kv,s.tokens,runs},{128,1,1},{q,partials,keys,values,step,u(s.kv)}));
    test_ok(a.add("attn_merge",merge.kernel,{heads,s.tokens,1},{64,1,1},{partials,qg,want,u(s.m),u(heads),u(s.first),dense}));
    test_ok(b.add("attn_full",full.kernel,{s.kv,s.tokens/8,1},{128,1,1},{q,qg,keys,values,step,partials,got,u(s.kv),u(s.m),u(s.first)}));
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
      test_require(x==y,"full attention differs at position "+std::to_string(s.position)+", "+std::to_string(s.tokens)+" tokens");
    }
  }
  // Which slices take it: whole groups of eight, enough of them, and every key in a chunk of its own run.
  test_require(qwen4_attn_full_width(32) && qwen4_attn_full_width(1024) && !qwen4_attn_full_width(16) && !qwen4_attn_full_width(33),"full attention widths");
  test_require(qwen4_attn_full_at(0,512) && qwen4_attn_full_at(2047,512) && !qwen4_attn_full_at(2048,512) && !qwen4_attn_full_at(100,16),
               "full attention positions");
}
