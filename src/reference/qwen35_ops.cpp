#include "reference/qwen35_ops.hpp"
#include "format/q8_codec.hpp"

#include <algorithm>
#include <atomic>
#include <cmath>
#include <thread>
#include <vector>

namespace zero {
namespace {
float dot(std::span<const float> a, std::span<const float> b) {
  float sum=0;
  for (size_t i=0;i<a.size();++i) sum+=a[i]*b[i];
  return sum;
}
}

Status qwen35_rms_norm(std::span<float> x, std::span<const float> weight, float epsilon) {
  if (x.empty() || x.size()!=weight.size()) return failure("RMS norm shape mismatch");
  double square=0;
  for (float v:x) square+=double(v)*v;
  const float scale=1.f/std::sqrt(float(square/double(x.size()))+epsilon);
  for (size_t i=0;i<x.size();++i) x[i]*=scale*weight[i];
  return {};
}

void qwen35_l2_norm(std::span<float> x, float epsilon) {
  double square=epsilon;
  for (float v:x) square+=double(v)*v;
  const float scale=1.f/std::sqrt(float(square));
  for (float& v:x) v*=scale;
}

Status qwen35_conv_step(std::span<float> history, std::span<const float> weight,
    std::span<const float> input, std::span<float> output) {
  const size_t channels=input.size();
  if (!channels || output.size()!=channels || weight.size()%channels)
    return failure("convolution shape mismatch");
  const size_t taps=weight.size()/channels;
  if (taps<2 || history.size()!=channels*(taps-1)) return failure("convolution history mismatch");
  for (size_t c=0;c<channels;++c) {
    const auto past=history.subspan(c*(taps-1),taps-1);
    const auto w=weight.subspan(c*taps,taps);
    const float sum=dot(past,w.first(taps-1))+input[c]*w[taps-1];
    output[c]=sum/(1.f+std::exp(-sum));
    std::copy(past.begin()+1,past.end(),past.begin());
    past.back()=input[c];
  }
  return {};
}

Status qwen35_delta_step(std::span<float> state, std::span<const float> q, std::span<const float> k,
    std::span<const float> v, float log_decay, float beta, std::span<float> output) {
  const size_t width=output.size();
  if (!width || q.size()!=width || k.size()!=width || v.size()!=width || state.size()!=width*width)
    return failure("delta-rule shape mismatch");
  const float decay=std::exp(log_decay), scale=1.f/std::sqrt(float(width));
  for (size_t j=0;j<width;++j) {
    const auto row=state.subspan(j*width,width);
    for (float& value:row) value*=decay;
    const float delta=(v[j]-dot(row,k))*beta;
    for (size_t i=0;i<width;++i) row[i]+=k[i]*delta;
    output[j]=dot(row,q)*scale;
  }
  return {};
}

Status qwen35_rope(std::span<float> head, uint32_t position, uint32_t dims, float base) {
  if (!dims || dims%2 || dims>head.size() || !(base>0)) return failure("rotary shape mismatch");
  // Text positions are equal on the M-RoPE time, height and width axes.
  for (uint32_t i=0;i<dims/2;++i) {
    const float angle=float(position)*std::pow(base,-2.f*float(i)/float(dims));
    const float c=std::cos(angle), s=std::sin(angle), a=head[i], b=head[i+dims/2];
    head[i]=a*c-b*s;
    head[i+dims/2]=a*s+b*c;
  }
  return {};
}

Status qwen35_attend(std::span<const float> q, std::span<const float> keys, std::span<const float> values,
    uint32_t heads, uint32_t kv_heads, uint32_t width, std::span<float> output) {
  const size_t stride=size_t(kv_heads)*width;
  if (!heads || !kv_heads || heads%kv_heads || !width || q.size()!=size_t(heads)*width ||
      output.size()!=q.size() || keys.empty() || keys.size()%stride || values.size()!=keys.size())
    return failure("attention shape mismatch");
  const size_t positions=keys.size()/stride;
  std::vector<float> weights(positions);
  for (uint32_t h=0;h<heads;++h) {
    const auto query=q.subspan(size_t(h)*width,width);
    const size_t offset=size_t(h/(heads/kv_heads))*width;
    float maximum=-INFINITY;
    for (size_t p=0;p<positions;++p) {
      weights[p]=dot(query,keys.subspan(p*stride+offset,width))/std::sqrt(float(width));
      maximum=std::max(maximum,weights[p]);
    }
    float total=0;
    for (float& w:weights) { w=std::exp(w-maximum); total+=w; }
    const auto out=output.subspan(size_t(h)*width,width);
    std::ranges::fill(out,0.f);
    for (size_t p=0;p<positions;++p)
      for (uint32_t i=0;i<width;++i) out[i]+=weights[p]/total*values[p*stride+offset+i];
  }
  return {};
}

Status qwen35_q8_matvec(std::span<const uint8_t> raw, std::span<const float> x, std::span<float> output) {
  ZERO_ASSIGN(row,q8_row_bytes(uint32_t(x.size())));
  if (x.empty() || output.empty() || raw.size()/row!=output.size() || raw.size()%row)
    return failure("Q8 matrix shape mismatch");
  std::atomic<bool> failed=false;
  const auto run=[&](size_t begin,size_t end) {
    for (size_t n=begin;n<end;++n) {
      const auto value=q8_dot_row(raw.subspan(n*row,row),x);
      if (value) output[n]=*value; else failed=true;
    }
  };
  const size_t workers=output.size()<64?1:std::max(1u,std::thread::hardware_concurrency());
  const size_t chunk=(output.size()+workers-1)/workers;
  {
    std::vector<std::jthread> threads;
    for (size_t begin=chunk;begin<output.size();begin+=chunk)
      threads.emplace_back(run,begin,std::min(begin+chunk,output.size()));
    run(0,std::min(chunk,output.size()));
  }
  if (failed) return failure("Q8 row decode failed");
  return {};
}
}
