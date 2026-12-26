#include "reference/base/screen.hpp"
#include "format/q8_codec.hpp"
#include "format/screen_codec.hpp"

#include <algorithm>
#include <cmath>
#include <vector>

namespace zero {
Status screen_scores(std::span<const uint8_t> raw, std::span<const float> x, std::span<float> output) {
  const size_t row_bytes=x.size()/kQ8BlockValues*kQ8BlockBytes;
  if (x.empty() || x.size()%kQ8BlockValues || output.empty() || raw.size()%row_bytes ||
      raw.size()/row_bytes!=output.size())
    return failure("screen: rows must be whole Q8_0 blocks");
  if (!std::ranges::all_of(x,[](float v) { return std::isfinite(v); }))
    return failure("screen: an activation is not finite",ErrorCode::validation);
  const size_t blocks=x.size()/kQ8BlockValues;
  std::vector<float> scales(blocks);
  std::vector<int> q(x.size());
  for (size_t b=0;b<blocks;++b) {
    const auto values=x.subspan(b*kQ8BlockValues,kQ8BlockValues);
    float peak=0.f;
    for (const float v:values) peak=std::max(peak,std::fabs(v));
    scales[b]=peak/127.f;
    const float inverse=peak>0.f?127.f/peak:0.f;
    // As screen_pack: for a peak so small that 127 / peak is infinite, fmax turns 0 * inf into -127.
    for (size_t i=0;i<kQ8BlockValues;++i)
      q[b*kQ8BlockValues+i]=int(std::nearbyint(std::fmin(std::fmax(values[i]*inverse,-127.f),127.f)));
  }
  std::vector<float> row(x.size()), scores(output.size());
  for (size_t r=0;r<scores.size();++r) {
    ZERO_CHECK(q8_decode_row(raw.subspan(r*row_bytes,row_bytes),row));
    float sum=0.f;
    for (size_t b=0;b<blocks;++b) {
      ZERO_ASSIGN(block,screen_fit(std::span<const float,32>(row.data()+b*kQ8BlockValues,kQ8BlockValues)));
      int dot=0;
      for (uint32_t i=0;i<kQ8BlockValues;++i) dot+=screen_level(block,i)*q[b*kQ8BlockValues+i];
      sum+=float(dot)*(0.5f*screen_step(block)*scales[b]);
    }
    scores[r]=sum;
  }
  std::ranges::copy(scores,output.begin());
  return {};
}
}
