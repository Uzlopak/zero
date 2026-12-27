// What `asr_decoder_attention` computes (studio/asr_decoder_attention/asr_decoder_attention.cl): for row < rows and
// head < 16, the query is work[row*3072 + head*128 ..][128] and it sees keys/values k < end = first + row + 1 of
// key head head/2 (keys and values: [k][8 heads][128] BF16). score[k] = bf16(bf16(dot) * 1/sqrt(128)), softmax with
// a polynomial exp, the sum in eight stripes, weights rounded to BF16, temp[row*2048 + head*128 + i] = bf16 of the
// weighted value sum, added in key order. `scores` is scratch and is not an output.
#include "studio/reference.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <limits>

namespace zero {
namespace {
float wide(uint16_t x) { return std::bit_cast<float>(uint32_t(x)<<16); }
uint16_t narrow(float x) {
  const auto u=std::bit_cast<uint32_t>(x);
  return uint16_t((u+0x7fffu+((u>>16)&1u))>>16);
}
float exponential(float d) {
  if (d<-104.0f) return 0.0f;
  const float q=std::rint(d*1.4426950408889634f);
  float s=std::fma(q,-0.693145751953125f,d);
  s=std::fma(q,-1.428606765330187045e-06f,s);
  float u=0.000198527617612853646278381f;
  u=std::fma(u,s,0.00139304355252534151077271f);
  u=std::fma(u,s,0.00833336077630519866943359f);
  u=std::fma(u,s,0.0416664853692054748535156f);
  u=std::fma(u,s,0.166666671633720397949219f);
  u=std::fma(u,s,0.5f);
  u=1.0f+std::fma(s*s,u,s);
  return std::isnan(u)?u:std::ldexp(u,int(q));
}
}

Result<std::vector<char>> studio_reference_asr_decoder_attention(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || spec.outputs.size()!=1)
    return failure("studio: asr_decoder_attention takes work, keys, values, temp, scores, first, rows");
  ZERO_ASSIGN(first,parse_number<uint32_t>(args[5],"first"));
  ZERO_ASSIGN(rows,parse_number<uint32_t>(args[6],"rows"));
  const auto work=inputs.find(args[0]), keys=inputs.find(args[1]), values=inputs.find(args[2]);
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t end_all=size_t(first)+rows;
  if (work==inputs.end() || keys==inputs.end() || values==inputs.end() || !rows ||
      work->second.size()<size_t(rows)*6144 || keys->second.size()<end_all*2048 || values->second.size()<end_all*2048 ||
      size<size_t(rows)*4096 || spec.elements!=size_t(rows)*2048)
    return failure("studio: asr_decoder_attention needs elements = rows * 2048, within its buffers");
  const auto read=[](const std::vector<char>& from, size_t element) {
    uint16_t x;
    std::memcpy(&x,from.data()+element*2,2);
    return x;
  };
  std::vector<char> out(size,0);
  std::vector<float> score(end_all);
  for (uint32_t row=0;row<rows;++row)
    for (uint32_t head=0;head<16;++head) {
      const uint32_t end=first+row+1;
      const size_t h=size_t(head/2)*128, q=size_t(row)*3072+head*128;
      float maximum=-std::numeric_limits<float>::infinity();
      for (uint32_t k=0;k<end;++k) {
        float sum=0;
        for (uint32_t j=0;j<128;++j)
          sum=std::fma(wide(read(work->second,q+j)),wide(read(keys->second,size_t(k)*1024+h+j)),sum);
        score[k]=wide(narrow(wide(narrow(sum))*0.08838834764831845f));
        maximum=std::fmax(maximum,score[k]);
      }
      for (uint32_t k=0;k<end;++k) score[k]=exponential(score[k]-maximum);
      float stripe[8]={};
      for (uint32_t k=0;k<end;++k) stripe[k%8]+=score[k];
      float four[4];
      for (int i=0;i<4;++i) four[i]=stripe[i]+stripe[i+4];
      const float reciprocal=1.0f/((four[0]+four[2])+(four[1]+four[3]));
      for (uint32_t k=0;k<end;++k) score[k]=wide(narrow(score[k]*reciprocal));
      for (uint32_t i=0;i<128;++i) {
        float sum=0;
        for (uint32_t k=0;k<end;++k) sum=std::fma(score[k],wide(read(values->second,size_t(k)*1024+h+i)),sum);
        const uint16_t y=narrow(sum);
        std::memcpy(out.data()+(size_t(row)*2048+head*128+i)*2,&y,2);
      }
    }
  return out;
}
}
