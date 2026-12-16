// The screened draft head against the full one: the 2-bit copy's scores against a CPU computation of the
// same codes, the rescored rows bit-equal to dense_q6k and every other row -inf, the greedy choice the full
// head's.
#include "format/screen_codec.hpp"
#include "layers/dense.hpp"
#include "layers/screen.hpp"
#include "runner/test_support.hpp"

#include <algorithm>
#include <bit>
#include <cmath>
#include <stdfloat>

namespace {
using namespace zero;
// Exercise all 256 packed bytes in each of the eight byte positions. Powers of four
// distinguish the four codes within a byte. Unit scales make every score an exact integer.
void unpack_codes(ZeContext& context, const char* directory) {
  constexpr uint32_t rows=8*256, width=256, blocks=width/32;
  std::vector<uint32_t> x(blocks+width/4), codes(rows*blocks*2);
  std::vector<uint16_t> steps(rows*blocks,std::bit_cast<uint16_t>(std::float16_t(2.f)));
  x[0]=std::bit_cast<uint32_t>(1.f);
  for (uint32_t i=0;i<32;++i) {
    const int value=(i<16?1:-1)*(1<<(2*((i/4+i%4)%4)));
    x[blocks+i/4]|=uint32_t(uint8_t(value))<<(8*(i%4));
  }
  std::vector<float> expected(rows);
  for (uint32_t row=0;row<rows;++row) {
    const uint32_t byte=row/256, at=(row/16)*blocks*16+row%16;
    ScreenBlock block{{0xffffffffu,0xffffffffu},steps[at]};
    block.codes[byte/4]^=(row%256)<<(8*(byte%4));
    std::copy_n(block.codes.begin(),2,&codes[2*at]);
    int dot=0;
    for (uint32_t i=0;i<32;++i) {
      const auto a=std::bit_cast<int8_t>(uint8_t(x[blocks+i/4]>>(8*(i%4))));
      dot+=screen_level(block,i)*a;
    }
    expected[row]=float(dot);
  }
  const auto screen=test_value(Qwen4ZeKernel::load(context,directory,"screen"));
  const auto input=qwen4_test_upload(context,x), packed=qwen4_test_upload(context,codes),
      scales=qwen4_test_upload(context,steps), scores=qwen4_test_upload(context,std::vector<float>(rows,-10000.f));
  auto batch=test_value(ZeBatch::create(context,1));
  test_ok(batch.add("screen",screen.kernel,{rows/128,1,1},{128,1,1},
      {input,packed,scales,scores,ZeArg::u32(width),ZeArg::u32(rows)}));
  test_ok(batch.prepare());
  test_ok(batch.run());
  test_require(std::ranges::equal(expected,std::span(scores.data<float>(),rows)),"packed screen byte decoding");
}

// The screen kernel's score of one row: per 32 values, the integer dot of the levels (-3, -1, 1, 3) with
// q8_pack's int8 x, times step / 2 and x's block scale.
float screen_score(const Qwen4ScreenPack& pack, std::span<const float> x, uint32_t row) {
  const uint32_t blocks=uint32_t(x.size()/32);
  float sum=0.f;
  for (uint32_t b=0;b<blocks;++b) {
    float peak=0.f;
    for (uint32_t i=0;i<32;++i) peak=std::max(peak,std::fabs(x[b*32+i]));
    const float scale=peak*0.00787401572f, inverse=peak>0.f?127.f/peak:0.f;
    const size_t at=(size_t(row/16)*blocks+b)*16+row%16;
    const ScreenBlock block{{pack.codes[2*at],pack.codes[2*at+1]},pack.steps[at]};
    int dot=0;
    for (uint32_t i=0;i<32;++i)
      dot+=screen_level(block,i)*int(std::clamp(std::rint(x[b*32+i]*inverse),-127.f,127.f));
    sum=std::fma(float(dot),0.5f*screen_step(block)*scale,sum);
  }
  return sum;
}
}

int main(int argc, char** argv) {
  test_require(argc==2,"usage: qwen4_ze_screen_test KERNEL_DIR");
  {  // A row whose Q6_K scale is NaN cannot be packed.
    std::vector<uint8_t> bad(210);
    bad[209]=0x7e;
    test_require(!qwen4_screen_pack(bad,1,256),"packed a non-finite row");
  }
  auto context=test_value(ZeContext::create());
  unpack_codes(*context,argv[1]);
  std::mt19937 rng(31);
  // A tail tile of 8 rows; logits spread over a few units so the margin keeps only some rows.
  const uint32_t width=2048, rows=3000;
  const auto raw=qwen4_test_blocks(rng,size_t(rows)*(width/256),210,{208},2e-5f);
  auto x=qwen4_test_noise(rng,width,1.f);
  {
    const auto probe=qwen4_test_mul(GgufType::Q6_K,raw,x,rows);
    double square=0;
    for (float v:probe) square+=double(v)*v;
    const float spread=float(std::sqrt(square/rows));
    for (float& v:x) v*=4.f/spread;
  }
  std::vector<uint8_t> packed(size_t(rows)*(width/256)*212);
  test_ok(qwen4_ze_pack(GgufType::Q6_K,raw,packed));
  const auto pack=test_value(qwen4_screen_pack(raw,rows,width));
  test_require(pack.codes.size()==size_t(rows+15)/16*16*(width/32)*2 && pack.steps.size()==pack.codes.size()/2,
      "pack size");

  const auto upload=[&](const auto& v) { return qwen4_test_upload(*context,v); };
  const auto x_b=upload(x), output=upload(packed), step=upload(std::vector<uint32_t>{0,1,0,0}),
      full=upload(std::vector<float>(rows)), logits=upload(std::vector<float>(rows)),
      partials=upload(std::vector<float>((rows+1023)/1024*2)), token=upload(std::vector<int32_t>{-1});
  auto screen=test_value(Qwen4ZeScreen::create(*context,argv[1],raw,rows,width));
  auto dense=test_value(Qwen4ZeKernel::load(*context,argv[1],"dense_q6k"));
  auto batch=test_value(ZeBatch::create(*context,8));
  test_ok(qwen4_ze_dense(batch,dense.kernel,x_b,output,full,width,rows));
  test_ok(screen.record(batch,{x_b,output,step,logits,partials,token}));
  test_ok(batch.prepare());
  test_ok(batch.run());

  std::vector<float> scores(rows);
  test_ok(context->copy(scores.data(),screen.scores().mapped(),rows*4));
  for (uint32_t r=0;r<rows;++r) {
    const float want=screen_score(pack,x,r);
    test_require(std::fabs(scores[r]-want)<=1e-3f*(1.f+std::fabs(want)),"screen score of row "+std::to_string(r));
  }
  const std::span<const float> exact(full.data<float>(),rows), got(logits.data<float>(),rows);
  const float best=*std::ranges::max_element(scores);
  uint32_t kept=0;
  for (uint32_t r=0;r<rows;++r) {
    if (scores[r]>=best-Qwen4ZeScreen::margin) {
      ++kept;
      test_require(std::bit_cast<uint32_t>(got[r])==std::bit_cast<uint32_t>(exact[r]),"rescored row "+std::to_string(r));
    } else {
      test_require(std::isinf(got[r]) && got[r]<0,"row "+std::to_string(r)+" not masked");
    }
  }
  std::cout<<"screen: "<<kept<<" of "<<rows<<" rows rescored\n";
  test_require(kept>1 && kept<rows/4,"the margin keeps some rows");
  const auto top=std::ranges::max_element(exact)-exact.begin();
  test_require(token.data<int32_t>()[0]==int32_t(top),"screened greedy token differs from the full head's");
}
