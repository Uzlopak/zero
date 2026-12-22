// What `qsa_keys` computes, for tokens = step[1] from first = step[0]: token t sits at position first + t and its raw
// key k[t] (128 floats) goes to keys[position]. When the token selects (more than `blocks` complete blocks of 4 are
// visible), its four query heads in q[t] are RMS-normed with q_norm and rotated to the position, in place. When it
// completes a block (position + 1 a multiple of 4), the block's pooled key, the mean of its four raw keys in position
// order, is RMS-normed with k_norm and rotated to the block's first position, and goes to pooled[block].
// RMS norm: the squares are summed in groups of 8 lanes (lane i with i + 4, then (0 + 2) + (1 + 3)), the 16 group
// sums in order, then 1 / sqrt(sum / 128 + epsilon). Rotation: the first `rope` dims, pair i with i + rope / 2 at
// angle = position * base^(-2 pair / rope), as fma(x, cos, partner * sin) with the partner negated in the first half.
// q and keys start from their input bytes; pooled starts at zero.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
namespace {
constexpr uint32_t width=128, heads=4, pool=4;

float float_at(const std::vector<char>& bytes, size_t index) {
  float value;
  std::memcpy(&value,bytes.data()+index*4,4);
  return value;
}
uint32_t word_at(const std::vector<char>& bytes, size_t index) {
  uint32_t value;
  std::memcpy(&value,bytes.data()+index*4,4);
  return value;
}
void set_float(std::vector<char>& bytes, size_t index, float value) { std::memcpy(bytes.data()+index*4,&value,4); }

float sum_squares(const float* v) {
  float total=0.f;
  for (uint32_t g=0;g<width/8;++g) {
    float sq[8];
    for (uint32_t i=0;i<8;++i) sq[i]=v[8*g+i]*v[8*g+i];
    const float a0=sq[0]+sq[4], a1=sq[1]+sq[5], a2=sq[2]+sq[6], a3=sq[3]+sq[7];
    total+=(a0+a2)+(a1+a3);
  }
  return total;
}

// One row of 128 values, in place: normed with the weight, then the first `rope` dims rotated to angle position.
void normalize_row(float* v, const float* weight, uint32_t rope, uint32_t at, float epsilon, float base) {
  const float inverse=1.f/std::sqrt(sum_squares(v)/float(width)+epsilon);
  float x[width];
  for (uint32_t i=0;i<width;++i) x[i]=v[i]*inverse*weight[i];
  const uint32_t half=rope/2;
  for (uint32_t i=0;i<width;++i) {
    v[i]=x[i];
    if (i>=rope) continue;
    const uint32_t pair=i<half?i:i-half, partner=i<half?i+half:i-half;
    const float frequency=std::pow(base,-2.f*float(pair)/float(rope));
    const float angle=float(at)*frequency;
    const float signed_partner=i<half?-x[partner]:x[partner];
    v[i]=std::fma(x[i],std::cos(angle),signed_partner*std::sin(angle));
  }
}
}  // namespace

Result<std::vector<char>> studio_reference_qsa_keys(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=9 || spec.outputs.size()!=3 || spec.outputs[0]!=args[0] || spec.outputs[1]!=args[2] ||
      spec.outputs[2]!=args[3])
    return failure("studio: qsa_keys takes q, k, keys, pooled, q_norm, k_norm, step, rope, blocks and outputs q, keys, pooled");
  const auto need=[&](size_t index) -> Result<const std::vector<char>*> {
    const auto it=inputs.find(args[index]);
    if (it==inputs.end()) return failure("studio: qsa_keys needs "+args[index]+" as an input");
    return &it->second;
  };
  ZERO_ASSIGN(q_in,need(0));
  ZERO_ASSIGN(k,need(1));
  ZERO_ASSIGN(keys_in,need(2));
  ZERO_ASSIGN(q_norm,need(4));
  ZERO_ASSIGN(k_norm,need(5));
  ZERO_ASSIGN(step,need(6));
  ZERO_ASSIGN(rope,parse_number<uint32_t>(args[7],"rope"));
  ZERO_ASSIGN(blocks,parse_number<uint32_t>(args[8],"blocks"));
  if (step->size()<16 || rope>width || rope%2) return failure("studio: qsa_keys needs step of 16 bytes and an even rope up to 128");
  const uint32_t first=word_at(*step,0), tokens=word_at(*step,1);
  float epsilon, base;
  std::memcpy(&epsilon,step->data()+8,4);
  std::memcpy(&base,step->data()+12,4);
  const size_t last=size_t(first)+tokens;
  const auto size_of=[&](const std::string& name) {
    for (const auto& b:spec.buffers) if (b.name==name) return b.bytes;
    return size_t(0);
  };
  const size_t q_size=size_of(args[0]), keys_size=size_of(args[2]), pooled_size=size_of(args[3]);
  if (spec.elements!=tokens || tokens==0 || spec.stages.front().launch.grid[0]<tokens)
    return failure("studio: qsa_keys needs elements = step[1], and at least that many groups");
  if (q_in->size()!=q_size || keys_in->size()!=keys_size || k->size()<size_t(tokens)*width*4 ||
      q_size<size_t(tokens)*heads*width*4 || keys_size<last*width*4 || pooled_size<(last/pool)*width*4 ||
      q_norm->size()<width*4 || k_norm->size()<width*4)
    return failure("studio: qsa_keys buffers are too small for its step");
  std::vector<float> weight_q(width), weight_k(width);
  for (uint32_t i=0;i<width;++i) { weight_q[i]=float_at(*q_norm,i); weight_k[i]=float_at(*k_norm,i); }

  std::vector<float> q(size_t(tokens)*heads*width), keys(last*width,0.f), pooled((last/pool)*width,0.f);
  for (size_t i=0;i<q.size();++i) q[i]=float_at(*q_in,i);
  for (size_t i=0;i<size_t(first)*width;++i) keys[i]=float_at(*keys_in,i);
  for (uint32_t t=0;t<tokens;++t) {
    const uint32_t position=first+t;
    for (uint32_t i=0;i<width;++i) keys[size_t(position)*width+i]=float_at(*k,size_t(t)*width+i);
    if ((position+1)/pool>blocks)
      for (uint32_t r=0;r<heads;++r) normalize_row(&q[(size_t(t)*heads+r)*width],weight_q.data(),rope,position,epsilon,base);
    if ((position+1)%pool==0) {
      const uint32_t start=position+1-pool;
      float block[width]={};
      for (uint32_t m=0;m<pool;++m)
        for (uint32_t i=0;i<width;++i) block[i]+=keys[size_t(start+m)*width+i];
      for (uint32_t i=0;i<width;++i) block[i]/=float(pool);
      normalize_row(block,weight_k.data(),rope,start,epsilon,base);
      for (uint32_t i=0;i<width;++i) pooled[size_t(start/pool)*width+i]=block[i];
    }
  }
  std::vector<char> out(q_in->begin(),q_in->end());
  out.insert(out.end(),keys_in->begin(),keys_in->end());
  out.resize(q_size+keys_size+pooled_size,0);
  for (size_t i=0;i<q.size();++i) set_float(out,i,q[i]);
  for (size_t i=0;i<keys.size();++i) set_float(out,q_size/4+i,keys[i]);
  for (size_t i=0;i<pooled.size();++i) set_float(out,(q_size+keys_size)/4+i,pooled[i]);
  return out;
}
}  // namespace zero
