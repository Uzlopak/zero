#include "q2_head_proxy.hpp"
#include "q8_codec.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <limits>
#include <numeric>

namespace zero {
namespace {
float half(uint16_t bits) { return float(std::bit_cast<_Float16>(bits)); }
uint16_t pack_half(float value) { return std::bit_cast<uint16_t>(static_cast<_Float16>(value)); }
[[nodiscard]] Result<uint64_t> blocks(uint32_t k,uint32_t n) {
  const uint64_t count=uint64_t(k/32)*n;
  if (!k || k%32 || !n || count>SIZE_MAX/34) return failure("invalid Q2 head shape");
  return count;
}
}
Result<Q2HeadProxy> make_q2_head_proxy(std::span<const uint8_t> q8,uint32_t k,uint32_t n) {
  ZERO_ASSIGN(count,blocks(k,n));
  if (q8.size()!=count*34) return failure("Q2 source must contain complete Q8 rows");
  if (!q8_scales_are_finite(q8)) return failure("Q2 proxy needs finite Q8 scales",ErrorCode::unsupported);
  Q2HeadProxy out{k,n,std::vector<uint32_t>(count*2),std::vector<uint32_t>((count+1)/2)};
  for (uint64_t b=0;b<count;++b) {
    std::array<float,32> values{};
    ZERO_CHECK(q8_decode_row(q8.subspan(size_t(b)*34,34),values));
    float amax=0;
    for (float value:values) amax=std::max(amax,std::abs(value));
    if (amax==0) continue;
    const uint16_t bits=pack_half(amax/3.f);
    const float d=half(bits);
    if (!(d>0) || !std::isfinite(d))
      return failure("Q2 group scale is outside FP16 range",ErrorCode::unsupported);
    // Two uint words hold 32 two-bit codes, low coefficient first. Scale
    // pairs count blocks, not rows, so an odd K32 row can cross a scale word.
    out.scales[b/2]|=uint32_t(bits)<<(16*(b&1));
    for (uint32_t j=0;j<32;++j) {
      uint32_t code=0;double best=std::numeric_limits<double>::infinity();
      for (uint32_t level=0;level<4;++level) {
        const double error=std::abs(double(values[j])-(int(level)*2-3)*double(d));
        if (error<best) {best=error;code=level;}
      }
      out.payload[b*2+j/16]|=code<<(2*(j%16));
    }
  }
  return out;
}
Result<std::vector<float>> score_q2_head(const Q2HeadProxy& w,std::span<const float> x,
    uint32_t visible,float cap) {
  ZERO_ASSIGN(count,blocks(w.k,w.n));
  if (!visible || visible>w.n || x.size()!=w.k || !std::isfinite(cap) ||
      w.payload.size()!=count*2 || w.scales.size()!=(count+1)/2)
    return failure("invalid Q2 score shape or buffers");
  for (float value:x) if (!std::isfinite(value)) return failure("nonfinite Q2 activation");
  for (uint64_t b=0;b<count;++b) {
    const float d=half(uint16_t(w.scales[b/2]>>(16*(b&1))));
    if (!std::isfinite(d) || d<0) return failure("invalid Q2 proxy scale");
  }
  std::vector<float> out(visible);
  const uint32_t groups=w.k/32;
  for (uint32_t row=0;row<visible;++row) {
    double sum=0;
    for (uint32_t g=0;g<groups;++g) {
      const uint64_t b=uint64_t(row)*groups+g;
      const double d=half(uint16_t(w.scales[b/2]>>(16*(b&1))));
      for (uint32_t j=0;j<32;++j) {
        const int code=int((w.payload[b*2+j/16]>>(2*(j%16)))&3u);
        sum+=(code*2-3)*d*double(x[g*32+j]);
      }
    }
    out[row]=float(cap>0?double(cap)*std::tanh(sum/cap):sum);
    if (!std::isfinite(out[row])) return failure("Q2 score overflow",ErrorCode::unsupported);
  }
  return out;
}
Result<std::vector<uint32_t>> q2_head_candidates(const Q2HeadProxy& w,std::span<const float> x,
    uint32_t visible,uint32_t budget,float cap) {
  if (!budget || budget>64) return failure("Q2 candidate budget must be 1..64");
  ZERO_ASSIGN(scores,score_q2_head(w,x,visible,cap));
  std::vector<uint32_t> ids(visible);std::iota(ids.begin(),ids.end(),0);
  const uint32_t kept=std::min(budget,visible);
  std::partial_sort(ids.begin(),ids.begin()+kept,ids.end(),[&](uint32_t a,uint32_t b) {
    return scores[a]>scores[b] || (scores[a]==scores[b] && a<b);
  });
  ids.resize(kept);
  return ids;
}
}
