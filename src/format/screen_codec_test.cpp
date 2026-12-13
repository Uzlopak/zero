// The 2-bit draft screen: fit, code layout and approximate row scores.
#include "format/screen_codec.hpp"
#include "format/q8_codec.hpp"
#include "core/test_support.hpp"

#include <cmath>
#include <limits>
#include <cstring>
#include <random>
#include <vector>

namespace {
using namespace zero;

// The four levels are exact at +-1 and +-3 half steps.
void levels_round_trip() {
  std::array<float,32> w{};
  for (uint32_t i=0;i<32;++i) w[i]=0.25f*(i%4==0?-3.f:i%4==1?-1.f:i%4==2?1.f:3.f);
  w[5]=0.75f;
  const auto block=test_value(screen_fit(w));
  const float step=screen_step(block);
  for (uint32_t i=0;i<32;++i) {
    const float got=0.5f*step*float(screen_level(block,i));
    test_require(std::fabs(got-w[i])<1e-6f,"screen level round trip");
  }
}

// Weight a*4+i of a 16-weight half sits in byte i of its word, at bit 2a.
void code_layout() {
  std::array<float,32> w{};
  w.fill(-1.5f);
  w[16+2*4+3]=1.5f;
  const auto block=test_value(screen_fit(w));
  test_require(block.codes[0]==0u,"screen low half");
  test_require(block.codes[1]==(3u<<(3*8+2*2)),"screen code position");
}

void zero_block() {
  const std::array<float,32> w{};
  const auto block=test_value(screen_fit(w));
  test_require(screen_step(block)==0.f,"zero screen block");
}

std::vector<uint8_t> q8_rows(std::mt19937& rng, uint32_t rows, uint32_t k) {
  std::vector<uint8_t> raw(size_t(rows)*k/32*34);
  const uint16_t half=0x3c00;  // 1.0
  for (size_t b=0;b<raw.size()/34;++b) {
    std::memcpy(raw.data()+b*34,&half,2);
    for (size_t i=0;i<32;++i) raw[b*34+2+i]=uint8_t(int8_t(int(rng()%255)-127));
  }
  return raw;
}

// A row aligned with the activation must outrank unrelated rows, and the
// approximate score must stay near the exact one.
void scores_rank() {
  constexpr uint32_t k=2048, rows=64, hit=37;
  std::mt19937 rng(7);
  auto raw=q8_rows(rng,rows,k);
  std::vector<float> x(k);
  std::uniform_real_distribution<float> uniform(-1.f,1.f);
  for (float& v:x) v=uniform(rng);
  for (uint32_t i=0;i<k;++i) raw[size_t(hit)*(k/32*34)+i/32*34+2+i%32]=uint8_t(int8_t(std::nearbyint(x[i]*127.f)));
  std::vector<float> scores(rows);
  test_value(screen_scores(raw,x,scores));
  const size_t row_bytes=k/32*34;
  const float best=test_value(q8_dot_row(std::span<const uint8_t>(raw).subspan(hit*row_bytes,row_bytes),x));
  test_require(std::fabs(scores[hit]-best)<0.15f*std::fabs(best),"screen score far from exact");
  for (uint32_t r=0;r<rows;++r)
    if (r!=hit) test_require(scores[r]<scores[hit],"screen ranked an unrelated row first");
}

// Weights past what an FP16 step can span take the largest finite step rather than an all-zero block.
void large_weights() {
  for (const float magnitude:{1e5f,1e8f}) {
    std::array<float,32> w{};
    w.fill(magnitude);
    w[0]=-magnitude;
    const auto block=test_value(screen_fit(w));
    test_require(screen_step(block)==65504.f,"large weights: the step saturates");
    test_require(screen_level(block,0)==-3 && screen_level(block,1)==3,"large weights: the levels keep the sign");
  }
}

void rejects_non_finite() {
  for (const float bad:{std::numeric_limits<float>::quiet_NaN(),std::numeric_limits<float>::infinity()}) {
    std::array<float,32> w{};
    w.fill(1.f);
    w[7]=bad;
    test_require(!screen_fit(w),"accepted a non-finite weight");
    std::vector<float> x(32,1.f), out(1);
    x[7]=bad;
    std::mt19937 rng(1);
    test_require(!screen_scores(q8_rows(rng,1,32),x,out),"accepted a non-finite activation");
  }
}

void weight_index_wraps() {
  std::array<float,32> w{};
  w.fill(-1.5f);
  w[3]=1.5f;
  const auto block=test_value(screen_fit(w));
  test_require(screen_level(block,32+3)==screen_level(block,3),"screen weight index wraps at 32");
}

void zero_activation() {
  std::mt19937 rng(3);
  const std::vector<float> x(64);
  std::vector<float> out(2,1.f);
  test_ok(screen_scores(q8_rows(rng,2,64),x,out));
  test_require(out[0]==0.f && out[1]==0.f,"a zero activation scores zero");
}

void rejects_shapes() {
  std::vector<float> x(33), whole(32), out(1), none;
  std::vector<uint8_t> raw(34), two(68);
  test_require(!screen_scores(raw,x,out),"accepted a partial block");
  test_require(!screen_scores(raw,none,out),"accepted no activation");
  test_require(!screen_scores(raw,whole,none),"accepted no output");
  test_require(!screen_scores(two,whole,out),"accepted more rows than outputs");
}
}

int main() {
  levels_round_trip(); code_layout(); zero_block(); scores_rank(); large_weights(); rejects_non_finite();
  weight_index_wraps(); zero_activation(); rejects_shapes();
  return 0;
}
