#include "reference/kv_nvfp4.hpp"
#include "core/test_support.hpp"

#include <algorithm>
#include <cmath>
#include <random>
#include <vector>

namespace {
using namespace zero;
using Bytes=std::vector<uint8_t>;

Bytes store(const std::vector<float>& row) {
  Bytes out(qwen4_nvfp4_bytes(row.size()));
  test_ok(qwen4_nvfp4_store(row,out));
  return out;
}
std::vector<float> load(const Bytes& in) {
  std::vector<float> row(in.size()*16/9);
  test_ok(qwen4_nvfp4_load(in,row));
  return row;
}

void bf16() {
  test_require(qwen4_bf16(1.f+0x1p-8f)==1.f,"a BF16 tie rounds to the even mantissa");
  test_require(qwen4_bf16(1.f+3*0x1p-8f)==1.f+0x1p-6f,"a BF16 tie rounds up to an even mantissa");
  test_require(qwen4_bf16(1.f+0x1p-8f+0x1p-20f)==1.f+0x1p-7f,"past a tie BF16 rounds to the nearest");
  test_require(qwen4_bf16(-0.f)==0.f && std::signbit(qwen4_bf16(-0.f)),"BF16 keeps -0");
  test_require(std::isnan(qwen4_bf16(NAN)) && qwen4_bf16(INFINITY)==INFINITY,"BF16 keeps NaN and infinity");
}

void e4m3() {
  test_require(qwen4_e4m3(0x38)==1.f && qwen4_e4m3(0x39)==1.125f && qwen4_e4m3(0x7E)==448.f,"E4M3 normals");
  test_require(qwen4_e4m3(0x01)==0x1p-9f && qwen4_e4m3(0x07)==7*0x1p-9f && qwen4_e4m3(0x08)==0x1p-6f,
      "E4M3 subnormals up to the first normal");
  test_require(qwen4_e4m3(0xB8)==-1.f && std::isnan(qwen4_e4m3(0x7F)) && std::isnan(qwen4_e4m3(0xFF)),
      "E4M3 sign and NaN");
}

void e4m3_encode() {
  // Every byte but the NaNs is its own nearest code, and a value between two codes goes to the nearer one.
  for (uint32_t byte=0;byte<256;++byte) {
    if ((byte&0x7Fu)==0x7Fu) continue;
    test_require(qwen4_e4m3_encode(qwen4_e4m3(uint8_t(byte)))==byte,"an E4M3 value encodes to its own byte");
  }
  test_require(qwen4_e4m3_encode(1.0624f)==0x38 && qwen4_e4m3_encode(1.0626f)==0x39,"between 1 and 1.125");
  // Ties go to the even mantissa: 1.0625 to 1, 1.1875 to 1.25, 0x1p-10 to 0, 3 * 0x1p-10 to 2 * 0x1p-9.
  test_require(qwen4_e4m3_encode(1.0625f)==0x38 && qwen4_e4m3_encode(1.1875f)==0x3A,"ties to even in the normals");
  test_require(qwen4_e4m3_encode(0x1p-10f)==0x00 && qwen4_e4m3_encode(3*0x1p-10f)==0x02,"ties to even in the subnormals");
  test_require(qwen4_e4m3_encode(0x1p-11f)==0x00 && qwen4_e4m3_encode(-0x1p-11f)==0x80,"small values keep the sign of zero");
  // Saturates at 448 (a finite-saturating cast, as Triton's); infinity too; NaN is 0x7F.
  test_require(qwen4_e4m3_encode(448.f)==0x7E && qwen4_e4m3_encode(464.f)==0x7E && qwen4_e4m3_encode(1e9f)==0x7E &&
      qwen4_e4m3_encode(-INFINITY)==0xFE,"saturates at 448");
  test_require(qwen4_e4m3_encode(NAN)==0x7F && qwen4_e4m3_round(0.3f)==qwen4_e4m3(qwen4_e4m3_encode(0.3f)),"NaN, round");
}

void codes() {
  // Every E2M1 value and its negation at scale 1 (amax 6): codes 0 to 15, value 2b low, 2b + 1 high.
  const std::vector<float> grid{0,.5f,1,1.5f,2,3,4,6,-0.f,-.5f,-1,-1.5f,-2,-3,-4,-6};
  const Bytes packed=store(grid);
  test_require(packed==Bytes{0x10,0x32,0x54,0x76,0x98,0xBA,0xDC,0xFE,0x38},"the grid packs to codes 0..15");
  const auto back=load(packed);
  test_require(back==grid && std::signbit(back[8]),"the grid loads back exactly, -0 included");
  // Midpoints round to the even code; the next float past them to the nearer value.
  const auto up=[](float x) { return std::nextafter(x,INFINITY); };
  const auto down=[](float x) { return std::nextafter(x,0.f); };
  const std::vector<float> ties{.25f,.75f,1.25f,1.75f,2.5f,3.5f,5,6,
                                up(.25f),down(.75f),up(1.25f),down(1.75f),up(2.5f),down(3.5f),up(5),0};
  test_require(load(store(ties))==std::vector<float>{0,1,1,2,2,4,4,6,.5f,.5f,1.5f,1.5f,3,3,6,0},
      "midpoints round to even codes");
}

void scales() {
  const auto scale=[](float amax) { std::vector<float> row(16); row[3]=amax; return store(row)[8]; };
  // amax * (1/6) in FP32, rounded to E4M3: 6.375 and 7.125 land on midpoints (1.0625, 1.1875).
  test_require(scale(6)==0x38 && scale(6.375f)==0x38 && scale(6.4f)==0x39 && scale(7.125f)==0x3A,
      "the scale is amax / 6 rounded to E4M3, ties to even");
  test_require(scale(18*0x1p-9f)==0x03 && scale(1e-6f)==0x01 && scale(0)==0x01,"small scales clamp to 2^-9");
  test_require(scale(6000)==0x7E,"large scales clamp to 448");
  test_require(load(store({6000,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}))[0]==6*448.f,"a clamped group saturates at 6 * 448");
  test_require(store(std::vector<float>(16,-0.f))==Bytes{0x88,0x88,0x88,0x88,0x88,0x88,0x88,0x88,0x01},
      "-0 keeps its sign bit");
  // Each group's scale follows the packed codes: group 1 (amax 12) has scale 2.
  std::vector<float> two(32);
  two[0]=6; two[16]=12; two[17]=-3;
  const Bytes packed=store(two);
  test_require(packed.size()==18 && packed[16]==0x38 && packed[17]==0x40 && packed[8]==0xB7,
      "scales follow the codes, one per group");
}

void non_finite() {
  // A NaN or infinity stores the NaN scale; the codes are taken against 448.
  std::vector<float> nan_group(16);
  nan_group[0]=NAN; nan_group[1]=1; nan_group[2]=-3000; nan_group[3]=1000;
  const Bytes packed=store(nan_group);
  test_require(packed[16/2]==0x7F && packed[0]==0x00 && packed[1]==(0x0F|0x40),"a NaN group's scale is NaN");
  test_require(std::isnan(load(packed)[1]),"a NaN group loads as NaN");
  std::vector<float> inf_group(16);
  inf_group[5]=-INFINITY;
  const Bytes inf_packed=store(inf_group);
  test_require(inf_packed[8]==0x7F && inf_packed[2]==0xF0,"an infinite group's scale is NaN, its code 7");
}

void cache_row() {
  // BF16 first: 0.25 + 2^-20 is past the first midpoint in FP32, on it in BF16.
  std::vector<float> row(16);
  row[0]=.25f+0x1p-20f; row[1]=6;
  test_require(load(store(row))[0]==.5f,"in FP32 the value rounds up");
  test_ok(qwen4_nvfp4_round(row));
  test_require(row[0]==0 && row[1]==6,"the cache rounds to BF16 before quantizing");
}

// The most a round trip may lose, checked from the format's definition rather than the encoder's thresholds: the
// scale is an E4M3 value nearest amax / 6, and no other code under that scale is nearer any value than the stored one.
// With normal scales (amax from about 0.09 to 2688) that bounds every error by the scale, and storing a loaded row
// again changes nothing.
void loss() {
  std::mt19937 rng(5);
  std::uniform_real_distribution<float> exponent(-3.f,11.f), unit(-1.f,1.f);
  for (int round=0;round<20000;++round) {
    std::vector<float> row(16);
    const float magnitude=std::exp2(exponent(rng));
    for (float& x:row) x=magnitude*unit(rng);
    float amax=0;
    for (const float x:row) amax=std::max(amax,std::abs(x));
    if (amax<0.1f || amax>2600.f) continue;
    const Bytes packed=store(row);
    const float s=qwen4_e4m3(packed[8]), target=amax*(1.f/6.f);
    for (uint32_t byte=1;byte<0x7F;++byte)
      test_require(std::abs(s-target)<=std::abs(qwen4_e4m3(uint8_t(byte))-target),"the scale is the nearest E4M3");
    const auto back=load(packed);
    for (size_t i=0;i<16;++i) {
      const float error=std::abs(back[i]-row[i]);
      for (const float code:{0.f,.5f,1.f,1.5f,2.f,3.f,4.f,6.f})
        test_require(error<=std::abs(std::abs(row[i])-code*s),"the code is the nearest one");
      test_require(error<=s && std::signbit(back[i])==std::signbit(row[i]),"the error is at most the scale");
    }
    test_require(store(back)==packed,"storing a loaded row changes nothing");
  }
}

void shapes() {
  std::vector<float> row(15);
  Bytes out(9);
  test_require(!qwen4_nvfp4_store(row,out),"a row is whole groups of 16");
  row.resize(16);
  out.resize(10);
  test_require(!qwen4_nvfp4_store(row,out) && !qwen4_nvfp4_load(out,row),"a row is 9 bytes per group");
}
}

int main() {
  bf16();
  e4m3();
  e4m3_encode();
  codes();
  scales();
  non_finite();
  cache_row();
  loss();
  shapes();
}
