// What `dense_q5k_gdn` computes for one token x of 2048 floats: 64 rates from Q8_0 rows (beta, then alpha), and y[r] from
// Q5_K rows of eight 176-byte blocks. The case's elements is the number of Q5_K rows; its grid is (64 + elements) / 8.
// Q8_0: as dense_proj_q8, the rows in tiles of eight (studio/q8_rows.hpp). Panel p of 16 weights belongs to lane p % 16; its products run over elements 7..0, 11..8,
// 15..12, the first plain and the rest fused; then sum = fma(product, scale, sum), one half scale per 32 weights. Lanes
// add up in pairs, each eight first.
// Q5_K: as dense_q5k. value = q * (d * scale_j) - dmin * min_j, q = nibble + 16 * fifth bit. Lane l takes values
// 4l+3 .. 4l of each of the block's eight sub-blocks and adds the four's dot to its sum. The lanes add up at distance 4, 2, 1.
#include "studio/q5k_rows.hpp"
#include "studio/q8_rows.hpp"
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
namespace {
constexpr size_t kWidth=2048, kRates=64, kBlock=176, kBlocks=kWidth/256, kPanels=kWidth/16;
constexpr int chain[16]={7,6,5,4,3,2,1,0,11,10,9,8,15,14,13,12};

float half_at(const char* p) {
  _Float16 v;
  std::memcpy(&v,p,2);
  return float(v);
}

float rate(const float* x, const char* words, const char* scales, size_t r) {
  float s[16]={};
  for (size_t p=0;p<kPanels;++p) {
    const size_t panel=r*kPanels+p;
    const auto weight=[&](int e) { return float(int8_t(words[panel*16+size_t(e)])); };
    float product=weight(chain[0])*x[p*16+size_t(chain[0])];
    for (int i=1;i<16;++i) product=std::fma(weight(chain[i]),x[p*16+size_t(chain[i])],product);
    s[p%16]=std::fma(product,half_at(scales+panel/2*2),s[p%16]);
  }
  const float low=((s[0]+s[1])+(s[2]+s[3]))+((s[4]+s[5])+(s[6]+s[7]));
  return low+(((s[8]+s[9])+(s[10]+s[11]))+((s[12]+s[13])+(s[14]+s[15])));
}

float row(const float* x, const char* weights) {
  float lanes[8]={};
  for (size_t b=0;b<kBlocks;++b) {
    const auto* block=reinterpret_cast<const unsigned char*>(weights)+b*kBlock;
    const unsigned char* s=block+4;
    const float d=half_at(weights+b*kBlock), dmin=half_at(weights+b*kBlock+2);
    for (size_t j=0;j<8;++j) {
      const unsigned scale=j<4?s[j]&63u:(s[j+4]&15u)|((s[j-4]>>6)<<4);
      const unsigned minimum=j<4?s[j+4]&63u:(s[j+4]>>4)|((s[j]>>6)<<4);
      const float ds=d*float(scale), low=dmin*float(minimum);
      for (size_t l=0;l<8;++l) {
        float dot=0.f;
        for (size_t t=4;t-->0;) {
          const size_t i=4*l+t;
          const unsigned byte=block[48+32*(j/2)+i];
          const unsigned q=((j&1)?byte>>4:byte&15u)|(((block[16+i]>>j)&1u)<<4);
          const float value=std::fma(float(q),ds,-low), a=x[b*256+j*32+i];
          dot=t==3?value*a:std::fma(value,a,dot);
        }
        lanes[l]+=dot;
      }
    }
  }
  for (size_t i=0;i<4;++i) lanes[i]+=lanes[i+4];
  return (lanes[0]+lanes[2])+(lanes[1]+lanes[3]);
}
}

Result<std::vector<char>> studio_reference_dense_q5k_gdn(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=6 || spec.outputs.empty())
    return failure("studio: dense_q5k_gdn takes x, weights, y, words, scales and rates");
  const auto x=inputs.find(args[0]), weights=inputs.find(args[1]), words=inputs.find(args[3]), scales=inputs.find(args[4]);
  if (x==inputs.end() || weights==inputs.end() || words==inputs.end() || scales==inputs.end())
    return failure("studio: dense_q5k_gdn needs x, weights, words and scales as inputs");
  const size_t rows=spec.elements;
  if (x->second.size()<kWidth*4 || weights->second.size()<rows*kBlocks*kBlock || words->second.size()<kRates*kWidth ||
      scales->second.size()<kRates*kPanels)
    return failure("studio: dense_q5k_gdn inputs are too small");
  std::vector<float> xs(kWidth);
  std::memcpy(xs.data(),x->second.data(),kWidth*4);
  if (rows%8) return failure("studio: dense_q5k_gdn rows come in groups of eight");
  const auto q5=studio_q5k_rows(weights->second,rows,kBlocks);
  const auto q8=studio_q8_rows(words->second,kRates,kWidth), halves=studio_q8_row_scales(scales->second,kRates,kWidth);
  std::vector<char> out;
  for (const auto& name:spec.outputs) {
    const bool first=name==args[2];
    if (!first && name!=args[5]) return failure("studio: dense_q5k_gdn outputs are y and rates");
    const size_t count=first?rows:kRates;
    size_t size=0;
    for (const auto& buffer:spec.buffers) if (buffer.name==name) size=buffer.bytes;
    if (size<count*4) return failure("studio: dense_q5k_gdn outputs are too small");
    const size_t at=out.size();
    out.resize(at+size,0);
    for (size_t r=0;r<count;++r) {
      const float v=first?row(xs.data(),q5.data()+r*kBlocks*kBlock)
                         :rate(xs.data(),q8.data(),halves.data(),r);
      std::memcpy(out.data()+at+r*4,&v,4);
    }
  }
  return out;
}
}
