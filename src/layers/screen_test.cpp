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
// DPAS consumes four successive 2-bit codes per byte of each weight word.
// The corresponding activation byte for channel 4*r+c is byte r of word c.
constexpr uint32_t packed_byte(uint32_t i) { return (i/16)*16+(i%4)*4+(i%16)/4; }

void pack_activation(ZeContext& context, const char* directory) {
  const auto pack=test_value(Qwen4ZeKernel::load(context,directory,"screen_pack"));
  const auto& info=pack.kernel.info();
  test_require(info.subgroup_size==8 && info.registers==128 && !info.spill_bytes && !info.private_bytes,
      "screen packing must use native SIMD8 without scratch");
  constexpr uint32_t blocks=136, guard=0x5ac0de00u;
  std::vector<float> x(blocks*32);
  std::vector<uint32_t> expected(blocks*9+1);
  expected.back()=guard;
  for (uint32_t b=1;b<blocks;++b) {
    const float peak=float(1u<<(b%8));
    expected[b]=std::bit_cast<uint32_t>(peak*(1.f/127.f));
    for (uint32_t i=0;i<32;++i) {
      const int v=i==0?-127:i==1?127:int((i*37+b)%255)-127;
      x[b*32+i]=float(v)*peak/127.f;
      expected[blocks+b*8+packed_byte(i)/4]|=uint32_t(uint8_t(v))<<(8*(packed_byte(i)%4));
    }
  }
  const auto input=qwen4_test_upload(context,x);
  const auto output=qwen4_test_upload(context,std::vector<uint32_t>(expected.size(),guard));
  auto batch=test_value(ZeBatch::create(context,1));
  test_ok(batch.add("screen pack",pack.kernel,{2,1,1},{128,1,1},{input,output,ZeArg::u32(blocks)}));
  test_ok(batch.prepare());
  test_ok(batch.run());
  test_require(std::ranges::equal(expected,std::span(output.data<uint32_t>(),expected.size())),
      "screen activation scale, byte order or padding changed");
}

// The same codes must give the two original score vectors, including a
// partial SIMD8 row tile. A closed gate must leave its destination alone.
void paired_screen(ZeContext& context,const char* directory) {
  const auto solo=test_value(Qwen4ZeKernel::load(context,directory,"screen"));
  const auto pair=test_value(Qwen4ZeKernel::load(context,directory,"screen_pair"));
  const auto& info=pair.kernel.info();
  test_require(info.subgroup_size==8 && info.registers==128 && !info.spill_bytes && !info.private_bytes,
      "paired screen must use native SIMD8 without scratch");
  constexpr uint32_t rows=259,padded=272,width=2048,blocks=width/32;
  std::vector<uint32_t> codes(2*padded*blocks),a(blocks*9),b(blocks*9);
  std::vector<uint16_t> steps(padded*blocks);
  for (uint32_t i=0;i<codes.size();++i) codes[i]=(i+11)*0x9e3779b9u;
  for (uint32_t i=0;i<steps.size();++i) steps[i]=uint16_t(0x2200+i%3000);
  for (uint32_t i=0;i<a.size();++i) {
    a[i]=i<blocks?std::bit_cast<uint32_t>(0.12f/float(i+1)):i*0x3c6ef372u;
    b[i]=i<blocks?std::bit_cast<uint32_t>(0.03f*float(i+3)):i*0xb5297a4du;
  }
  const auto x=qwen4_test_upload(context,a),z=qwen4_test_upload(context,b);
  const auto packed=qwen4_test_upload(context,codes),scales=qwen4_test_upload(context,steps);
  const auto output=[&]{return qwen4_test_upload(context,std::vector<float>(padded,-777.f));};
  auto ya=output(),yb=output();
  // best: key << 32 | ~row of the highest score of each vector, raised from 0.
  const auto none=[&]{return qwen4_test_upload(context,std::vector<uint64_t>(2));};
  auto best=none();
  const auto u=ZeArg::u32;
  auto reference=test_value(ZeBatch::create(context,2));
  test_ok(reference.add("left",solo.kernel,{3,1,1},{128,1,1},{x,packed,scales,ya,u(width),u(rows),best}));
  test_ok(reference.add("right",solo.kernel,{3,1,1},{128,1,1},{z,packed,scales,yb,u(width),u(rows),ZeArg(best,8)}));
  test_ok(reference.prepare());
  test_ok(reference.run());
  const auto top=[&](const ZeBuffer& y,uint32_t slot,const ZeBuffer& from) {
    const auto at=uint32_t(std::max_element(y.data<float>(),y.data<float>()+rows)-y.data<float>());
    test_require(~uint32_t(from.data<uint64_t>()[slot])==at,"screen best of vector "+std::to_string(slot));
  };
  top(ya,0,best);
  top(yb,1,best);
  for (uint32_t mask:{0u,1u,2u,3u,4u}) {
    auto out_a=output(),out_b=output(),raised=none();
    auto ga=qwen4_test_upload(context,std::vector<uint32_t>{mask&1});
    auto gb=qwen4_test_upload(context,std::vector<uint32_t>{mask&2});
    auto batch=test_value(ZeBatch::create(context,1));
    test_ok(batch.add("pair",pair.kernel,{3,1,1},{128,1,1},
        {x,packed,scales,out_a,u(width),u(rows),z,out_b,ga,gb,u(mask!=4),raised,ZeArg(raised,8)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    for (uint32_t slot:{0u,1u})
      test_require(raised.data<uint64_t>()[slot]==(mask&(slot?6:5)?best.data<uint64_t>()[slot]:0),
          "paired screen best, gate "+std::to_string(mask));
    for (uint32_t i=0;i<padded;++i) {
      const auto bits=[](float v){return std::bit_cast<uint32_t>(v);};
      test_require(bits(out_a.data<float>()[i])==bits(mask&5?ya.data<float>()[i]:-777.f) &&
                   bits(out_b.data<float>()[i])==bits(mask&6?yb.data<float>()[i]:-777.f),
                   "paired screen gate "+std::to_string(mask)+" row "+std::to_string(i));
    }
  }
}

// Move a single nonzero code through all 32 positions to expose a transposed dot operand.
void single_block(ZeContext& context, const char* directory) {
  constexpr uint32_t rows=35, padded=48;
  std::vector<uint32_t> x(9), codes(2*padded);
  std::vector<uint16_t> steps(padded,std::bit_cast<uint16_t>(std::float16_t(2.f)));
  x[0]=std::bit_cast<uint32_t>(1.f);
  int sum=0;
  for (uint32_t i=0;i<32;++i) {
    const int value=int(i)*8-128;
    x[1+packed_byte(i)/4]|=uint32_t(uint8_t(value))<<(8*(packed_byte(i)%4));
    sum+=value;
    codes[2*i+i/16]=3u<<((i%4)*8+(i%16/4)*2);
  }
  const auto screen=test_value(Qwen4ZeKernel::load(context,directory,"screen"));
  const auto& info=screen.kernel.info();
  test_require(info.subgroup_size==8 && info.registers==128 && !info.spill_bytes && !info.private_bytes,
      "screen must use native SIMD8 without scratch");
  const auto input=qwen4_test_upload(context,x), packed=qwen4_test_upload(context,codes),
      scales=qwen4_test_upload(context,steps), scores=qwen4_test_upload(context,std::vector<float>(padded,-10000.f));
  const auto best=qwen4_test_upload(context,std::vector<uint64_t>(1));
  auto batch=test_value(ZeBatch::create(context,1));
  test_ok(batch.add("screen",screen.kernel,{1,1,1},{128,1,1},
      {input,packed,scales,scores,ZeArg::u32(32),ZeArg::u32(rows),best}));
  test_ok(batch.prepare());
  test_ok(batch.run());
  for (uint32_t i=0;i<padded;++i) {
    const int dot=(i<32?6*(int(i)*8-128):0)-3*sum;
    test_require(scores.data<float>()[i]==(i<rows?float(dot):-10000.f),"single screen block row "+std::to_string(i));
  }
}

// Exercise all 256 packed bytes in each of the eight byte positions. Powers of four
// distinguish the four codes within a byte and keep the scores exactly representable.
void unpack_codes(ZeContext& context, const char* directory) {
  // The standalone screen benchmark permits a final unpaired block.
  constexpr uint32_t rows=8*256, blocks=3, width=blocks*32;
  std::vector<uint32_t> x(blocks+width/4), codes(rows*blocks*2);
  std::vector<uint16_t> steps(rows*blocks,std::bit_cast<uint16_t>(std::float16_t(2.f)));
  x[0]=std::bit_cast<uint32_t>(1.f);
  // The second half of a paired load has its own words, weight step and activation scale.
  x[1]=std::bit_cast<uint32_t>(4.f);
  x[blocks+8]=7;
  x[blocks+15]=0xfd000000u;
  x[2]=std::bit_cast<uint32_t>(2.f);
  x[blocks+16]=5;
  for (uint32_t i=0;i<32;++i) {
    const int value=(i<16?1:-1)*(1<<(2*((i/4+i%4)%4)));
    x[blocks+packed_byte(i)/4]|=uint32_t(uint8_t(value))<<(8*(packed_byte(i)%4));
  }
  std::vector<float> expected(rows);
  for (uint32_t row=0;row<rows;++row) {
    const uint32_t byte=row/256, at=(row/16)*blocks*16+row%16;
    ScreenBlock weights[blocks]{
        {{0xffffffffu,0xffffffffu},steps[at]},
        {{row&3u,(row&0xcu)<<28},std::bit_cast<uint16_t>(std::float16_t(1.f))},
        {{0,0},steps[at]}};
    weights[0].codes[byte/4]^=(row%256)<<(8*(byte%4));
    for (uint32_t b=0;b<blocks;++b) {
      const auto& block=weights[b];
      std::copy_n(block.codes.begin(),2,&codes[2*(at+16*b)]);
      steps[at+16*b]=block.step;
      int dot=0;
      for (uint32_t i=0;i<32;++i) {
        const auto a=std::bit_cast<int8_t>(uint8_t(x[blocks+8*b+packed_byte(i)/4]>>(8*(packed_byte(i)%4))));
        dot+=screen_level(block,i)*a;
      }
      expected[row]+=float(dot)*0.5f*screen_step(block)*std::bit_cast<float>(x[b]);
    }
  }
  const auto screen=test_value(Qwen4ZeKernel::load(context,directory,"screen"));
  const auto input=qwen4_test_upload(context,x), packed=qwen4_test_upload(context,codes),
      scales=qwen4_test_upload(context,steps), scores=qwen4_test_upload(context,std::vector<float>(rows,-10000.f));
  const auto best=qwen4_test_upload(context,std::vector<uint64_t>(1));
  auto batch=test_value(ZeBatch::create(context,1));
  test_ok(batch.add("screen",screen.kernel,{rows/128,1,1},{128,1,1},
      {input,packed,scales,scores,ZeArg::u32(width),ZeArg::u32(rows),best}));
  test_ok(batch.prepare());
  test_ok(batch.run());
  test_require(std::ranges::equal(expected,std::span(scores.data<float>(),rows)),"packed screen byte decoding");
}

// The screen kernel's score of one row: per 32 values, the integer dot of the levels (-3, -1, 1, 3) with
// screen_pack's int8 x, times step / 2 and x's block scale.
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
  pack_activation(*context,argv[1]);
  single_block(*context,argv[1]);
  paired_screen(*context,argv[1]);
  unpack_codes(*context,argv[1]);
  std::mt19937 rng(31);
  // The last SIMD8 subgroup has three live rows in a padded 16-row tile.
  const uint32_t width=2048, rows=3003;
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
  const auto x_b=upload(x), output=upload(packed),
      full=upload(std::vector<float>(rows)), logits=upload(std::vector<float>(rows)),
      token=upload(std::vector<int32_t>{-1});
  auto screen=test_value(Qwen4ZeScreen::create(*context,argv[1],raw,rows,width));
  auto sibling=test_value(Qwen4ZeScreen::create(*context,argv[1],{},rows,width,screen.table()));
  test_require(sibling.table()==screen.table() && sibling.scores().mapped()!=screen.scores().mapped(),
               "share screen weights but retain private scores");
  test_require(!Qwen4ZeScreen::create(*context,argv[1],{},rows+1,width,screen.table()),
               "reject a mismatched screen table");
  auto dense=test_value(Qwen4ZeKernel::load(*context,argv[1],"dense_q6k"));
  auto batch=test_value(ZeBatch::create(*context,8));
  test_ok(qwen4_ze_dense(batch,dense.kernel,x_b,output,full,width,rows));
  test_ok(sibling.record(batch,{x_b,output,logits,token}));
  test_ok(batch.prepare());
  test_ok(batch.run());

  std::vector<float> scores(rows);
  test_ok(context->copy(scores.data(),sibling.scores().mapped(),rows*4));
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
  // The MTP pair: both pack, one paired screen scores them, then each finishes. The bits of record(), for x
  // and, on the second screen, for its negation.
  auto negated=x;
  for (float& v:negated) v=-v;
  const auto negated_b=upload(negated), logits_a=upload(std::vector<float>(rows)), logits_b=upload(std::vector<float>(rows)),
      alone=upload(std::vector<float>(rows)), token_a=upload(std::vector<int32_t>{-1}),
      token_b=upload(std::vector<int32_t>{-1}), token_alone=upload(std::vector<int32_t>{-1}), little=upload(std::vector<float>(4));
  const auto pair=test_value(Qwen4ZeKernel::load(*context,argv[1],"screen_pair"));
  auto one=test_value(ZeBatch::create(*context,8));
  test_ok(screen.record(one,{negated_b,output,alone,token_alone}));
  test_ok(one.prepare());
  test_ok(one.run());
  auto both=test_value(ZeBatch::create(*context,16));
  test_ok(screen.pack(both,x_b));
  test_ok(sibling.pack(both,negated_b));
  test_ok(screen.score_pair(both,pair.kernel,sibling,nullptr,nullptr));
  test_ok(screen.finish(both,{x_b,output,logits_a,token_a}));
  test_ok(sibling.finish(both,{negated_b,output,logits_b,token_b}));
  test_ok(both.prepare());
  test_ok(both.run());
  test_require(std::memcmp(logits_a.mapped(),logits.mapped(),rows*4)==0 &&
               token_a.data<int32_t>()[0]==token.data<int32_t>()[0],"the first of the pair differs from record()");
  test_require(std::memcmp(logits_b.mapped(),alone.mapped(),rows*4)==0 &&
               token_b.data<int32_t>()[0]==token_alone.data<int32_t>()[0],"the second of the pair differs from record()");
  auto refused=test_value(ZeBatch::create(*context,8));
  test_require(!screen.score_pair(refused,pair.kernel,screen,nullptr,nullptr),"paired a screen with itself");
  for (const Qwen4ZeScreen::Buffers& bad:{Qwen4ZeScreen::Buffers{little,output,logits,token},
       {x_b,little,logits,token},{x_b,output,little,token}}) {
    test_require(!screen.record(refused,bad),"screened a short buffer");
    test_require(!screen.finish(refused,bad),"finished with a short buffer");
  }
  test_require(!screen.pack(refused,qwen4_test_zeros(*context,4)),"packed a short input");
  test_require(refused.size()==0,"a refused call recorded dispatches");
  // Again with much lower scores, all within the margin: the best scores of the first run must be gone.
  for (uint32_t i=0;i<width;++i) x_b.data<float>()[i]*=-1e-3f;
  test_ok(batch.run());
  test_require(token.data<int32_t>()[0]==int32_t(std::ranges::max_element(exact)-exact.begin()),
      "the screened choice kept an earlier run's best score");
}
