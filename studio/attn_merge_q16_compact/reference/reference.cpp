// What `attn_merge_q16_compact` computes. For each row of the slice (token first+row) and head, the key segments
// (Z from the dense gate when nonzero, else 32) join by their softmax peaks into merged[c] and sum, as the kernel does
// with fused multiply-adds in segment order. The output v[c] = merged[c] / sum * sigmoid(gate[c]) is quantised per
// 32-channel block: a float scale max|v| / 32767 at words[block * m + token], then the rounded 16-bit values
// q = round(v * 32767 / max|v|) split into a high-byte plane and a low-byte plane, 8 tokens a tile.
// Tokens outside first..first+count-1 and the tail of the output stay zero.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>

namespace zero {
namespace {
constexpr uint32_t kWidth=256, kBlocks=8, kHeadStride=2*kWidth, kPartial=kWidth+2;

float load_float(const std::vector<char>& bytes, size_t index) {
  float value;
  std::memcpy(&value, bytes.data()+index*4, 4);
  return value;
}
}

Result<std::vector<char>> studio_reference_attn_merge_q16_compact(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || spec.outputs.size()!=1)
    return failure("studio: attn_merge_q16_compact takes partials, qg, words, m, heads, first, dense and outputs words");
  const auto partials=inputs.find(args[0]), qg=inputs.find(args[1]), dense=inputs.find(args[6]);
  if (partials==inputs.end() || qg==inputs.end() || dense==inputs.end() || dense->second.size()<12)
    return failure("studio: attn_merge_q16_compact needs partials, qg and dense (three words) as inputs");
  ZERO_ASSIGN(m,parse_number<uint32_t>(args[3],"m"));
  ZERO_ASSIGN(heads,parse_number<uint32_t>(args[4],"heads"));
  ZERO_ASSIGN(first,parse_number<uint32_t>(args[5],"first"));
  if (!m || !heads) return failure("studio: attn_merge_q16_compact needs m and heads above zero");
  uint32_t live_segments;
  std::memcpy(&live_segments,dense->second.data()+8,4);
  const size_t segments=live_segments?live_segments:32;
  const size_t count=spec.elements;
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t blocks=size_t(heads)*kBlocks;
  const size_t plane=size_t(m)*blocks;  // scales, then 8-token tiles of 128 words per block
  const size_t words=plane+size_t((m+7)/8)*blocks*128;
  if (first+count>m || words*4>size || count*heads*segments*kPartial*4>partials->second.size() ||
      count*heads*kHeadStride*4>qg->second.size())
    return failure("studio: attn_merge_q16_compact needs first + elements <= m, and its buffers to hold the slice");

  std::vector<uint32_t> out(words,0);
  for (size_t row=0;row<count;++row) {
    const size_t token=first+row;
    for (size_t head=0;head<heads;++head) {
      const size_t q=row*heads+head, base=q*segments*kPartial;
      float best=-INFINITY;
      for (size_t s=0;s<segments;++s) {
        const float peak=load_float(partials->second,base+s*kPartial+kWidth);
        if (peak>best) best=peak;
      }
      float sum=0.f;
      float merged[kWidth]={};
      for (size_t s=0;s<segments;++s) {
        const size_t at=base+s*kPartial;
        const float factor=std::exp2((load_float(partials->second,at+kWidth)-best)*1.44269504f);
        sum=std::fma(load_float(partials->second,at+kWidth+1),factor,sum);
        for (size_t c=0;c<kWidth;++c) merged[c]=std::fma(load_float(partials->second,at+c),factor,merged[c]);
      }
      float v[kWidth];
      for (size_t c=0;c<kWidth;++c) {
        const float gate=load_float(qg->second,q*kHeadStride+kWidth+c);
        v[c]=merged[c]*(1.f/sum)*(1.f/(1.f+std::exp2(gate*-1.44269504f)));
      }
      for (size_t group=0;group<kBlocks;++group) {
        const size_t block=head*kBlocks+group;
        float maxval=0.f;
        for (size_t k=0;k<32;++k) maxval=std::fmax(maxval,std::fabs(v[group*32+k]));
        const float inverse=maxval>0?32767.f*(1.f/maxval):0.f;
        out[block*m+token]=std::bit_cast<uint32_t>(maxval*(1.f/32767.f));
        const size_t at=plane+((token/8)*blocks+block)*128+(token%8)*8;
        for (size_t lane=0;lane<8;++lane) {
          uint32_t hi=0, lo=0;
          for (size_t c=0;c<4;++c) {
            const auto code=static_cast<int32_t>(std::nearbyint(v[group*32+4*lane+c]*inverse));
            hi|=uint32_t(uint8_t(code>>8))<<(8*c);
            lo|=uint32_t(uint8_t(code&255))<<(8*c);
          }
          out[at+lane]=hi;
          out[at+64+lane]=lo;
        }
      }
    }
  }
  std::vector<char> bytes(size,0);
  std::memcpy(bytes.data(),out.data(),out.size()*4);
  return bytes;
}
}
