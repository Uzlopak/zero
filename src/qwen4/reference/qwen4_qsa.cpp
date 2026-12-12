#include "qwen4/reference/qwen4_qsa.hpp"

#include "reference/qwen35_ops.hpp"

#include <algorithm>
#include <cmath>
#include <numeric>

namespace zero {
namespace {
// Each head of `x` RMS-normed with `norm` and rotated to `position`.
Status norm_rotate(std::span<float> x, std::span<const float> norm, uint32_t position, const Qwen4QsaShape& s) {
  for (size_t at=0;at<x.size();at+=s.width) {
    const auto head=x.subspan(at,s.width);
    ZERO_CHECK(qwen35_rms_norm(head,norm,s.epsilon));
    ZERO_CHECK(qwen35_rope(head,position,s.rope_dims,s.rope_base));
  }
  return {};
}
}

Status qwen4_qsa_pool(std::span<const float> raw, std::span<const float> norm, uint32_t first,
    const Qwen4QsaShape& s, std::span<float> pooled) {
  if (raw.size()!=size_t(s.pool)*s.width || pooled.size()!=s.width || norm.size()!=s.width)
    return failure("QSA pooling shape mismatch");
  // The members summed in order, then scaled: llama.cpp's and vLLM's mean.
  for (uint32_t i=0;i<s.width;++i) {
    float sum=raw[i];
    for (uint32_t m=1;m<s.pool;++m) sum+=raw[size_t(m)*s.width+i];
    pooled[i]=sum/float(s.pool);
  }
  return norm_rotate(pooled,norm,first,s);
}

Status qwen4_qsa_query(std::span<float> q, std::span<const float> norm, uint32_t position, const Qwen4QsaShape& s) {
  if (q.size()!=size_t(s.heads)*s.width || norm.size()!=s.width) return failure("QSA query shape mismatch");
  return norm_rotate(q,norm,position,s);
}

Status qwen4_qsa_scores(std::span<const float> q, std::span<const float> pooled, const Qwen4QsaShape& s,
    std::span<float> scores) {
  if (q.size()!=size_t(s.heads)*s.width || pooled.size()!=scores.size()*s.width)
    return failure("QSA score shape mismatch");
  for (size_t b=0;b<scores.size();++b) {
    const auto key=pooled.subspan(b*s.width,s.width);
    float score=0;
    for (uint32_t h=0;h<s.heads;++h) {
      float dot=0;
      for (uint32_t i=0;i<s.width;++i) dot+=q[size_t(h)*s.width+i]*key[i];
      score+=std::max(dot,0.f);
    }
    scores[b]=score;
  }
  return {};
}

bool qwen4_qsa_selects(uint32_t position, const Qwen4QsaShape& s) {
  return (uint64_t(position)+1)/s.pool>s.blocks;
}

Result<std::vector<uint32_t>> qwen4_qsa_cells(std::span<const float> scores, uint32_t position,
    const Qwen4QsaShape& s) {
  std::vector<uint32_t> cells;
  if (!qwen4_qsa_selects(position,s)) {
    cells.resize(size_t(position)+1);
    std::iota(cells.begin(),cells.end(),0u);
    return cells;
  }
  const uint32_t visible=(position+1)/s.pool;
  if (scores.size()!=visible) return failure("QSA selection needs one score per complete block");
  const auto score=[&](uint32_t b) { return std::isnan(scores[b])?0.f:scores[b]; };
  std::vector<uint32_t> order(visible);
  std::iota(order.begin(),order.end(),0u);
  // The best blocks first, the lower one on equal scores; then the kept ones back in position order.
  std::ranges::partial_sort(order,order.begin()+s.blocks,[&](uint32_t a, uint32_t b) {
    return score(a)>score(b) || (score(a)==score(b) && a<b);
  });
  order.resize(s.blocks);
  std::ranges::sort(order);
  for (const uint32_t b:order)
    for (uint32_t m=0;m<s.pool;++m) cells.push_back(b*s.pool+m);
  for (uint32_t p=visible*s.pool;p<=position;++p) cells.push_back(p);
  return cells;
}
}
