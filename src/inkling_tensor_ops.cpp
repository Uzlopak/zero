#include "inkling_kernels.hpp"
#include "q8_codec.hpp"
#include "specialization_ids.hpp"
#include <cmath>

namespace zero {
Result<KernelValue*> InklingKernels::dense(std::string name, uint32_t m, const KernelValue& x,
                                   MatrixWeights w, bool lm_head) {
  ZERO_CHECK(shape(!lm_head || w.type == GgufType::Q8_0, "Q8_0 LM head"));
  ZERO_ASSIGN(expected, project(m, view(x), w));
  ZERO_ASSIGN(y_ptr, output(name, std::move(expected)));
  auto& y = *y_ptr;
  ZERO_ASSIGN(weights_buffer, upload(w));
  const auto& [payload, scales] = weights_buffer;
  ZERO_CHECK(batch_.add(name, lm_head ? "lm_head_q8" : "dense_proj",
             {m, w.k, w.n, 1, lm_head ? 0u : uint32_t(w.type)}, {groups(w.n, 8), m, 1},
             {{0,x.buffer}, {1,payload}, {2,scales}, {3,y.buffer,true}}, w.raw.size()));
  return &y;
}

Result<std::array<const KernelValue*, 3>> InklingKernels::qkv(
    uint32_t m, std::array<const KernelValue*, 3> x, std::array<MatrixWeights, 3> weights) {
  const uint32_t width = weights[0].k;
  std::vector<uint8_t> packed_rows;
  std::array<const KernelValue*, 3> y{};
  ZERO_CHECK(shape(weights[1].n == weights[2].n, "Q8_0 QKV equal K and V output widths"));
  uint32_t grid = 0, rows = 0;
  for (size_t i = 0; i < x.size(); ++i) {
    const auto& w = weights[i];
    ZERO_CHECK(shape(x[i] && w.type == GgufType::Q8_0 && w.k == width && w.k % 32 == 0, "Q8_0 QKV"));
    ZERO_ASSIGN(expected, project(m, view(*x[i]), w));
    ZERO_ASSIGN(item, output("attn_qkv", std::move(expected)));
    y[i] = item;
    packed_rows.insert(packed_rows.end(), w.raw.begin(), w.raw.end());
    rows += w.n;
    grid += groups(w.n, 8);
  }
  ZERO_ASSIGN(weights_buffer, upload({width,rows,GgufType::Q8_0,packed_rows}));
  const auto& [payload, scales] = weights_buffer;
  ZERO_CHECK(batch_.add("attn_qkv", "dense_proj", {m,width,weights[0].n,weights[1].n,INKLING_DENSE_Q8_QKV}, {grid,m,1},
             {{0,x[0]->buffer}, {1,payload}, {2,scales}, {3,y[0]->buffer,true},
              {4,x[1]->buffer}, {5,x[2]->buffer}, {6,y[1]->buffer,true}, {7,y[2]->buffer,true}}, packed_rows.size()));
  return y;
}

Result<KernelValue*> InklingKernels::embedding(std::span<const uint32_t> ids, MatrixWeights w) {
  ZERO_ASSIGN(stride, row_bytes(w));
  ZERO_CHECK(shape(w.k && w.n && w.type == GgufType::Q8_0 && !ids.empty() && w.raw.size() == stride * w.n,
        "Q8_0 embedding"));
  std::vector<float> expected(ids.size() * w.k);
  for (size_t i = 0; i < ids.size(); ++i) {
    if (ids[i] >= w.n) return failure("embedding token ID outside vocabulary");
    ZERO_CHECK(q8_decode_row(w.raw.subspan(size_t(ids[i]) * stride, stride),
                  std::span(expected).subspan(i * w.k, w.k)));
  }
  ZERO_ASSIGN(weights_buffer, upload(w));
  const auto& [payload, scales] = weights_buffer;
  ZERO_ASSIGN(y_ptr, output("token_embd", std::move(expected)));
  auto& y = *y_ptr;
  const auto m = uint32_t(ids.size());
  std::vector<uint32_t> padded_ids((ids.size() + 3) & ~size_t(3));
  std::ranges::copy(ids, padded_ids.begin());
  ZERO_ASSIGN(id_buffer, upload<uint32_t>(padded_ids));
  ZERO_CHECK(batch_.add("token_embd", "lm_head_q8", {m,w.k,w.n,1,1}, {groups(w.k,128),m,1},
             {{0,*id_buffer}, {1,payload}, {2,scales}, {3,y.buffer,true}}, ids.size() * stride));
  return &y;
}

Result<KernelValue*> InklingKernels::norm(std::string name, uint32_t rows, uint32_t width,
                                  const KernelValue& x, std::span<const float> weight) {
  ZERO_CHECK(shape(width && view(x).size() == size_t(rows) * width &&
        (weight.empty() || weight.size() == width), "RMS norm"));
  auto result = x.reference;
  for (uint32_t row = 0; row < rows; ++row) {
    auto values = std::span(result).subspan(size_t(row) * width, width);
    rms_inplace(values, epsilon_);
    for (uint32_t i = 0; i < weight.size(); ++i) values[i] *= weight[i];
  }
  ZERO_ASSIGN(y_ptr, output(name, std::move(result)));
  auto& y = *y_ptr;
  const Buffer* weight_buffer = &x.buffer;
  if (!weight.empty()) {
    ZERO_ASSIGN(uploaded, upload<float>(weight));
    weight_buffer = uploaded;
  }
  ZERO_ASSIGN(parameters, params());
  ZERO_CHECK(batch_.add(name, "block_ops", {rows,width,1,weight.empty() ? 2u : 1u,0}, {rows,1,1},
             {{0,x.buffer}, {1,*weight_buffer},
              {2,*parameters}, {3,y.buffer,true}}, x.buffer.size() + weight.size_bytes()));
  return &y;
}

Result<KernelValue*> InklingKernels::clip(std::string name, uint32_t rows, uint32_t width,
                                  const KernelValue& x, float threshold, float position_scale,
                                  std::span<const float> weight) {
  ZERO_CHECK(shape(width && threshold > 0 && view(x).size() == size_t(rows) * width &&
        (weight.empty() || weight.size() == view(x).size()), "weighted L2 clipping"));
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
  ZERO_ASSIGN(y_ptr, output(name, std::move(values)));
  auto& y = *y_ptr;
  const Buffer* weight_buffer = &x.buffer;
  if (!weight.empty()) {
    ZERO_ASSIGN(uploaded, upload<float>(weight));
    weight_buffer = uploaded;
  }
  ZERO_ASSIGN(parameters, params(threshold,position_scale));
  ZERO_CHECK(batch_.add(name, "block_ops", {rows,width,1,weight.empty() ? 2u : 1u,1}, {rows,1,1},
             {{0,x.buffer}, {1,*weight_buffer},
              {2,*parameters}, {3,y.buffer,true}}, x.buffer.size() + weight.size_bytes()));
  return &y;
}

Result<KernelValue*> InklingKernels::elementwise(std::string name, const KernelValue& x,
                                         const KernelValue& second, bool sigmoid_gate) {
  ZERO_CHECK(shape(x.reference.size() == second.reference.size(), "elementwise"));
  const auto width = uint32_t(x.reference.size());
  std::vector<float> expected(width);
  for (uint32_t i = 0; i < width; ++i)
    expected[i] = sigmoid_gate ? x.reference[i] / (1.0f + std::exp(-second.reference[i]))
                               : x.reference[i] + second.reference[i];
  ZERO_ASSIGN(y_ptr, output(name, std::move(expected)));
  auto& y = *y_ptr;
  ZERO_CHECK(batch_.add(name, "block_ops", {1,width,1,1,sigmoid_gate ? 2u : 6u}, {groups(width,128),1,1},
             {{0,x.buffer},{1,second.buffer},{3,y.buffer,true}}, x.buffer.size() + second.buffer.size()));
  return &y;
}

Result<KernelValue*> InklingKernels::logit_softcap(const KernelValue& x, float cap) {
  ZERO_CHECK(shape(std::isfinite(cap) && cap > 0, "logit softcap"));
  const auto width = uint32_t(x.reference.size());
  auto values = x.reference;
  for (float& v : values) v = cap * std::tanh(v / cap);
  ZERO_ASSIGN(y_ptr, output("logit_softcap", std::move(values)));
  auto& y = *y_ptr;
  ZERO_ASSIGN(parameters, params(0,1,cap));
  ZERO_CHECK(batch_.add("logit_softcap", "block_ops", {1,width,1,1,3}, {groups(width,128),1,1},
             {{0,x.buffer}, {2,*parameters}, {3,y.buffer,true}}, x.buffer.size()));
  return &y;
}

Result<KernelValue*> InklingKernels::depth_mix(std::string name, const KernelValue& current,
                                       const KernelValue& history, MatrixWeights queries) {
  const uint32_t width = queries.k;
  ZERO_CHECK(shape(width && view(current).size() == width && view(history).size() % width == 0,
        "depth mix"));
  const auto history_rows = view(history).size() / width;
  ZERO_CHECK(shape(history_rows < 64, "depth mix state count"));
  const auto rows = 1u + static_cast<uint32_t>(history_rows);
  auto states = history.reference;
  states.insert(states.end(), current.reference.begin(), current.reference.end());
  for (uint32_t row = 0; row < rows; ++row)
    rms_inplace(std::span(states).subspan(size_t(row) * width, width), 1e-6f);

  const auto norm_name = name + ".rms";
  ZERO_ASSIGN(normalized_ptr, output(norm_name, std::move(states)));
  auto& normalized = *normalized_ptr;
  const std::array floats{1e-6f, 0.0f, 1.0f, 0.0f};
  ZERO_ASSIGN(parameters, upload<float>(floats));
  ZERO_CHECK(batch_.add(norm_name, "block_ops", {rows,width,1,1,5}, {rows,1,1},
             {{0,history.buffer}, {1,current.buffer}, {2,*parameters}, {3,normalized.buffer,true}},
             normalized.buffer.size()));
  ZERO_ASSIGN(scores_ptr, dense(name + ".scores", rows, normalized, queries));
  const auto& scores = *scores_ptr;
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
  ZERO_ASSIGN(y_ptr, output(name, std::move(mixed)));
  auto& y = *y_ptr;
  ZERO_CHECK(batch_.add(name, "block_ops", {queries.n,width,rows,1,4}, {groups(width,128),queries.n,1},
             {{0,normalized.buffer}, {1,scores.buffer}, {3,y.buffer,true}},
             normalized.buffer.size() + scores.buffer.size()));
  return &y;
}

Result<KernelValue*> InklingKernels::select_row(std::string name, const KernelValue& x,
                                        uint32_t width, uint32_t row) {
  ZERO_CHECK(shape(width && row < UINT32_MAX && (size_t(row) + 1) * width <= view(x).size(), "row selection"));
  const auto selected = view(x).subspan(size_t(row) * width, width);
  ZERO_ASSIGN(y_ptr, output(name, {selected.begin(), selected.end()}));
  auto& y = *y_ptr;
  ZERO_CHECK(batch_.add(name, "block_ops", {1,width,row+1,1,7}, {groups(width,128),1,1},
             {{0,x.buffer}, {3,y.buffer,true}}, width * sizeof(float)));
  return &y;
}
}
