// What `attn_prep` computes, for tokens = step[1] from position step[0]. Groups (heads + kv, tokens): group g < heads
// normalizes query head g, read from qg's rows of [heads][2 * width] floats (its first width floats); the other groups
// normalize key rows of k. Each row is RMS-normalized over width (the sum of squares in a fixed 16-lane order), scaled
// by the weight (k_w or q_w), and rotated over its first rope dims: pair i with i + rope / 2 by
// angle = (position + token) * rope_base^(-2 * pair / rope). Queries go to q; keys go to keys and the raw values of
// v go to values, both at row position + token. Bytes the kernel does not write stay zero.
// Math is the exact function (rsqrt, exp2, log2, sin, cos), not the GPU's approximate one.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
namespace {
// Sum of 16 values in the kernel's order: ((a0+a1)+(a2+a3)) + ((a4+a5)+(a6+a7)), then the upper half the same way.
float sum16(const float (&a)[16]) {
  const float low=((a[0]+a[1])+(a[2]+a[3]))+((a[4]+a[5])+(a[6]+a[7]));
  return low+(((a[8]+a[9])+(a[10]+a[11]))+((a[12]+a[13])+(a[14]+a[15])));
}

float read_float(const std::vector<char>& bytes, size_t at) {
  float v;
  std::memcpy(&v,bytes.data()+at,4);
  return v;
}

// One row of `width` values: raw[i] for i < width, with the group's weight; writes the normalized, rotated row to out.
void prepare_row(const float* raw, const float* weight, uint32_t width, uint32_t rope, uint32_t at, float epsilon,
                 float base, float* out) {
  float partial[8];
  for (uint32_t g=0;g<8;++g) {
    float a[16];
    for (uint32_t l=0;l<16;++l) {
      const uint32_t lane=16*g+l;
      a[l]=std::fma(raw[lane],raw[lane],raw[lane+128]*raw[lane+128]);
    }
    partial[g]=sum16(a);
  }
  float total=0.f;
  for (uint32_t g=0;g<8;++g) total+=partial[g];
  const float scale=1.f/std::sqrt(std::fma(total,1.f/float(width),epsilon));
  const uint32_t half=rope/2;
  for (uint32_t i=0;i<width;++i) {
    float result=raw[i]*scale*weight[i];
    if (i<rope) {
      const uint32_t pair=i<half?i:i-half, other=i<half?i+half:i-half;
      const float angle=float(at)*std::exp2((-2.f*float(pair)*(1.f/float(rope)))*std::log2(base));
      const float partner=raw[other]*scale*weight[other];
      const float signed_partner=i<half?-partner:partner;
      result=std::fma(result,std::cos(angle),signed_partner*std::sin(angle));
    }
    out[i]=result;
  }
}
}  // namespace

Result<std::vector<char>> studio_reference_attn_prep(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=13 || spec.outputs.size()!=3)
    return failure("studio: attn_prep takes qg, q_w, k_w, q, k, v, keys, values, step, heads, kv, width, rope and outputs q, keys, values");
  const auto need=[&](size_t index) -> Result<const std::vector<char>*> {
    const auto it=inputs.find(args[index]);
    if (it==inputs.end()) return failure("studio: attn_prep needs "+args[index]+" as an input");
    return &it->second;
  };
  ZERO_ASSIGN(qg,need(0));
  ZERO_ASSIGN(q_w,need(1));
  ZERO_ASSIGN(k_w,need(2));
  ZERO_ASSIGN(k,need(4));
  ZERO_ASSIGN(v,need(5));
  ZERO_ASSIGN(step,need(8));
  ZERO_ASSIGN(heads,parse_number<uint32_t>(args[9],"heads"));
  ZERO_ASSIGN(kv,parse_number<uint32_t>(args[10],"kv"));
  ZERO_ASSIGN(width,parse_number<uint32_t>(args[11],"width"));
  ZERO_ASSIGN(rope,parse_number<uint32_t>(args[12],"rope"));
  if (step->size()<16 || width!=256 || heads==0 || kv==0 || rope==0 || rope%2 || rope>width)
    return failure("studio: attn_prep needs step of 16 bytes, width 256, heads and kv above 0, an even rope within width");
  uint32_t position, tokens;
  std::memcpy(&position,step->data(),4);
  std::memcpy(&tokens,step->data()+4,4);
  const float epsilon=read_float(*step,8), base=read_float(*step,12);
  if (tokens!=spec.elements) return failure("studio: attn_prep needs elements = step[1]");

  size_t q_size=0, keys_size=0, values_size=0;
  for (const auto& buffer:spec.buffers) {
    if (buffer.name==spec.outputs[0]) q_size=buffer.bytes;
    if (buffer.name==spec.outputs[1]) keys_size=buffer.bytes;
    if (buffer.name==spec.outputs[2]) values_size=buffer.bytes;
  }
  const size_t rows_q=size_t(tokens)*heads, rows_k=size_t(position)+tokens, live_k=size_t(tokens)*kv;
  if (qg->size()<rows_q*2*width*4 || q_w->size()<width*4 || k_w->size()<width*4 || k->size()<live_k*width*4 ||
      v->size()<live_k*width*4 || q_size<rows_q*width*4 || keys_size<rows_k*kv*width*4 || values_size<rows_k*kv*width*4)
    return failure("studio: attn_prep needs its inputs and outputs to hold tokens rows");

  std::vector<char> q(q_size,0), keys(keys_size,0), values(values_size,0);
  float weight_q[256], weight_k[256];
  for (uint32_t i=0;i<width;++i) {
    weight_q[i]=read_float(*q_w,i*4);
    weight_k[i]=read_float(*k_w,i*4);
  }
  float row[256];
  for (uint32_t token=0;token<tokens;++token) {
    const uint32_t at=position+token;
    for (uint32_t head=0;head<heads;++head) {
      const size_t source=(size_t(token)*heads+head)*2*width;
      std::vector<float> raw(2*width);
      for (uint32_t i=0;i<2*width;++i) raw[i]=read_float(*qg,(source+i)*4);
      prepare_row(raw.data(),weight_q,width,rope,at,epsilon,base,row);
      for (uint32_t i=0;i<width;++i) {
        const float x=row[i];
        std::memcpy(q.data()+((size_t(token)*heads+head)*width+i)*4,&x,4);
      }
    }
    for (uint32_t slot=0;slot<kv;++slot) {
      const size_t source=(size_t(token)*kv+slot)*width;
      std::vector<float> raw(width);
      for (uint32_t i=0;i<width;++i) raw[i]=read_float(*k,(source+i)*4);
      prepare_row(raw.data(),weight_k,width,rope,at,epsilon,base,row);
      for (uint32_t i=0;i<width;++i) {
        const size_t dst=(size_t(at)*kv+slot)*width+i;
        std::memcpy(keys.data()+dst*4,row+i,4);
        const float value=read_float(*v,(source+i)*4);
        std::memcpy(values.data()+dst*4,&value,4);
      }
    }
  }
  std::vector<char> out;
  out.insert(out.end(),q.begin(),q.end());
  out.insert(out.end(),keys.begin(),keys.end());
  out.insert(out.end(),values.begin(),values.end());
  return out;
}
}  // namespace zero
