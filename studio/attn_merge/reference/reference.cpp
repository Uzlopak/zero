// What `attn_merge` computes: for each query (token, head) and channel i < width, the attention output of its
// key segments, joined by their softmax peaks, times the sigmoid of the query's gate. A segment holds `width`
// values, then its peak and its sum. y = (sum_s v[s][i] * e^(p[s]-m)) / (sum_s t[s] * e^(p[s]-m)) * sigmoid(g[i]),
// with m the largest peak; the sums accumulate in segment order with fused multiply-adds, as the kernel does. Rows past
// step[1] tokens stay zero.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
namespace {
float word(const std::vector<char>& bytes, size_t index) {
  float value;
  std::memcpy(&value, bytes.data()+index*4, 4);
  return value;
}
}

Result<std::vector<char>> studio_reference_attn_merge(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || spec.outputs.size()!=1) return failure("studio: attn_merge takes partials, qg, y, step, heads, width, segments and outputs y");
  const auto partials=inputs.find(args[0]), qg=inputs.find(args[1]), step=inputs.find(args[3]);
  if (partials==inputs.end() || qg==inputs.end() || step==inputs.end() || step->second.size()<8)
    return failure("studio: attn_merge needs partials, qg and step as inputs");
  ZERO_ASSIGN(heads,parse_number<uint32_t>(args[4],"heads"));
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[5],"width"));
  ZERO_ASSIGN(segments,parse_number<uint32_t>(args[6],"segments"));
  if (!heads || !width || !segments) return failure("studio: attn_merge needs heads, width and segments above zero");
  uint32_t tokens;
  std::memcpy(&tokens,step->second.data()+4,4);
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t queries=size_t(tokens)*heads, stride=size_t(width)+2;
  const size_t live=queries*width;
  if (live!=spec.elements || live*4>size || queries*segments*stride*4>partials->second.size() ||
      queries*2*width*4>qg->second.size())
    return failure("studio: attn_merge needs elements = step[1] * heads * width, within its buffers");
  std::vector<char> out(size,0);
  for (size_t query=0;query<queries;++query) {
    const size_t base=query*segments*stride;
    float best=-INFINITY;
    for (uint32_t s=0;s<segments;++s) best=std::fmax(best,word(partials->second,base+s*stride+width));
    float sum=0.f;
    for (uint32_t s=0;s<segments;++s) {
      const float scale=std::exp(word(partials->second,base+s*stride+width)-best);
      sum=std::fma(word(partials->second,base+s*stride+width+1),scale,sum);
    }
    for (size_t i=0;i<width;++i) {
      float merged=0.f;
      for (uint32_t s=0;s<segments;++s) {
        const float scale=std::exp(word(partials->second,base+s*stride+width)-best);
        merged=std::fma(word(partials->second,base+s*stride+i),scale,merged);
      }
      const float gate=word(qg->second,query*2*width+width+i);
      const float y=merged/sum*(1.f/(1.f+std::exp(-gate)));
      std::memcpy(out.data()+(query*width+i)*4,&y,4);
    }
  }
  return out;
}
}
