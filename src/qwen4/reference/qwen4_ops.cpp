#include "qwen4/reference/qwen4_ops.hpp"
#include "reference/qwen35_ops.hpp"

#include <algorithm>
#include <cmath>
#include <numeric>

namespace zero {
namespace {
float sigmoid(float x) { return 1.f/(1.f+std::exp(-x)); }
}
Status qwen4_stream_norm(std::span<float> x, std::span<const float> weight, uint32_t streams, float epsilon) {
  if (!streams || x.size()%streams || x.size()!=weight.size()) return failure("Qwen4: stream norm shape mismatch");
  const size_t width=x.size()/streams;
  for (uint32_t s=0;s<streams;++s)
    ZERO_CHECK(qwen35_rms_norm(x.subspan(s*width,width),weight.subspan(s*width,width),epsilon));
  return {};
}
Status qwen4_hc_mix(std::span<const float> normed, std::span<const float> gate, std::span<float> mixed) {
  if (mixed.empty() || normed.size()%mixed.size() || gate.size()!=normed.size())
    return failure("Qwen4: hyper-connection shape mismatch");
  const size_t width=mixed.size(), streams=normed.size()/width;
  for (size_t i=0;i<width;++i) {
    float sum=0;
    for (size_t s=0;s<streams;++s) sum+=normed[s*width+i]*sigmoid(gate[s*width+i]);
    mixed[i]=sum/float(streams);
  }
  return {};
}
Status qwen4_hc_combine(std::span<float> residual, std::span<const float> block, std::span<const float> inject) {
  if (block.empty() || residual.size()!=block.size()*inject.size())
    return failure("Qwen4: hyper-connection shape mismatch");
  for (size_t s=0;s<inject.size();++s) {
    const float weight=2.f*sigmoid(inject[s]);
    for (size_t i=0;i<block.size();++i) residual[s*block.size()+i]+=block[i]*weight;
  }
  return {};
}
Result<std::vector<Qwen4Route>> qwen4_route(std::span<const float> logits, uint32_t used) {
  if (!used || used>logits.size()) return failure("Qwen4: invalid expert count");
  std::vector<uint32_t> order(logits.size());
  std::iota(order.begin(),order.end(),0u);
  std::ranges::partial_sort(order,order.begin()+used,[&](uint32_t a, uint32_t b) { return logits[a]>logits[b]; });
  // The softmax denominator over all experts cancels in the renormalization.
  std::vector<Qwen4Route> routes;
  float total=0;
  for (uint32_t i=0;i<used;++i) {
    const float weight=std::exp(logits[order[i]]-logits[order[0]]);
    routes.push_back({order[i],weight});
    total+=weight;
  }
  for (auto& route:routes) route.weight/=total;
  return routes;
}
Status qwen4_ple_gate(std::span<const float> key, std::span<const float> query, std::span<const float> value,
                      std::span<float> gated) {
  if (value.empty() || key.size()%value.size() || query.size()!=key.size() || gated.size()!=key.size())
    return failure("Qwen4: engram gate shape mismatch");
  const size_t width=value.size();
  for (size_t at=0;at<key.size();at+=width) {
    float dot=0;
    for (size_t i=0;i<width;++i) dot+=key[at+i]*query[at+i];
    const float s=dot/std::sqrt(float(width));
    const float root=std::sqrt(std::max(std::abs(s),1e-6f));
    const float gate=sigmoid(s>0?root:s<0?-root:0.f);
    for (size_t i=0;i<width;++i) gated[at+i]=value[i]*gate;
  }
  return {};
}
Status qwen4_dilated_conv(std::span<float> history, std::span<const float> weight, std::span<const float> input,
                          uint32_t dilation, std::span<float> output) {
  const size_t channels=input.size();
  if (!channels || !dilation || output.size()!=channels || weight.size()%channels)
    return failure("Qwen4: convolution shape mismatch");
  const size_t taps=weight.size()/channels;
  if (taps<2 || history.size()!=channels*(taps-1)*dilation) return failure("Qwen4: convolution history mismatch");
  const size_t rows=(taps-1)*dilation;
  for (size_t c=0;c<channels;++c) {
    float sum=weight[c*taps+taps-1]*input[c];
    for (size_t k=0;k+1<taps;++k) sum+=weight[c*taps+k]*history[(rows-(taps-1-k)*dilation)*channels+c];
    output[c]=sum*sigmoid(sum);
  }
  std::copy(history.begin()+ptrdiff_t(channels),history.end(),history.begin());
  std::ranges::copy(input,history.end()-ptrdiff_t(channels));
  return {};
}
}
