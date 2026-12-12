#pragma once
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <span>
#include <vector>

namespace zero {
// y[r] = sum_c w[r*cols+c] * x[c], accumulated in FP64 so the reference carries no summation-order noise.
inline std::vector<float> matvec(const std::vector<float>& w, size_t rows, size_t cols, std::span<const float> x) {
  std::vector<float> y(rows);
  for (size_t r=0;r<rows;++r) {
    double sum=0;
    for (size_t c=0;c<cols;++c) sum+=double(w[r*cols+c])*x[c];
    y[r]=float(sum);
  }
  return y;
}

inline void rms_norm(std::span<float> x, const std::vector<float>& weight, float epsilon) {
  double sum=0;
  for (const float v:x) sum+=double(v)*v;
  const float scale=1.f/std::sqrt(float(sum/double(x.size()))+epsilon);
  for (size_t i=0;i<x.size();++i) x[i]=x[i]*scale*weight[i];
}

// Neox rotation: element i pairs with i + dim/2, at frequency theta^(-2i/dim).
inline void rope(std::span<float> head, uint32_t position, double theta) {
  const size_t half=head.size()/2;
  for (size_t i=0;i<half;++i) {
    const double angle=double(position)*std::pow(theta,-2.0*double(i)/double(head.size()));
    const float cosine=float(std::cos(angle)), sine=float(std::sin(angle));
    const float a=head[i], b=head[i+half];
    head[i]=a*cosine-b*sine;
    head[i+half]=b*cosine+a*sine;
  }
}

// Per-head q/k norm and rotation over a row of `heads` heads.
inline void prepare_heads(std::span<float> row, uint32_t heads, uint32_t dim, const std::vector<float>& norm,
                          float epsilon, uint32_t position, double theta) {
  for (uint32_t h=0;h<heads;++h) {
    const auto head=row.subspan(size_t(h)*dim,dim);
    rms_norm(head,norm,epsilon);
    rope(head,position,theta);
  }
}

inline float silu(float x) { return x/(1.f+std::exp(-x)); }

inline void softmax(std::vector<float>& scores) {
  if (scores.empty()) return;
  const float top=*std::ranges::max_element(scores);
  double sum=0;
  for (float& s:scores) { s=std::exp(s-top); sum+=s; }
  for (float& s:scores) s=float(double(s)/sum);
}
}
