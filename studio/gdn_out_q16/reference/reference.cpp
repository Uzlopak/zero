// What `gdn_out_q16` computes, for every token (below m = step[1]) and head (below heads):
//   y[c] = (x[c] * scale) * w[c] * sigmoid(z[c]),  scale = 1 / sqrt(mean of x^2 over the head's 128 channels + eps),
// with eps = step[2] as a float. Each 32-channel block (block = 4 * head + j) is quantised to int16 codes:
//   peak = max |y| over the block, words[block * m + token] = peak / 32767 (float bits),
//   code = rint(y * (32767 / peak)), or 0 when peak is 0.
// The codes sit in 8-token tiles: for tile = token / 8, dest = m * blocks + (tile * blocks + block) * 128 + (token % 8) * 8.
// Lane l of the block holds channels 32j + 4l .. 32j + 4l + 3. Its high bytes (code >> 8) are the uint at dest + l,
// its low bytes (code & 255) the uint at dest + 64 + l, with the channel of lowest index in the lowest byte.
#include "studio/reference.hpp"
#include <algorithm>
#include <bit>
#include <cmath>
#include <cstring>

namespace zero {
namespace {
float float_at(const std::vector<char>& bytes, size_t index) {
  float value;
  std::memcpy(&value,bytes.data()+4*index,4);
  return value;
}
void put_word(std::vector<char>& out, size_t index, uint32_t word) { std::memcpy(out.data()+4*index,&word,4); }
}

Result<std::vector<char>> studio_reference_gdn_out_q16(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=6 || spec.outputs.size()!=1) return failure("studio: gdn_out_q16 takes x, w, z, words, step, heads and outputs words");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]), z=inputs.find(args[2]), step=inputs.find(args[4]);
  if (x==inputs.end() || w==inputs.end() || z==inputs.end() || step==inputs.end() || step->second.size()<12)
    return failure("studio: gdn_out_q16 needs x, w, z and step as inputs");
  ZERO_ASSIGN(heads,parse_number<uint32_t>(args[5],"heads"));
  uint32_t tokens;
  float eps;
  std::memcpy(&tokens,step->second.data()+4,4);
  std::memcpy(&eps,step->second.data()+8,4);
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t blocks=size_t(heads)*4, channels=size_t(heads)*128, m=tokens;
  const size_t words=m*blocks+(m+7)/8*blocks*128;
  if (heads==0 || spec.elements!=m*channels || m*channels*4>x->second.size() || m*channels*4>z->second.size()
      || w->second.size()<512 || words*4>size)
    return failure("studio: gdn_out_q16 needs elements = step[1] * heads * 128, and words for its tiles");

  std::vector<char> out(size,0);
  float v[128], gate[128], y[128];
  for (size_t token=0;token<m;++token)
    for (size_t head=0;head<heads;++head) {
      const size_t row=(token*heads+head)*128;
      for (size_t c=0;c<128;++c) {
        v[c]=float_at(x->second,row+c);
        const float z_value=float_at(z->second,row+c);
        gate[c]=1.f/(1.f+std::exp2(z_value*-1.44269504f));
      }
      // Per 8 lanes of each 32-channel block: pairwise (x*x) sums, then the lane pairs (0,1)(2,3) and (4,5)(6,7)
      // are added into the head's sum in block order, as the kernel's subgroup reduction does.
      float sum=0.f;
      for (size_t j=0;j<4;++j) {
        float lane[8];
        for (size_t l=0;l<8;++l) {
          const float* c=v+32*j+4*l;
          const float q0=c[0]*c[0], q1=c[1]*c[1], q2=c[2]*c[2], q3=c[3]*c[3];
          lane[l]=(q0+q1)+(q2+q3);
        }
        sum+=(lane[0]+lane[1])+(lane[2]+lane[3]);
        sum+=(lane[4]+lane[5])+(lane[6]+lane[7]);
      }
      const float scale=1.f/std::sqrt(std::fma(sum,0.0078125f,eps));
      for (size_t c=0;c<128;++c) {
        const float weight=float_at(w->second,c);
        y[c]=v[c]*scale*weight*gate[c];
      }
      for (size_t j=0;j<4;++j) {
        const size_t block=head*4+j;
        float peak=0.f;
        for (size_t c=32*j;c<32*j+32;++c) peak=std::max(peak,std::fabs(y[c]));
        put_word(out,block*m+token,std::bit_cast<uint32_t>(peak*(1.f/32767.f)));
        const float inverse=peak>0.f?32767.f*(1.f/peak):0.f;
        const size_t dest=m*blocks+((token/8)*blocks+block)*128+(token%8)*8;
        for (size_t l=0;l<8;++l) {
          uint32_t high=0,low=0;
          for (size_t k=0;k<4;++k) {
            const int code=int(std::nearbyint(y[32*j+4*l+k]*inverse));
            high|=uint32_t((code>>8)&255)<<(8*k);
            low|=uint32_t(code&255)<<(8*k);
          }
          put_word(out,dest+l,high);
          put_word(out,dest+64+l,low);
        }
      }
    }
  return out;
}
}
