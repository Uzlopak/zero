#include "reference/qwen-image/ops.hpp"
#include "core/parallel.hpp"
#include "format/qwen4_decode.hpp"
#include <algorithm>
#include <cmath>
#include <limits>
#include <numeric>

namespace zero::qwen_image {
Result<std::vector<float>> linear(const Matrix& w, std::span<const float> input) {
  if (!w.columns || !w.rows || input.size()%w.columns) return failure("Qwen-Image: input width differs from the weight");
  ZERO_ASSIGN(row_bytes,qwen4_row_bytes(w.type,w.columns));
  if (w.raw.size()!=row_bytes*w.rows) return failure("Qwen-Image: weight size mismatch",ErrorCode::validation);
  const size_t tokens=input.size()/w.columns;
  std::vector<float> out(tokens*w.rows);
  ZERO_CHECK(parallel_ranges(w.rows,8,[&](size_t first,size_t last)->Status {
    std::vector<float> row(w.columns);
    for (size_t r=first;r<last;++r) {
      ZERO_CHECK(qwen4_decode_row(w.type,w.raw.subspan(r*row_bytes,row_bytes),row));
      for (size_t t=0;t<tokens;++t) {
        float sum=0;
        for (size_t c=0;c<w.columns;++c) sum+=row[c]*input[t*w.columns+c];
        out[t*w.rows+r]=sum;
      }
    }
    return {};
  }));
  return out;
}

Result<std::vector<float>> decode_vector(const Matrix& w) {
  if (w.rows!=1) return failure("Qwen-Image: expected a vector");
  std::vector<float> out(w.columns);
  ZERO_CHECK(qwen4_decode_row(w.type,w.raw,out));
  return out;
}

void rms_norm_rows(std::span<float> x, std::span<const float> scale, float epsilon) {
  for (size_t at=0;at+scale.size()<=x.size();at+=scale.size()) {
    float sum=0;
    for (size_t i=0;i<scale.size();++i) sum+=x[at+i]*x[at+i];
    const float factor=1.0f/std::sqrt(sum/static_cast<float>(scale.size())+epsilon);
    for (size_t i=0;i<scale.size();++i) x[at+i]*=factor*scale[i];
  }
}

void layer_norm_rows(std::span<float> x, uint32_t width, float epsilon) {
  for (size_t at=0;at+width<=x.size();at+=width) {
    const auto row=x.subspan(at,width);
    float mean=0, variance=0;
    for (const float value:row) mean+=value;
    mean/=static_cast<float>(width);
    for (const float value:row) variance+=(value-mean)*(value-mean);
    variance/=static_cast<float>(width);
    const float factor=1.0f/std::sqrt(variance+epsilon);
    for (float& value:row) value=(value-mean)*factor;
  }
}

Result<std::vector<float>> attention(std::span<const float> q, std::span<const float> keys,
    std::span<const float> values, uint32_t width, uint32_t head_dim, std::span<const uint32_t> visible_keys) {
  if (!head_dim || !width || width%head_dim || q.size()%width || keys.size()%width || keys.empty() ||
      values.size()!=keys.size())
    return failure("Qwen-Image: attention shapes differ");
  const size_t queries=q.size()/width, positions=keys.size()/width, heads=width/head_dim;
  if (visible_keys.size()!=queries || std::ranges::any_of(visible_keys,[&](uint32_t n) { return !n || n>positions; }))
    return failure("Qwen-Image: a query sees no key or keys past the end");
  const float scale=1.0f/std::sqrt(static_cast<float>(head_dim));
  std::vector<float> out(q.size(),0.0f);
  ZERO_CHECK(parallel_ranges(queries,4,[&](size_t first,size_t last)->Status {
    std::vector<float> weights(positions);
    for (size_t t=first;t<last;++t)
      for (size_t h=0;h<heads;++h) {
        const size_t column=h*head_dim, visible=visible_keys[t];
        float peak=-std::numeric_limits<float>::infinity();
        for (size_t p=0;p<visible;++p) {
          float dot=0;
          for (size_t d=0;d<head_dim;++d) dot+=q[t*width+column+d]*keys[p*width+column+d];
          weights[p]=dot*scale;
          peak=std::max(peak,weights[p]);
        }
        float total=0;
        for (size_t p=0;p<visible;++p) { weights[p]=std::exp(weights[p]-peak); total+=weights[p]; }
        for (size_t p=0;p<visible;++p)
          for (size_t d=0;d<head_dim;++d)
            out[t*width+column+d]+=weights[p]/total*values[p*width+column+d];
      }
    return {};
  }));
  return out;
}

Result<std::vector<float>> attention(std::span<const float> q, std::span<const float> keys,
    std::span<const float> values, uint32_t width, uint32_t head_dim, bool causal) {
  if (!width) return failure("Qwen-Image: attention shapes differ");
  std::vector<uint32_t> visible(q.size()/width,static_cast<uint32_t>(keys.size()/width));
  if (causal) std::iota(visible.begin(),visible.end(),1u);
  return attention(q,keys,values,width,head_dim,visible);
}
}
