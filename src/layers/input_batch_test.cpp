// Token-grid embedding and engram decode against CPU references and scalar grids.
#include "layers/dense.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"

int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc==2,"usage: qwen4_ze_input_batch_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto embed=test_value(Qwen4ZeKernel::load(*context,argv[1],"embed_q5k"));
  auto decode=test_value(Qwen4ZeKernel::load(*context,argv[1],"ple_decode"));
  auto bf16=test_value(Qwen4ZeKernel::load(*context,argv[1],"ple_decode_bf16"));
  for (const auto* kernel:{&embed,&decode,&bf16})
    test_require(kernel->kernel.info().subgroup_size==8 && kernel->kernel.info().registers==128 &&
        kernel->kernel.info().spill_bytes==0,"an input kernel changed its register or subgroup contract");
  std::mt19937 rng(37);
  constexpr uint32_t hidden=256, vocab=17, guard=32;
  // PLE also covers a partial 128-channel workgroup, with whole Q8_0 blocks.
  constexpr uint32_t ple_hidden=160, row_bytes=ple_hidden/32*34;
  const auto raw=qwen4_test_blocks(rng,vocab*(hidden/256),176,{0,2},0.01f);
  std::vector<uint8_t> packed(raw.size());
  test_ok(qwen4_ze_pack(GgufType::Q5_K,raw,packed));
  auto table=qwen4_test_upload(*context,packed);
  const auto u=[](uint32_t value) { return ZeArg::u32(value); };
  // Every BF16 bit pattern, including signed zeros and NaN payloads, must widen exactly.
  for (uint32_t tokens:{1u,8u,512u}) {
    std::vector<uint16_t> bits(size_t(tokens)*ple_hidden);
    for (size_t i=0;i<bits.size();++i) bits[i]=uint16_t(i);
    auto input=qwen4_test_upload(*context,bits);
    auto output=qwen4_test_upload(*context,std::vector<uint32_t>(bits.size()+guard,0xdeadbeefu));
    auto batch=test_value(ZeBatch::create(*context,1));
    test_ok(batch.add("ple_decode_bf16",bf16.kernel,{(ple_hidden+127)/128,tokens,1},{128,1,1},
        {input,output,u(ple_hidden)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    const auto* got=output.data<uint32_t>();
    for (size_t i=0;i<bits.size();++i)
      test_require(got[i]==(uint32_t(bits[i])<<16),"BF16 widening changed bits");
    for (size_t i=0;i<guard;++i) test_require(got[bits.size()+i]==0xdeadbeefu,"BF16 guard overwritten");
  }
  const std::array cases{std::pair{1u,1u},std::pair{1u,9u},std::pair{4u,1u},std::pair{4u,9u},
                         std::pair{4u,512u},std::pair{4u,1024u}};
  for (const auto [streams,tokens]:cases) {
    const uint32_t wide=hidden*streams;
    std::vector<uint32_t> ids(tokens+2,UINT32_MAX);
    for (uint32_t t=0;t<tokens;++t) ids[t+1]=t%7==3?vocab:(t*11)%vocab;
    auto ids_b=qwen4_test_upload(*context,ids);
    const auto rows=qwen4_test_blocks(rng,size_t(tokens)*(ple_hidden/32),34,{0},0.005f);
    auto rows_b=qwen4_test_upload(*context,rows);
    std::vector<float> initial(size_t(tokens)*(wide+ple_hidden)+2*guard,-123.25f);
    auto sequential=qwen4_test_upload(*context,initial), batched=qwen4_test_upload(*context,initial);
    const size_t ple_at=size_t(guard)+size_t(tokens)*wide;
    auto individual=test_value(ZeBatch::create(*context,2*tokens));
    for (uint32_t t=0;t<tokens;++t) {
      test_ok(individual.add("embedding",embed.kernel,{hidden/128,1,1},{128,1,1},
          {ZeArg(ids_b,(t+1)*4),table,ZeArg(sequential,(size_t(guard)+size_t(t)*wide)*4),
           u(hidden),u(streams),u(vocab)},false));
      test_ok(individual.add("ple_decode",decode.kernel,{(ple_hidden+127)/128,1,1},{128,1,1},
          {ZeArg(rows_b,size_t(t)*row_bytes),ZeArg(sequential,(ple_at+size_t(t)*ple_hidden)*4),u(ple_hidden)},
          t+1==tokens));
    }
    test_ok(individual.prepare());
    auto together=test_value(ZeBatch::create(*context,2));
    test_ok(together.add("embedding",embed.kernel,{hidden/128,tokens,1},{128,1,1},
        {ZeArg(ids_b,4),table,ZeArg(batched,guard*4),u(hidden),u(streams),u(vocab)},false));
    test_ok(together.add("ple_decode",decode.kernel,{(ple_hidden+127)/128,tokens,1},{128,1,1},
        {rows_b,ZeArg(batched,ple_at*4),u(ple_hidden)}));
    test_ok(together.prepare());
    test_ok(individual.run());
    test_ok(together.run());
    const auto* want=sequential.data<float>();
    const auto* got=batched.data<float>();
    const size_t at=size_t(std::mismatch(want,want+initial.size(),got).first-want);
    test_require(std::memcmp(want,got,initial.size()*4)==0,
        "token-grid input differs at width "+std::to_string(tokens)+", element "+std::to_string(at)+
        " (PLE starts at "+std::to_string(ple_at)+")");
    for (uint32_t i=0;i<guard;++i)
      test_require(got[i]==initial[i] && got[initial.size()-1-i]==initial.back(),"an input kernel crossed its guard");
    for (uint32_t t=0;t<tokens;++t) {
      const auto embedded=std::span(got+guard+size_t(t)*wide,wide);
      if (ids[t+1]>=vocab) {
        for (const float v:embedded) test_require(v==initial.front(),"an invalid token wrote an embedding");
      } else {
        std::vector<float> row(hidden), expected;
        test_ok(qwen4_decode_row(GgufType::Q5_K,std::span(raw).subspan(size_t(ids[t+1])*176,176),row));
        for (uint32_t s=0;s<streams;++s) expected.insert(expected.end(),row.begin(),row.end());
        qwen4_test_close("batched embedding",embedded,expected);
      }
      std::vector<float> expected(ple_hidden);
      test_ok(qwen4_decode_row(GgufType::Q8_0,std::span(rows).subspan(size_t(t)*row_bytes,row_bytes),expected));
      qwen4_test_close("batched PLE decode",{got+ple_at+size_t(t)*ple_hidden,ple_hidden},expected);
    }
  }
}
