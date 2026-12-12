#include "reference/dflash2/reference.hpp"
#include "reference/dflash2/conv.hpp"
#include "reference/dflash2/reference_ops.hpp"

#include <algorithm>
#include <cmath>

namespace zero {
namespace {
std::unexpected<Error> invalid(const std::string& detail) {
  return failure("DFlash 2 reference: "+detail,ErrorCode::validation);
}

}

Result<Dflash2Reference> Dflash2Reference::create(Dflash2Weights weights) {
  const auto& c=weights.config;
  const size_t h=c.hidden, q=size_t(c.heads)*c.head_dim, kv=size_t(c.kv_heads)*c.head_dim;
  const size_t projected=size_t(2)*c.conv_kernel*(h/c.conv_group);
  if (!c.layers || !c.heads || !c.kv_heads || c.heads%c.kv_heads || c.head_dim%2 || h%c.conv_group || c.targets.empty() ||
      weights.layers.size()!=c.layers || weights.fc.size()!=h*c.targets.size()*h || weights.hidden_norm.size()!=h ||
      weights.norm.size()!=h || weights.selector_gate.size()!=size_t(c.rank)*h) return invalid("weights disagree with the configuration");
  for (const auto& l:weights.layers)
    if (l.input_norm.size()!=h || l.post_norm.size()!=h || l.q_norm.size()!=c.head_dim || l.k_norm.size()!=c.head_dim ||
        l.q.size()!=q*h || l.k.size()!=kv*h || l.v.size()!=kv*h || l.o.size()!=h*q || l.gate.size()!=size_t(c.ff)*h ||
        l.up.size()!=size_t(c.ff)*h || l.down.size()!=h*size_t(c.ff) ||
        l.attention_base.size()!=size_t(2)*c.conv_kernel*h || l.mlp_base.size()!=size_t(2)*c.conv_kernel*h ||
        l.attention_projection.size()!=projected*h || l.mlp_projection.size()!=projected*h)
      return invalid("a layer disagrees with the configuration");
  Dflash2Reference ref(std::move(weights));
  ref.keys_.resize(c.layers);
  ref.values_.resize(c.layers);
  return ref;
}

Status Dflash2Reference::ingest(std::span<const float> taps, uint32_t rows, uint32_t start) {
  const auto& c=w_.config;
  const size_t h=c.hidden, wide=h*c.targets.size(), kv=size_t(c.kv_heads)*c.head_dim;
  if (start>held_) return invalid("ingest would leave a gap before position "+std::to_string(start));
  if (taps.size()!=size_t(rows)*wide) return invalid("tap rows have the wrong size");
  for (uint32_t r=0;r<rows;++r) {
    const uint32_t position=start+r;
    auto context=matvec(w_.fc,h,wide,taps.subspan(size_t(r)*wide,wide));
    rms_norm(context,w_.hidden_norm,c.epsilon);
    for (uint32_t l=0;l<c.layers;++l) {
      const auto& layer=w_.layers[l];
      auto key=matvec(layer.k,kv,h,context);
      prepare_heads(key,c.kv_heads,c.head_dim,layer.k_norm,c.epsilon,position,c.rope_theta);
      const auto value=matvec(layer.v,kv,h,context);
      if (keys_[l].size()<size_t(position+1)*kv) { keys_[l].resize(size_t(position+1)*kv); values_[l].resize(size_t(position+1)*kv); }
      std::ranges::copy(key,keys_[l].begin()+ptrdiff_t(position*kv));
      std::ranges::copy(value,values_[l].begin()+ptrdiff_t(position*kv));
    }
  }
  held_=std::max(held_,start+rows);
  return {};
}

Result<std::vector<float>> Dflash2Reference::gates(std::span<const float> normed, uint32_t rows) const {
  const auto& c=w_.config;
  if (normed.size()!=size_t(rows)*c.hidden) return invalid("normed rows have the wrong size");
  std::vector<float> out;
  for (uint32_t r=0;r<rows;++r) {
    const auto gate=matvec(w_.selector_gate,c.rank,c.hidden,normed.subspan(size_t(r)*c.hidden,c.hidden));
    out.insert(out.end(),gate.begin(),gate.end());
  }
  return out;
}
}
