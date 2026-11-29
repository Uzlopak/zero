#include "inkling_kernels.hpp"
#include "block_reference.hpp"
#include "specialization_ids.hpp"
#include <cmath>

namespace zero {
KernelValue& InklingKernels::loop_gate(std::string name, const KernelValue& cur,
                                      const KernelValue& message, MatrixWeights down,
                                      MatrixWeights gain, MatrixWeights forget, uint32_t message_row) {
  const auto width = uint32_t(view(cur).size());
  shape(width && message_row < view(message).size() / width && down.k == 2 * width && gain.k == down.n &&
        forget.k == down.n && gain.n == width && forget.n == width &&
        down.type == GgufType::F32 && gain.type == GgufType::F32 &&
        forget.type == GgufType::F32, "rank gate");
  const auto message_values = view(message).subspan(size_t(message_row) * width,width);
  auto both = cur.reference;
  both.insert(both.end(), message_values.begin(), message_values.end());
  rms_inplace(std::span(both).first(width), 1e-6f);
  rms_inplace(std::span(both).last(width), 1e-6f);
  const auto down_name = name + ".down";
  const KernelValue* low = nullptr;
  if (width % 4 == 0) {
    low = &output(down_name,project(1,both,down));
    batch_.add(down_name, "loop_down", {1,width,down.n,message_row+1,0}, {down.n,1,1},
               {{0,cur.buffer}, {1,message.buffer}, {2,upload(down).payload}, {3,low->buffer,true}},
               down.raw.size());
  } else {
    const auto norm_name = name + ".rms";
    auto& concat = output(norm_name, std::move(both));
    batch_.add(norm_name, "loop_gate", {1,width,down.n,message_row+1,0}, {1,1,1},
               {{0,cur.buffer}, {1,message.buffer}, {3,concat.buffer,true}}, concat.buffer.size());
    low = &dense(down_name, 1, concat, down);
  }
  const auto g = project(1, view(*low), gain);
  const auto f = project(1, view(*low), forget);
  std::vector<float> result(width);
  for (uint32_t i = 0; i < width; ++i)
    result[i] = cur.reference[i] * (1.0f - std::tanh(f[i])) + message_values[i] * std::tanh(g[i]);
  auto& y = output(name, std::move(result));
  const auto& gain_buf = upload(gain).payload;
  const auto& forget_buf = upload(forget).payload;
  batch_.add(name, "loop_gate", {1,width,down.n,message_row+1,1}, {groups(width,8),1,1},
             {{0,low->buffer}, {1,gain_buf}, {2,forget_buf}, {3,cur.buffer},
              {4,message.buffer}, {5,y.buffer,true}}, gain.raw.size() + forget.raw.size());
  return y;
}

InklingKernels::ConvResult InklingKernels::convolve(
    std::string name, uint32_t m, uint32_t channels, uint32_t taps, const KernelValue& x,
    std::span<const float> weights, const KernelValue& state, uint32_t dynamic_heads,
    const KernelValue* dynamic_taps) {
  shape(taps >= 2 && (dynamic_heads == 0) == (dynamic_taps == nullptr), "ShortConv");
  const auto dynamic = dynamic_taps ? view(*dynamic_taps) : std::span<const float>{};
  std::vector<float> y(size_t(m) * channels);
  std::vector<float> next(size_t(taps - 1) * channels);
  shortconv_reference(m, channels, taps, view(x), weights, view(state), y, next, dynamic_heads, dynamic);
  auto& out = output(name, std::move(y));
  auto& updated = output(name, std::move(next));
  const std::array<uint32_t,6> parameters{0,0,0,0,0,dynamic_heads};
  batch_.add(name, "shortconv_gqa", {m,channels,taps,1,0}, {groups(channels,128),m,1},
             {{0,x.buffer}, {1,upload<float>(weights)}, {2,state.buffer}, {3,out.buffer,true},
              {4,updated.buffer,true}, {5,dynamic_taps ? dynamic_taps->buffer : x.buffer},
              {11,upload<uint32_t>(parameters)}},
             x.buffer.size() + weights.size_bytes() + state.buffer.size() + dynamic.size_bytes());
  return {out, updated};
}

KernelValue& InklingKernels::attention(
    const GqaParams& p, const KernelValue& q, const KernelValue& k, const KernelValue& v,
    const KernelValue& cache_k, const KernelValue& cache_v, const KernelValue& relative,
    const KernelValue& bias, const KernelValue& sink, bool append) {
  std::vector<float> y(view(q).size());
  gqa_reference(p.m, p.dim, p.heads, p.kv_heads, p.past, p.capacity, p.window,
                p.relative_width, p.relative_extent, view(q), view(k), view(v), y,
                view(cache_k), view(cache_v), view(relative), view(bias), view(sink));
  auto& out = output("attention.gqa", std::move(y));
  const auto max_keys = std::min<uint64_t>(uint64_t(p.m) + std::min(p.past,p.capacity),
                                            p.window ? p.window : UINT64_MAX);
  const bool grouped = p.dim == INKLING_GQA_HEAD_WIDTH && p.heads == INKLING_GQA_GROUP_HEADS * p.kv_heads;
  const auto chunks = grouped ? groups(uint32_t(max_keys),INKLING_GQA_CHUNK) : 0;
  const std::array<uint32_t,6> parameters{p.past,p.capacity,p.window,p.relative_width,p.relative_extent,chunks};
  const auto& param = upload<uint32_t>(parameters);
  const uint64_t keys = std::min(p.past, std::min(p.capacity, p.window ? p.window - 1 : p.capacity));
  const uint64_t modeled = keys * p.dim * p.kv_heads * 2 * sizeof(float) +
                           q.buffer.size() + k.buffer.size() + v.buffer.size() +
                           relative.buffer.size() + bias.buffer.size() + sink.buffer.size();
  if (grouped) {
    auxiliary_.push_back(kernel_buffer(ctx_, size_t(p.m) * p.heads * chunks * INKLING_GQA_PARTIAL_STRIDE * sizeof(float)));
    const auto& scratch = auxiliary_.back();
    batch_.add("attention.gqa_partials", "shortconv_gqa", {p.m,p.dim,p.heads,p.kv_heads,3},
               {p.kv_heads,p.m,chunks},
               {{0,q.buffer}, {1,k.buffer}, {2,v.buffer}, {4,cache_k.buffer}, {5,cache_v.buffer},
                {6,relative.buffer}, {7,bias.buffer}, {9,scratch,true}, {11,param}}, modeled);
    batch_.add("attention.gqa", "shortconv_gqa", {p.m,p.dim,p.heads,p.kv_heads,4}, {p.heads,p.m,1},
               {{3,out.buffer,true}, {8,sink.buffer}, {9,scratch}, {11,param}}, scratch.size());
  } else {
    batch_.add("attention.gqa", "shortconv_gqa", {p.m,p.dim,p.heads,p.kv_heads,1}, {p.heads,p.m,1},
               {{0,q.buffer}, {1,k.buffer}, {2,v.buffer}, {3,out.buffer,true},
                {4,cache_k.buffer}, {5,cache_v.buffer}, {6,relative.buffer},
                {7,bias.buffer}, {8,sink.buffer}, {11,param}}, modeled);
  }
  if (append) {
    auto ck = cache_k.reference;
    auto cv = cache_v.reference;
    kv_append_reference(p.m, p.dim, p.kv_heads, p.past, p.capacity, view(k), view(v), ck, cv);
    checks_.push_back({"attention.kv_append", &cache_k, std::move(ck)});
    checks_.push_back({"attention.kv_append", &cache_v, std::move(cv)});
    batch_.add("attention.kv_append", "shortconv_gqa", {p.m,p.dim,p.heads,p.kv_heads,2},
               {groups(p.dim * p.kv_heads,128),p.m,1},
               {{1,k.buffer}, {2,v.buffer}, {4,cache_k.buffer,true}, {5,cache_v.buffer,true}, {11,param}},
               k.buffer.size() + v.buffer.size());
  }
  return out;
}
}
