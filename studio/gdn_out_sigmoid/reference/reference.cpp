// What `gdn_out_sigmoid` computes: for each token t < step[1] and head h < heads (128 channels a head),
// y = x / sqrt(mean(x^2) + eps) * w * sigmoid(z), with the kernel's order of the sum of squares and of the
// products. The eps is step[2] as float bits; the kernel's approximate rsqrt, exp2 and reciprocal are not copied.
#include "studio/reference.hpp"
#include <bit>
#include <cmath>
#include <cstring>

namespace zero {
namespace {
// Eight lanes of one register, as a tree of pairs.
float tree8(const float* v) { return ((v[0]+v[1])+(v[2]+v[3]))+((v[4]+v[5])+(v[6]+v[7])); }
}

Result<std::vector<char>> studio_reference_gdn_out_sigmoid(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=6 || spec.outputs.size()!=1) return failure("studio: gdn_out_sigmoid takes x, w, z, y, step, heads and outputs y");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]), z=inputs.find(args[2]), step=inputs.find(args[4]);
  ZERO_ASSIGN(heads,parse_number<uint32_t>(args[5],"heads"));
  if (x==inputs.end() || w==inputs.end() || z==inputs.end() || step==inputs.end() || step->second.size()<12)
    return failure("studio: gdn_out_sigmoid needs x, w, z and step as inputs");
  uint32_t tokens, epsilon_bits;
  std::memcpy(&tokens,step->second.data()+4,4);
  std::memcpy(&epsilon_bits,step->second.data()+8,4);
  const float epsilon=std::bit_cast<float>(epsilon_bits);
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t live=size_t(tokens)*heads*128;
  if (live!=spec.elements || live*4>size || live*4>x->second.size() || live*4>z->second.size() || 512>w->second.size())
    return failure("studio: gdn_out_sigmoid needs elements = step[1] * heads * 128, within its buffers");
  std::vector<char> out(size,0);
  for (size_t head=0;head<size_t(tokens)*heads;++head) {
    float xs[128], zs[128], ws[128], squares[128];
    std::memcpy(xs,x->second.data()+head*512,512);
    std::memcpy(zs,z->second.data()+head*512,512);
    std::memcpy(ws,w->second.data(),512);
    for (int c=0;c<128;++c) squares[c]=xs[c]*xs[c];
    // Sixteen channels a group: the low and high register of the group, then the groups added in order from zero.
    float total=0.f;
    for (int g=0;g<8;++g) total+=tree8(squares+16*g)+tree8(squares+16*g+8);
    const float scale=1.f/std::sqrt(std::fma(total,0.0078125f,epsilon));
    for (int c=0;c<128;++c) {
      const float gate=1.f/(1.f+std::exp2(zs[c]*-1.44269504f));
      const float y=xs[c]*scale*ws[c]*gate;
      std::memcpy(out.data()+(head*128+c)*4,&y,4);
    }
  }
  return out;
}
}
