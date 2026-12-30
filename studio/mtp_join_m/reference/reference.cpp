// What `mtp_join_m` computes: for each token t and stream s (four streams), joined[t][s] holds
// [norm(e_t) * enorm, norm(h[t])[s] * hnorm[s]], where norm(x)[i] = x[i] * r and r = 1 / sqrt(mean(x^2) + epsilon)
// over the width for e and over all 4 * width of a token for h. Layout: e [t][width], h [t][4][width], enorm [width],
// hnorm [4][width], joined [t][4][2][width]. Elements of joined past the tokens stay zero.
// The sum of squares follows the kernel's order: 128 work-items each keep four fused lane sums over
// i = 4 * item + 512 k, combine them as ((x + y) + z) + w, each group of eight items reduces as
// (a0 + a2) + (a1 + a3) with a_i = v_i + v_(i+4), and the sixteen group sums add in order from zero.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
namespace {
constexpr uint32_t kStreams=4, kItems=128, kGroup=8, kGroups=16;

float word(const std::vector<char>& bytes, size_t index) {
  float value;
  std::memcpy(&value, bytes.data()+index*4, 4);
  return value;
}

// Sum of squares of x[base .. base+width), in the kernel's reduction order.
float sum_of_squares(const std::vector<float>& x, size_t base, uint32_t width) {
  float item[kItems];
  for (uint32_t id=0;id<kItems;++id) {
    float acc[4]={0.f,0.f,0.f,0.f};
    for (uint32_t i=4*id;i<width;i+=4*kItems)
      for (uint32_t c=0;c<4;++c) acc[c]=std::fma(x[base+i+c],x[base+i+c],acc[c]);
    item[id]=acc[0]+acc[1]+acc[2]+acc[3];
  }
  float total=0.f;
  for (uint32_t g=0;g<kGroups;++g) {
    const float* v=item+g*kGroup;
    const float a0=v[0]+v[4], a1=v[1]+v[5], a2=v[2]+v[6], a3=v[3]+v[7];
    total+=(a0+a2)+(a1+a3);
  }
  return total;
}
}

Result<std::vector<char>> studio_reference_mtp_join_m(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=7 || spec.outputs.size()!=1) return failure("studio: mtp_join_m takes e, h, enorm, hnorm, joined, width, epsilon and outputs joined");
  const auto e=inputs.find(args[0]), h=inputs.find(args[1]), enorm=inputs.find(args[2]), hnorm=inputs.find(args[3]);
  if (e==inputs.end() || h==inputs.end() || enorm==inputs.end() || hnorm==inputs.end())
    return failure("studio: mtp_join_m needs e, h, enorm and hnorm as inputs");
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[5],"width"));
  ZERO_ASSIGN(epsilon,parse_number<float>(args[6],"epsilon"));
  if (width==0 || width%256!=0) return failure("studio: mtp_join_m needs a width that is a multiple of 256");
  const size_t tokens=spec.elements;
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t w=width;
  if (tokens==0 || tokens*kStreams*2*w*4>size || tokens*w*4>e->second.size() ||
      tokens*kStreams*w*4>h->second.size() || w*4>enorm->second.size() || kStreams*w*4>hnorm->second.size())
    return failure("studio: mtp_join_m needs elements = tokens, with joined, e, h, enorm and hnorm sized to match");
  std::vector<float> ev(tokens*w), hv(tokens*kStreams*w), en(w), hn(kStreams*w);
  for (size_t i=0;i<ev.size();++i) ev[i]=word(e->second,i);
  for (size_t i=0;i<hv.size();++i) hv[i]=word(h->second,i);
  for (size_t i=0;i<en.size();++i) en[i]=word(enorm->second,i);
  for (size_t i=0;i<hn.size();++i) hn[i]=word(hnorm->second,i);
  std::vector<char> out(size,0);
  const auto store=[&](size_t at, float value) { std::memcpy(out.data()+at*4,&value,4); };
  for (size_t t=0;t<tokens;++t) {
    const float re=1.0f/std::sqrt(sum_of_squares(ev,t*w,width)/float(width)+epsilon);
    // One norm over the token's four streams: a quarter of their sum of squares is the mean, over the width.
    const float rh=1.0f/std::sqrt(sum_of_squares(hv,t*kStreams*w,kStreams*width)*0.25f/float(width)+epsilon);
    for (uint32_t s=0;s<kStreams;++s) {
      const size_t row=t*kStreams*w+s*w;
      const size_t joined=(t*kStreams+s)*2*w;
      for (size_t i=0;i<w;++i) {
        store(joined+i,ev[t*w+i]*re*en[i]);
        store(joined+w+i,hv[row+i]*rh*hn[s*w+i]);
      }
    }
  }
  return out;
}
}
