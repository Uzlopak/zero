// What `moe_hc_pack` computes, for each token t < elements (one work-group each). mixed[c] = shared[t][c] / (1 + exp(-gate[16t])),
// then for expert s < 8, mixed = fma(experts[t][s][c], routes[16t + 8 + s], mixed) in that order. For each stream s < 4, row
// r = 4t + s: injection = 2 / (1 + exp(-low[260t + 256 + s])) and x[r][c] = fma(mixed[c], injection, x[r][c]), written back.
// packed[r] holds x[r][c] * w[s][c], transposed within each 128-channel part: channel 128p + 16l + j goes to 128p + 8j + l.
// The shipped kernel writes no packed copy, so the cases do not compare packed: the variant pack-always writes it.
// norms[r] is 1 / sqrt(mean square of x[r] + epsilon), the squares summed in the kernel's order (see lane_square).
// Bytes past the live tokens stay zero; x keeps its input bytes there.
#include "studio/reference.hpp"
#include <cmath>
#include <cstring>

namespace zero {
namespace {
constexpr size_t kHidden=2048, kStreams=4, kExperts=8, kLowRow=260, kRouteRow=16, kGateRow=16, kPart=128, kLanes=8;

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

Result<std::vector<char>> studio_reference_moe_hc_pack(const StudioCase& spec, const StudioBytes& inputs) {
  const auto& args=spec.stages.front().args;
  if (args.size()!=10 || spec.outputs.empty())
    return failure("studio: moe_hc_pack takes x, w, packed, norms, shared, low, gate, experts, routes, epsilon and outputs");
  const auto x=inputs.find(args[0]), w=inputs.find(args[1]), shared=inputs.find(args[4]), low=inputs.find(args[5]),
             gate=inputs.find(args[6]), experts=inputs.find(args[7]), routes=inputs.find(args[8]);
  if (x==inputs.end() || w==inputs.end() || shared==inputs.end() || low==inputs.end() || gate==inputs.end() ||
      experts==inputs.end() || routes==inputs.end())
    return failure("studio: moe_hc_pack needs x, w, shared, low, gate, experts and routes as inputs");
  ZERO_ASSIGN(epsilon,parse_number<float>(args[9],"epsilon"));
  const size_t tokens=spec.elements;
  if (tokens==0) return failure("studio: moe_hc_pack needs elements = tokens");
  if (x->second.size()<tokens*kStreams*kHidden*4 || w->second.size()<kStreams*kHidden*4 ||
      shared->second.size()<tokens*kHidden*4 || low->second.size()<tokens*kLowRow*4 ||
      gate->second.size()<tokens*kGateRow*4 || experts->second.size()<tokens*kExperts*kHidden*4 ||
      routes->second.size()<tokens*kRouteRow*4)
    return failure("studio: moe_hc_pack needs its inputs to cover the live tokens");
  // Every output is computed; the case returns only the ones it lists, in its order. x keeps its input bytes
  // beyond the live rows, so it is seeded with the input even when it is not listed.
  std::map<std::string,std::vector<char>> outs;
  const auto sized=[&](const std::string& id) -> Result<size_t> {
    for (const auto& buffer:spec.buffers) if (buffer.name==id) return buffer.bytes;
    return failure("studio: moe_hc_pack has no buffer "+id);
  };
  for (const auto& id:spec.outputs) {
    ZERO_ASSIGN(size,sized(id));
    outs[id]=id==args[0]?x->second:std::vector<char>(size,0);
  }
  for (const std::string& need:{args[0],args[2],args[3]}) {
    if (outs.contains(need)) continue;
    ZERO_ASSIGN(size,sized(need));
    outs[need]=need==args[0]?x->second:std::vector<char>(size,0);
  }
  std::vector<char>& xo=outs[args[0]];
  std::vector<char>& pk=outs[args[2]];
  std::vector<char>& norms=outs[args[3]];
  const size_t rows=tokens*kStreams;
  if (xo.size()<rows*kHidden*4 || pk.size()<rows*kHidden*4 || norms.size()<rows*4)
    return failure("studio: moe_hc_pack outputs must cover the live tokens");
  for (size_t t=0;t<tokens;++t) {
    const float g=1.0f+std::exp(-load_f32(gate->second,t*kGateRow));
    std::vector<float> mixed(kHidden);
    for (size_t c=0;c<kHidden;++c) mixed[c]=load_f32(shared->second,t*kHidden+c)/g;
    for (size_t s=0;s<kExperts;++s) {
      const float r=load_f32(routes->second,t*kRouteRow+kExperts+s);
      for (size_t c=0;c<kHidden;++c)
        mixed[c]=std::fma(load_f32(experts->second,(t*kExperts+s)*kHidden+c), r, mixed[c]);
    }
    for (size_t s=0;s<kStreams;++s) {
      const size_t row=kStreams*t+s;
      const float injection=2.0f/(1.0f+std::exp(-load_f32(low->second,t*kLowRow+256+s)));
      std::vector<float> v(kHidden);
      for (size_t c=0;c<kHidden;++c) {
        v[c]=std::fma(mixed[c], injection, load_f32(x->second,row*kHidden+c));
        store_f32(xo,row*kHidden+c,v[c]);
        const size_t p=c/kPart, r=c%kPart, l=r/16, j=r%16;
        store_f32(pk,row*kHidden+p*kPart+j*kLanes+l,v[c]*load_f32(w->second,s*kHidden+c));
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
      store_f32(norms,row,float(1.0/std::sqrt(double(sum/float(kHidden)+epsilon))));
    }
  }
  std::vector<char> out;
  for (const auto& id:spec.outputs) out.insert(out.end(),outs[id].begin(),outs[id].end());
  return out;
}
}  // namespace zero
