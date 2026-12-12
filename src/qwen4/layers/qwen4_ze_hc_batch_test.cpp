// The fused batched hyper-connection kernels. hc_norm_f16 against hc_norm then f16_pack, bit for bit;
// hc_up_mix_batch against the CPU reference norm, Q6_K product (in double) and mix; hc_combine_norm against
// hc_combine then hc_norm_f16, bit for bit.
#include "qwen4/reference/qwen4_ops.hpp"
#include "qwen4/ze/qwen4_ze_kernel.hpp"
#include "qwen4/ze/qwen4_ze_test_support.hpp"
#include "ze/ze_batch.hpp"

#include <cstring>

using namespace zero;
int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_hc_batch_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto load=[&](const char* name) { return test_value(Qwen4ZeKernel::load(*context,argv[1],name)); };
  const auto norm=load("hc_norm"), pack=load("f16_pack"), norm16=load("hc_norm_f16"), up_mix=load("hc_up_mix_batch");
  // Thirteen tokens: the up projection's last token tile is partly filled.
  constexpr uint32_t m=13, width=2048, streams=4, rank=256, lows=rank+streams, wide=width*streams;
  constexpr float epsilon=1e-6f;
  std::mt19937 rng(5);
  const auto residual=qwen4_test_noise(rng,size_t(m)*wide,2.f), weight=qwen4_test_noise(rng,wide,1.5f);
  const auto low=qwen4_test_noise(rng,size_t(m)*lows,1.f);
  // Q6_K blocks are 210 bytes; the GPU pads them to 212.
  const auto padded=qwen4_test_blocks(rng,wide,212,{208},0.001f);
  std::vector<uint8_t> blocks(size_t(wide)*210);
  for (uint32_t r=0;r<wide;++r) std::memcpy(blocks.data()+size_t(r)*210,padded.data()+size_t(r)*212,210);
  const auto residual_b=qwen4_test_upload(*context,residual), weight_b=qwen4_test_upload(*context,weight);
  const auto low_b=qwen4_test_upload(*context,low), up_b=qwen4_test_upload(*context,padded);
  const auto zeros=[&](size_t bytes) {
    auto buffer=test_value(ZeBuffer::create(*context,bytes));
    std::memset(buffer.mapped(),0,bytes);
    return buffer;
  };
  auto normed=zeros(size_t(m)*wide*4), words=zeros(size_t(m)*wide*2), errors=zeros(size_t(m)*wide*2);
  auto norms=zeros(size_t(m)*streams*4), fused_words=zeros(size_t(m)*wide*2), fused_errors=zeros(size_t(m)*wide*2);
  auto mixed=zeros(size_t(m)*width*4);
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  auto batch=test_value(ZeBatch::create(*context,8));
  test_ok(batch.add("hc_norm",norm.kernel,{streams*m,1,1},{128,1,1},
      {residual_b,weight_b,normed,u(width),ZeArg::f32(epsilon),u(streams)}));
  test_ok(batch.add("f16_pack",pack.kernel,{m*wide/2/128,1,1},{128,1,1},{normed,normed,words,errors,u(2)}));
  test_ok(batch.add("hc_norm_f16",norm16.kernel,{streams*m,1,1},{128,1,1},
      {residual_b,weight_b,fused_words,fused_errors,norms,u(width),ZeArg::f32(epsilon),u(streams),u(2)}));
  test_ok(batch.add("hc_up_mix_batch",up_mix.kernel,{width/32,(m+7)/8,1},{128,1,1},
      {low_b,up_b,residual_b,weight_b,norms,mixed,u(m),u(width),u(lows)}));
  test_ok(batch.prepare());
  test_ok(batch.run());
  const auto same=[](const char* what, const ZeBuffer& got, const ZeBuffer& want) {
    test_require(!std::memcmp(got.mapped(),want.mapped(),want.size()),std::string(what)+" differs");
  };
  same("FP16 values",fused_words,words);
  same("FP16 errors",fused_errors,errors);
  // Every token's mix: its streams normed, the gates from its low-rank values, the mix.
  for (uint32_t t=0;t<m;++t) {
    std::vector<float> n(residual.begin()+size_t(t)*wide,residual.begin()+size_t(t+1)*wide), mix(width);
    test_ok(qwen4_stream_norm(n,weight,streams,epsilon));
    const auto gate=qwen4_test_mul(GgufType::Q6_K,blocks,std::span(low).subspan(size_t(t)*lows,rank),wide);
    test_ok(qwen4_hc_mix(n,gate,mix));
    qwen4_test_close("mixed, token "+std::to_string(t),{mixed.data<float>()+size_t(t)*width,width},mix);
  }
  // Without flags bit 1 the errors stay untouched.
  auto untouched=zeros(size_t(m)*wide*2);
  auto second=test_value(ZeBatch::create(*context,1));
  test_ok(second.add("hc_norm_f16",norm16.kernel,{streams*m,1,1},{128,1,1},
      {residual_b,weight_b,fused_words,untouched,norms,u(width),ZeArg::f32(epsilon),u(streams),u(0)}));
  test_ok(second.prepare());
  test_ok(second.run());
  same("FP16 values without errors",fused_words,words);
  for (size_t i=0;i<untouched.size()/4;++i) test_require(!untouched.data<uint32_t>()[i],"errors written without flag 2");

  // The block added into every stream with gate 2 * sigmoid(inject), inject = low values rank.., then the norm.
  const auto combine=load("hc_combine"), combine_norm=load("hc_combine_norm");
  const auto block=qwen4_test_upload(*context,qwen4_test_noise(rng,size_t(m)*width,1.f));
  const auto copy=[&](const ZeBuffer& from) {
    auto to=zeros(from.size());
    std::memcpy(to.mapped(),from.mapped(),from.size());
    return to;
  };
  auto two=copy(residual_b), one=copy(residual_b);
  auto two_words=zeros(size_t(m)*wide*2), two_errors=zeros(size_t(m)*wide*2), two_norms=zeros(size_t(m)*streams*4);
  auto one_words=zeros(size_t(m)*wide*2), one_errors=zeros(size_t(m)*wide*2), one_norms=zeros(size_t(m)*streams*4);
  const ZeArg inject(low_b,size_t(rank)*4);
  auto third=test_value(ZeBatch::create(*context,4));
  test_ok(third.add("hc_combine",combine.kernel,{width/128,m*streams,1},{128,1,1},{two,block,inject,u(width),u(streams),u(lows)}));
  test_ok(third.add("hc_norm_f16",norm16.kernel,{streams*m,1,1},{128,1,1},
      {two,weight_b,two_words,two_errors,two_norms,u(width),ZeArg::f32(epsilon),u(streams),u(2)}));
  test_ok(third.add("hc_combine_norm",combine_norm.kernel,{streams*m,1,1},{128,1,1},
      {one,block,inject,weight_b,one_words,one_errors,one_norms,u(width),u(streams),u(lows),ZeArg::f32(epsilon)}));
  test_ok(third.prepare());
  test_ok(third.run());
  test_require(std::memcmp(two.mapped(),residual_b.mapped(),two.size()),"the combine left the residual unchanged");
  same("combined residual",one,two);
  same("combined FP16 values",one_words,two_words);
  same("combined FP16 errors",one_errors,two_errors);
  same("combined norms",one_norms,two_norms);
}
