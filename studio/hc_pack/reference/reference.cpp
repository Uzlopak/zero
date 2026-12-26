// What `hc_pack` computes, for each stream s < elements / 2048 (token s / 4, gate s % 4). With combine, x[s]
// first takes block[t] scaled by the gate 2 / (1 + exp(-low[t][256 + s % 4])), fused as x = fma(block, gate, x), and
// the new x is written back. packed[s] then holds x * w at each channel, transposed within its 128-channel part:
// channel 128 p + 16 l + j goes to 128 p + 8 j + l, with w taken at stream s % 4. norms[s] is 1 / sqrt(mean square
// of x[s] + epsilon), the mean square summed in the kernel's order (see dot4, lane_square). Bytes past the live
// streams stay zero; an output that is also an input (x) keeps its input bytes beyond the live streams. The shipped
// kernel writes no packed copy, so the cases do not compare packed: it is what the variant pack-always writes.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
namespace {
constexpr size_t kHidden=2048, kLowRow=260, kPart=128, kLanes=8;

float load_f32(const std::vector<char>& bytes, size_t index) {
  float value;
  std::memcpy(&value, bytes.data()+index*4, 4);
  return value;
}

void store_f32(std::vector<char>& bytes, size_t index, float value) {
  std::memcpy(bytes.data()+index*4, &value, 4);
}

// Four channels of one lane: the squares fuse from the last channel down, the first one a plain product.
float dot4(const float* v) {
  float acc=v[3]*v[3];
  acc=std::fma(v[2], v[2], acc);
  acc=std::fma(v[1], v[1], acc);
  return std::fma(v[0], v[0], acc);
}

// One lane's 16 channels: four groups of four, added in order.
float lane_square(const float* v) {
  return ((dot4(v)+dot4(v+4))+dot4(v+8))+dot4(v+12);
}
}  // namespace

Result<std::vector<char>> studio_reference_hc_pack(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=8 || spec.outputs.empty())
    return failure("studio: hc_pack takes x, w, packed, norms, block, low, epsilon, combine and outputs");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]), block=inputs.find(args[4]), low=inputs.find(args[5]);
  if (x==inputs.end() || w==inputs.end() || block==inputs.end() || low==inputs.end())
    return failure("studio: hc_pack needs x, w, block and low as inputs");
  ZERO_ASSIGN(epsilon,parse_number<float>(args[6],"epsilon"));
  ZERO_ASSIGN(combine,parse_number<uint32_t>(args[7],"combine"));
  if (spec.elements==0 || spec.elements%kHidden) return failure("studio: hc_pack needs elements = streams * 2048");
  const size_t streams=spec.elements/kHidden, tokens=(streams+3)/4;
  if (x->second.size()<streams*kHidden*4 || w->second.size()<4*kHidden*4 || block->second.size()<tokens*kHidden*4 ||
      low->second.size()<tokens*kLowRow*4)
    return failure("studio: hc_pack needs its inputs to cover the live streams");
  // Every output is computed; the case returns only the ones it lists, in its order. x is an output that keeps its
  // input bytes unless combine rewrites the live streams.
  std::map<std::string,std::vector<char>> outs;
  const auto sized=[&](const std::string& id) -> Result<size_t> {
    for (const auto& buffer:spec.buffers) if (buffer.name==id) return buffer.bytes;
    return failure("studio: hc_pack has no buffer "+id);
  };
  for (const auto& id:spec.outputs) {
    ZERO_ASSIGN(size,sized(id));
    outs[id]=id==args[0]?x->second:std::vector<char>(size,0);
  }
  for (const std::string& need:{args[0],args[2],args[3]}) {
    if (!outs.contains(need)) {
      ZERO_ASSIGN(size,sized(need));
      outs[need]=std::vector<char>(size,0);
    }
  }
  std::vector<char>& xo=outs[args[0]];
  std::vector<char>& pk=outs[args[2]];
  std::vector<char>& norms=outs[args[3]];
  if (xo.size()<streams*kHidden*4 || pk.size()<streams*kHidden*4 || norms.size()<streams*4)
    return failure("studio: hc_pack outputs must cover the live streams");
  const bool rewrite_x=combine!=0;
  std::vector<float> v(kHidden);
  for (size_t s=0;s<streams;++s) {
    const size_t t=s/4, g=s%4;
    const float gate=2.0f/(1.0f+std::exp(-load_f32(low->second,t*kLowRow+256+g)));
    for (size_t c=0;c<kHidden;++c) {
      float value=load_f32(x->second,s*kHidden+c);
      if (combine) value=std::fma(load_f32(block->second,t*kHidden+c), gate, value);
      v[c]=value;
      if (rewrite_x) store_f32(xo,s*kHidden+c,value);
      const size_t p=c/kPart, r=c%kPart, l=r/16, j=r%16;
      store_f32(pk,s*kHidden+p*kPart+j*kLanes+l,value*load_f32(w->second,g*kHidden+c));
    }
    // Per part, the 8 lanes sum as a tree: lane i with i+4, then with i+2, then with i+1. The 16 parts then add in order.
    float sum=0.0f;
    for (size_t p=0;p<kHidden/kPart;++p) {
      float sq[kLanes], y[4], z[2];
      for (size_t l=0;l<kLanes;++l) sq[l]=lane_square(v.data()+p*kPart+l*16);
      for (size_t i=0;i<4;++i) y[i]=sq[i]+sq[i+4];
      for (size_t i=0;i<2;++i) z[i]=y[i]+y[i+2];
      sum+=z[0]+z[1];
    }
    store_f32(norms,s,float(1.0/std::sqrt(double(sum*(1.0f/2048.0f)+epsilon))));
  }
  std::vector<char> out;
  for (const auto& id:spec.outputs) out.insert(out.end(),outs[id].begin(),outs[id].end());
  return out;
}
}  // namespace zero
