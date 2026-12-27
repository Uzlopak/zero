// What `qsa_score_e4m3` and `qsa_score_e4m3_pair` compute: for each token t of the run (elements of them) whose position p
// sees more than `blocks` blocks, visible = (p + 1) / 4 > blocks, scores[t * stride + b] for every b < visible is the sum over
// the four heads of max(q_h . k_b, 0), with q the token's four heads of 128 floats and k_b the 128 E4M3 bytes of pooled block
// b. Other scores are not written. The dot products follow the kernels' order, which fixes the rounding: lane l of eight takes
// the float4 columns l, l + 8, l + 16, l + 24 of a head; each float4 is a chain of fused multiply-adds starting from the w
// product, then z, y, x; a lane adds its four columns in order; lanes l and l + 4 are added, and the pairs (0 + 2) and
// (1 + 3) last. A case that names the pair kernel gets queries with their low 16 bits cleared, which is how it reads them.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>
#include <limits>

namespace zero {
namespace {
constexpr size_t kHeads=4, kWidth=128, kLanes=8, kColumns=4;  // float4 columns: kColumns * kLanes = 32 per head

float e4m3(uint8_t byte) {
  const int e=byte>>3&15, m=byte&7;
  if ((byte&127)==127) return std::numeric_limits<float>::quiet_NaN();
  const float size=e ? std::ldexp(float(8+m),e-10) : std::ldexp(float(m),-9);
  return byte&128 ? -size : size;
}

// One float4 of a lane: components 3, 2, 1, 0 in that order.
float float4_dot(const float* q, const float* k) {
  float acc=k[3]*q[3];
  acc=std::fma(q[2],k[2],acc);
  acc=std::fma(q[1],k[1],acc);
  return std::fma(q[0],k[0],acc);
}

// The 128-dim dot product of one head in the kernels' lane order.
float head_dot(const float* q, const float* k) {
  float lane[kLanes];
  for (size_t l=0;l<kLanes;++l) {
    float part=0.f;
    for (size_t c=0;c<kColumns;++c) {
      const size_t d=(c*kLanes+l)*4;
      part=part+float4_dot(q+d,k+d);
    }
    lane[l]=part;
  }
  float half[4];
  for (size_t i=0;i<4;++i) half[i]=lane[i]+lane[i+4];
  return (half[0]+half[2])+(half[1]+half[3]);
}
}

Result<std::vector<char>> studio_reference_qsa_score_e4m3(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  const bool pair=spec.stages.front().kernel=="qsa_score_e4m3_pair";
  if (args.size()<6 || spec.outputs.size()!=1)
    return failure("studio: qsa_score_e4m3 takes q, pooled, scores, steps, blocks, stride and outputs scores");
  const auto q=inputs.find(args[0]), pooled=inputs.find(args[1]), steps=inputs.find(args[3]);
  if (q==inputs.end() || pooled==inputs.end() || steps==inputs.end())
    return failure("studio: qsa_score_e4m3 needs q, pooled and steps as inputs");
  ZERO_ASSIGN(blocks,parse_number<uint32_t>(args[4],"blocks"));
  ZERO_ASSIGN(stride,parse_number<uint32_t>(args[5],"stride"));
  size_t size=0;
  for (const auto& buffer:spec.buffers) if (buffer.name==spec.outputs[0]) size=buffer.bytes;
  const size_t tokens=spec.elements, row=kHeads*kWidth;
  if (tokens==0 || size_t(stride)*tokens*4>size || tokens*row*4>q->second.size() || tokens*16>steps->second.size())
    return failure("studio: qsa_score_e4m3 needs elements tokens of q, steps and a scores row of stride floats each");
  std::vector<float> query(tokens*row);
  for (size_t i=0;i<query.size();++i) {
    uint32_t bits;
    std::memcpy(&bits,q->second.data()+i*4,4);
    if (pair) bits&=0xffff0000u;
    std::memcpy(&query[i],&bits,4);
  }
  std::vector<char> out(size,0);
  for (size_t t=0;t<tokens;++t) {
    uint32_t position;
    std::memcpy(&position,steps->second.data()+t*16,4);
    const uint64_t visible=(uint64_t(position)+1)/4;
    if (visible<=blocks) continue;
    if (visible>stride || visible*kWidth>pooled->second.size())
      return failure("studio: qsa_score_e4m3 needs every visible block inside its row and pooled");
    for (size_t b=0;b<visible;++b) {
      float key[kWidth];
      for (size_t i=0;i<kWidth;++i) key[i]=e4m3(uint8_t(pooled->second[b*kWidth+i]));
      float score=0.f;
      for (size_t h=0;h<kHeads;++h) {
        const float dot=head_dot(query.data()+t*row+h*kWidth,key);
        const float kept=dot>=0.f ? dot : 0.f;
        score=score+kept;
      }
      std::memcpy(out.data()+(t*stride+b)*4,&score,4);
    }
  }
  return out;
}
}
