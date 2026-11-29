#include "inkling_kernels.hpp"
#include "q8_codec.hpp"
#include "specialization_ids.hpp"
#include <cmath>
#include <stdexcept>

namespace zero {
KernelValue& InklingKernels::dense(std::string name, uint32_t m, const KernelValue& x,
                                   MatrixWeights w, bool lm_head) {
  shape(!lm_head || w.type == GgufType::Q8_0, "Q8_0 LM head");
  auto& y = output(name, project(m, view(x), w));
  const auto [payload, scales] = upload(w);
  batch_.add(name, lm_head ? "lm_head_q8" : "dense_proj",
             {m, w.k, w.n, 1, lm_head ? 0u : uint32_t(w.type)}, {groups(w.n, 8), m, 1},
             {{0,x.buffer}, {1,payload}, {2,scales}, {3,y.buffer,true}}, w.raw.size());
  return y;
}

std::array<const KernelValue*, 3> InklingKernels::qkv(
    uint32_t m, std::array<const KernelValue*, 3> x, std::array<MatrixWeights, 3> weights) {
  const uint32_t width = weights[0].k;
  std::vector<uint8_t> packed_rows;
  std::array<const KernelValue*, 3> y{};
  shape(weights[1].n == weights[2].n, "Q8_0 QKV equal K and V output widths");
  uint32_t grid = 0, rows = 0;
  for (size_t i = 0; i < x.size(); ++i) {
    const auto& w = weights[i];
    shape(x[i] && w.type == GgufType::Q8_0 && w.k == width && w.k % 32 == 0, "Q8_0 QKV");
    y[i] = &output("attn_qkv", project(m, view(*x[i]), w));
    packed_rows.insert(packed_rows.end(), w.raw.begin(), w.raw.end());
    rows += w.n;
    grid += groups(w.n, 8);
  }
  const auto [payload, scales] = upload({width,rows,GgufType::Q8_0,packed_rows});
  batch_.add("attn_qkv", "dense_proj", {m,width,weights[0].n,weights[1].n,INKLING_DENSE_Q8_QKV}, {grid,m,1},
             {{0,x[0]->buffer}, {1,payload}, {2,scales}, {3,y[0]->buffer,true},
              {4,x[1]->buffer}, {5,x[2]->buffer}, {6,y[1]->buffer,true}, {7,y[2]->buffer,true}}, packed_rows.size());
  return y;
}

KernelValue& InklingKernels::embedding(std::span<const uint32_t> ids, MatrixWeights w) {
  shape(w.type == GgufType::Q8_0 && !ids.empty() && w.raw.size() == row_bytes(w) * w.n,
        "Q8_0 embedding");
  std::vector<float> expected(ids.size() * w.k);
  const size_t stride = row_bytes(w);
  for (size_t i = 0; i < ids.size(); ++i) {
    if (ids[i] >= w.n) throw std::out_of_range("embedding token ID");
    q8_decode_row(w.raw.subspan(size_t(ids[i]) * stride, stride),
                  std::span(expected).subspan(i * w.k, w.k));
  }
  const auto [payload, scales] = upload(w);
  auto& y = output("token_embd", std::move(expected));
  const auto m = uint32_t(ids.size());
  std::vector<uint32_t> padded_ids((ids.size() + 3) & ~size_t(3));
  std::ranges::copy(ids, padded_ids.begin());
  batch_.add("token_embd", "lm_head_q8", {m,w.k,w.n,1,1}, {groups(w.k,128),m,1},
             {{0,upload<uint32_t>(padded_ids)}, {1,payload}, {2,scales}, {3,y.buffer,true}}, ids.size() * stride);
  return y;
}

KernelValue& InklingKernels::norm(std::string name, uint32_t rows, uint32_t width,
                                  const KernelValue& x, std::span<const float> weight) {
  shape(width && view(x).size() == size_t(rows) * width &&
        (weight.empty() || weight.size() == width), "RMS norm");
  auto result = x.reference;
  for (uint32_t row = 0; row < rows; ++row) {
    auto values = std::span(result).subspan(size_t(row) * width, width);
    rms_inplace(values, epsilon_);
    for (uint32_t i = 0; i < weight.size(); ++i) values[i] *= weight[i];
  }
  auto& y = output(name, std::move(result));
  batch_.add(name, "block_ops", {rows,width,1,weight.empty() ? 2u : 1u,0}, {rows,1,1},
             {{0,x.buffer}, {1,weight.empty() ? x.buffer : upload<float>(weight)},
              {2,params()}, {3,y.buffer,true}}, x.buffer.size() + weight.size_bytes());
  return y;
}

KernelValue& InklingKernels::clip(std::string name, uint32_t rows, uint32_t width,
                                  const KernelValue& x, float threshold, float position_scale,
                                  std::span<const float> weight) {
  shape(width && threshold > 0 && view(x).size() == size_t(rows) * width &&
        (weight.empty() || weight.size() == view(x).size()), "weighted L2 clipping");
  auto values = x.reference;
  for (uint32_t row = 0; row < rows; ++row) {
    float sq = 0.0f;
    auto slice = std::span(values).subspan(size_t(row) * width, width);
    for (uint32_t i = 0; i < width; ++i) {
      if (!weight.empty()) slice[i] *= weight[size_t(row) * width + i];
      sq += slice[i] * slice[i];
    }
    const float scale = position_scale * std::min(1.0f, threshold / std::sqrt(sq));
    for (float& value : slice) value *= scale;
  }
  auto& y = output(name, std::move(values));
  batch_.add(name, "block_ops", {rows,width,1,weight.empty() ? 2u : 1u,1}, {rows,1,1},
             {{0,x.buffer}, {1,weight.empty() ? x.buffer : upload<float>(weight)},
              {2,params(threshold,position_scale)}, {3,y.buffer,true}}, x.buffer.size() + weight.size_bytes());
  return y;
}

KernelValue& InklingKernels::elementwise(std::string name, const KernelValue& x,
                                         const KernelValue& second, bool sigmoid_gate) {
  shape(x.reference.size() == second.reference.size(), "elementwise");
  const auto width = uint32_t(x.reference.size());
  std::vector<float> expected(width);
  for (uint32_t i = 0; i < width; ++i)
    expected[i] = sigmoid_gate ? x.reference[i] / (1.0f + std::exp(-second.reference[i]))
                               : x.reference[i] + second.reference[i];
  auto& y = output(name, std::move(expected));
  batch_.add(name, "block_ops", {1,width,1,1,sigmoid_gate ? 2u : 6u}, {groups(width,128),1,1},
             {{0,x.buffer},{1,second.buffer},{3,y.buffer,true}}, x.buffer.size() + second.buffer.size());
  return y;
}

KernelValue& InklingKernels::logit_softcap(const KernelValue& x, float cap) {
  const auto width = uint32_t(x.reference.size());
  auto values = x.reference;
  for (float& v : values) v = cap * std::tanh(v / cap);
  auto& y = output("logit_softcap", std::move(values));
  batch_.add("logit_softcap", "block_ops", {1,width,1,1,3}, {groups(width,128),1,1},
             {{0,x.buffer}, {2,params(0,1,cap)}, {3,y.buffer,true}}, x.buffer.size());
  return y;
}

KernelValue& InklingKernels::depth_mix(std::string name, const KernelValue& current,
                                       const KernelValue& history, MatrixWeights queries) {
  const uint32_t width = queries.k;
  shape(width && view(current).size() == width && view(history).size() % width == 0,
        "depth mix");
  const uint32_t rows = 1 + view(history).size() / width;
  shape(rows <= 64, "depth mix state count");
  auto states = history.reference;
  states.insert(states.end(), current.reference.begin(), current.reference.end());
  for (uint32_t row = 0; row < rows; ++row)
    rms_inplace(std::span(states).subspan(size_t(row) * width, width), 1e-6f);

  const auto norm_name = name + ".rms";
  auto& normalized = output(norm_name, std::move(states));
  const std::array floats{1e-6f, 0.0f, 1.0f, 0.0f};
  batch_.add(norm_name, "block_ops", {rows,width,1,1,5}, {rows,1,1},
             {{0,history.buffer}, {1,current.buffer}, {2,upload<float>(floats)}, {3,normalized.buffer,true}},
             normalized.buffer.size());
  const auto& scores = dense(name + ".scores", rows, normalized, queries);
  std::vector<float> mixed(size_t(queries.n) * width);
  const float scale = 1.0f / std::sqrt(float(width));
  for (uint32_t q = 0; q < queries.n; ++q) {
    float peak = scores.reference[q];
    for (uint32_t row = 1; row < rows; ++row)
      peak = std::max(peak, scores.reference[row * queries.n + q]);
    float denom = 0.0f;
    for (uint32_t row = 0; row < rows; ++row) {
      const float weight = std::exp((scores.reference[row * queries.n + q] - peak) * scale);
      denom += weight;
      for (uint32_t c = 0; c < width; ++c)
        mixed[q * width + c] += weight * normalized.reference[row * width + c];
    }
    for (uint32_t c = 0; c < width; ++c) mixed[q * width + c] /= denom;
  }
  auto& y = output(name, std::move(mixed));
  batch_.add(name, "block_ops", {queries.n,width,rows,1,4}, {groups(width,128),queries.n,1},
             {{0,normalized.buffer}, {1,scores.buffer}, {3,y.buffer,true}},
             normalized.buffer.size() + scores.buffer.size());
  return y;
}

KernelValue& InklingKernels::select_row(std::string name, const KernelValue& x,
                                        uint32_t width, uint32_t row) {
  shape(width && size_t(row + 1) * width <= view(x).size(), "row selection");
  const auto selected = view(x).subspan(size_t(row) * width, width);
  auto& y = output(name, {selected.begin(), selected.end()});
  batch_.add(name, "block_ops", {1,width,row+1,1,7}, {groups(width,128),1,1},
             {{0,x.buffer}, {3,y.buffer,true}}, width * sizeof(float));
  return y;
}
}
