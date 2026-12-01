#include "test_support.hpp"
#include "inkling_kernels.hpp"
#include "block_reference.hpp"
#include "model_sampling.hpp"
#include "specialization_ids.hpp"
#include "q8_codec.hpp"
#include <algorithm>
#include <array>
#include <bit>
#include <cmath>
#include <iostream>
#include <limits>
#include <string>

namespace zero {
namespace {
template<class T, size_t N>
auto bytes(const std::array<T, N>& weights) {
  return std::span(reinterpret_cast<const uint8_t*>(weights.data()), sizeof(weights));
}

void quantization_and_lookup(VkDeviceContext& ctx) {
  // Three odd-width-in-blocks rows exercise cross-row half-scale packing.
  std::array<uint8_t, 3 * 34> raw{};
  const std::array<uint16_t, 3> scales{0x3800, 0xb400, 0x3c00};
  for (uint32_t r = 0; r < 3; ++r) {
    raw[r * 34] = uint8_t(scales[r] & 255);
    raw[r * 34 + 1] = uint8_t(scales[r] >> 8);
    for (uint32_t j = 0; j < 32; ++j) raw[r * 34 + 2 + j] = uint8_t(int(r * 9 + j) - 24);
  }
  raw[2] = 128;  // Negative endpoint for signed INT8.
  std::array<float, 32> decoded{};
  test_ok(q8_decode_row(std::span(raw).first(34), decoded));
  if (decoded.front() != -64.0f || decoded.back() != 3.5f)
    test_require(false, "Q8_0 known-value decoding failed");
  const auto packed = test_value(pack_q8_rows(raw));
  if (packed.payload.size() != 24 || packed.scales != std::vector<uint32_t>{0xb4003800, 0x3c00})
    test_require(false, "Q8_0 packed block ABI mismatch");

  auto ops = test_value(InklingKernels::create(ctx));
  std::array<float, 64> x{};
  for (uint32_t i = 0; i < x.size(); ++i) x[i] = (float(i % 13) - 5) * 0.125f;
  const auto& in = (*test_value(ops.input(x)));
  const MatrixWeights weights{32, 3, GgufType::Q8_0, raw};
  test_value(ops.dense("LM head Q8_0", 2, in, weights, true));
  test_value(ops.dense("Dense Q8_0", 2, in, weights));
  // Inputs differ across Q/K/V, and an odd Q row count changes scale parity.
  const auto& altered = (*test_value(ops.input(std::span(x).subspan(1,32))));
  const auto& reversed = (*test_value(ops.input(std::span(x).last(32))));
  const auto& unshifted = (*test_value(ops.input(std::span(x).first(32))));
  test_value(ops.qkv(1, {&unshifted,&altered,&reversed},
          {weights,MatrixWeights{32,1,GgufType::Q8_0,std::span(raw).last(34)},
           MatrixWeights{32,1,GgufType::Q8_0,std::span(raw).subspan(34,34)}}));

  const std::array<uint32_t, 3> ids{2, 0, 2};
  test_value(ops.embedding(ids, weights));

  // Odd matrix stride puts the second packed row on the high half of a word.
  const std::array<uint16_t, 6> fp16{0x3c00,0xbc00,0x3800,0x4000,0x3400,0xb400};
  const std::array<uint16_t, 6> bf16{0x3f80,0xbf80,0x3f00,0x4000,0x3e80,0xbe80};
  const std::array<float, 6> fp32{1,-1,0.5f,2,0.25f,-0.25f};
  const auto& small = (*test_value(ops.input(std::span(x).first(6))));
  test_value(ops.dense("Dense F16", 2, small, {3, 2, GgufType::F16, bytes(fp16)}));
  test_value(ops.dense("Dense BF16", 2, small, {3, 2, GgufType::BF16, bytes(bf16)}));
  test_value(ops.dense("Dense F32", 2, small, {3, 2, GgufType::F32, bytes(fp32)}));
  test_ok(ops.batch().run());
  if (ops.batch().compute_barriers() != 0)
    test_require(false, "Independent projections triggered a storage barrier");
  test_value(ops.verify());

  // A verifier consumes the previous GPU result for its first token. The
  // remaining rows still use the submitted proposal IDs.
  const auto payload = test_value(kernel_upload<uint32_t>(ctx, packed.payload));
  const auto headers = test_value(kernel_upload<uint32_t>(ctx, packed.scales));
  const auto step = test_value(kernel_upload<uint32_t>(ctx, std::array<uint32_t, 20>{0, 3, 2, 0, 1, 0, 2}));
  const auto selected = test_value(kernel_upload<int32_t>(ctx, std::array<int32_t, 3>{0, 2, 1}));
  const auto output = test_value(kernel_buffer(ctx, 3 * 32 * sizeof(float)));
  auto decode = test_value(KernelBatch::create(ctx));
  test_ok(decode.add("chained embeddings", "lm_head_q8", {3,32,3,1,2}, {1,3,1},
             {{0,step},{1,payload},{2,headers},{3,output,true},{11,selected}}));
  const std::array first_rows{1u, 0u, 2u};
  for (const uint32_t previous : {2u, 0u, 1u}) {
    step.data<uint32_t>()[2] = previous;
    test_ok(decode.run());
    for (size_t i = 0; i < ids.size(); ++i) {
      const auto row = i == 0 ? first_rows[previous] : ids[i];
      test_ok(q8_decode_row(std::span(raw).subspan(row * 34, 34), decoded));
      test_ok(require_kernel_accuracy("chained Q8_0 embedding",
          test_value(kernel_max_error({output.data<float>() + i * 32, 32}, decoded)), 1e-6f));
    }
  }
}

void staged_lm_head(VkDeviceContext& ctx) {
  constexpr uint32_t m = INKLING_PREFILL_BATCH, k = 2304, n = 13;
  constexpr uint32_t block_values = 32, block_bytes = 34, blocks_per_row = k / block_values;
  constexpr std::array<uint16_t, 6> scale_bits{0x1800, 0x9c80, 0x1e00, 0, 0x2080, 0x9a00};
  std::vector<uint8_t> raw(n * test_value(q8_row_bytes(k)));
  for (size_t b = 0; b < raw.size() / block_bytes; ++b) {
    auto* block = raw.data() + b * block_bytes;
    const uint16_t scale = scale_bits[(b + b / blocks_per_row) % scale_bits.size()];
    block[0] = uint8_t(scale);
    block[1] = uint8_t(scale >> 8);
    for (uint32_t i = 0; i < block_values; ++i)
      block[2 + i] = uint8_t(int((b * 43 + i * 29 + b / 7) % 256) - 128);
  }
  const auto packed = test_value(pack_q8_rows(raw));
  const auto payload = test_value(kernel_upload<uint32_t>(ctx, packed.payload));
  const auto scales = test_value(kernel_upload<uint32_t>(ctx, packed.scales));

  std::vector<float> x(m * k);
  for (uint32_t t = 0; t < m; ++t)
    for (uint32_t i = 0; i < k; ++i)
      x[t * k + i] = float(int((t * 73 + (t + 11) * i + i / 17) % 251) - 125) / 137.0f;
  const auto input = test_value(kernel_upload<float>(ctx, x));
  const auto scalar_out = test_value(kernel_buffer(ctx, m * n * sizeof(float)));
  const auto staged_out = test_value(kernel_buffer(ctx, (m * n + 1) * sizeof(float)));
  const auto step = test_value(kernel_upload<uint32_t>(ctx, std::array<uint32_t, 4>{}));
  const std::span expected(scalar_out.data<float>(), m * n);
  const std::span actual(staged_out.data<float>(), m * n + 1);

  auto scalar = test_value(KernelBatch::create(ctx)), staged = test_value(KernelBatch::create(ctx));
  test_ok(scalar.add("LM head FP32 reference", "lm_head_q8", {m,k,n,1,0}, {(n + 7) / 8,m,1},
             {{0,input},{1,payload},{2,scales},{3,scalar_out,true}}));
  // Overdispatch X to exercise the vocabulary guard beyond the final partial tile.
  test_ok(staged.add("Staged LM head", "lm_head_q8_staged", {m,k,n,1,INKLING_Q8_STAGED_OP}, {n,1,1},
             {{0,input},{1,payload},{2,scales},{3,staged_out,true},{10,step}}));
  std::ranges::fill(expected, std::numeric_limits<float>::quiet_NaN());
  test_ok(scalar.run());

  constexpr float guard = -32768.0f;
  for (uint32_t count : {5u, 6u, m}) {
    step.data<uint32_t>()[1] = count;
    std::ranges::fill(actual, guard);
    test_ok(staged.run());
    const size_t visible = count * n;
    const auto name = "LM head mode 4 active=" + std::to_string(count);
    test_ok(require_kernel_accuracy(name, test_value(kernel_max_error(actual.first(visible), expected.first(visible)))));
    if (!std::ranges::all_of(actual.subspan(visible), [](float value) { return value == guard; }))
      test_require(false, name + " wrote an inactive row or crossed the vocabulary tail");
  }
}

void greedy_argmax(VkDeviceContext& ctx) {
  constexpr uint32_t batch = 4, chunk = INKLING_GREEDY_CHUNK, vocab = 2 * chunk + 5, stride = vocab + 13;
  constexpr uint32_t chunks = (vocab + chunk - 1) / chunk, scratch_words_per_row = 2 * chunks;
  constexpr float infinity = std::numeric_limits<float>::infinity();
  constexpr uint32_t scratch_guard = 0xa5a5a5a5u;
  constexpr int32_t result_guard = -1234;
  const auto input = test_value(kernel_buffer(ctx, batch * stride * sizeof(float)));
  const auto scratch = test_value(kernel_buffer(ctx, batch * scratch_words_per_row * sizeof(uint32_t)));
  const auto output = test_value(kernel_buffer(ctx, batch * sizeof(int32_t)));
  const auto step = test_value(kernel_upload<uint32_t>(ctx, std::array<uint32_t, 4>{}));
  const std::span logits(input.data<float>(), batch * stride);
  const std::span partials(scratch.data<uint32_t>(), batch * scratch_words_per_row);
  const std::span results(output.data<int32_t>(), batch);
  const auto row = [&](uint32_t token) { return logits.subspan(token * stride, vocab); };
  const auto clear_visible = [&] {
    for (uint32_t t = 0; t < batch; ++t) std::ranges::fill(row(t), -infinity);
  };

  auto commands = test_value(KernelBatch::create(ctx));
  test_ok(commands.add("Greedy partial", "inkling_greedy", {batch,stride,vocab,1,0}, {chunks,batch,1},
               {{0,input},{1,scratch,true},{10,step}}));
  test_ok(commands.add("Greedy merge", "inkling_greedy", {batch,stride,vocab,1,1}, {1,batch,1},
               {{1,scratch},{2,output,true},{10,step}}));
  test_require(commands.measurements().front().diagnostics.subgroup_size==8,
               "greedy selection must use SIMD8");
  const auto check = [&](const std::string& scenario, std::span<const int32_t> expected) {
    const auto active = uint32_t(expected.size());
    step.data<uint32_t>()[1] = active;
    std::ranges::fill(partials, scratch_guard);
    std::ranges::fill(results, result_guard);
    test_ok(commands.run());
    for (uint32_t t = 0; t < active; ++t) {
      const auto scalar_result = model_cli_detail::greedy_token(row(t));
      if (!scalar_result)
        test_require(scalar_result.error().code == ErrorCode::validation,
                     "Greedy scalar returned an unexpected error");
      const int32_t scalar = scalar_result ? *scalar_result : -1;
      if (scalar != expected[t] || results[t] != scalar)
        test_require(false, scenario + " row=" + std::to_string(t) +
                                 " GPU=" + std::to_string(results[t]) +
                                 " scalar=" + std::to_string(scalar) +
                                 " expected=" + std::to_string(expected[t]));
    }
    if (!std::ranges::all_of(results.subspan(active), [](int32_t id) { return id == result_guard; }) ||
        !std::ranges::all_of(partials.subspan(active * scratch_words_per_row),
                             [](uint32_t word) { return word == scratch_guard; }))
      test_require(false, scenario + " wrote an inactive greedy row");
  };

  // Positive infinities in padded columns must stay outside validation and reduction.
  std::ranges::fill(logits, infinity);
  clear_visible();
  row(0)[chunk - 1] = row(0)[chunk] = 4.0f;
  row(1)[17] = -0.0f;
  row(1)[2 * chunk] = +0.0f;
  row(2).back() = -2.0f;
  row(3)[1] = 3.0f;
  check("Greedy ties and vocabulary tail", std::array<int32_t, 3>{chunk - 1, 17, vocab - 1});

  clear_visible();
  row(1)[3] = 2.0f;
  row(1).back() = std::numeric_limits<float>::quiet_NaN();
  row(2)[chunk - 1] = infinity;
  row(2)[chunk + 1] = 7.0f;
  row(3)[chunk] = +0.0f;
  row(3)[2 * chunk] = -0.0f;
  check("Greedy non-finite logits", std::array<int32_t, batch>{-1, -1, -1, chunk});

  clear_visible();
  row(0)[127] = 9.0f;
  row(1)[72] = row(1)[120] = 9.0f;
  row(2)[64] = std::numeric_limits<float>::quiet_NaN();
  check("Greedy upper SIMD8 subgroup partials", std::array<int32_t,3>{127,72,-1});
}

void block_wave(VkDeviceContext& ctx) {
  auto ops = test_value(InklingKernels::create(ctx));
  const std::array<float, 6> x{1,2,3,4,5,6};
  const auto& initial = (*test_value(ops.input(std::array<float, 9>{0,1,0,2,0,3,0,4,0})));
  const std::array<float, 12> taps{0,0,1,1, 1,0,0,1, 0,1,0,0};
  auto wave = test_value(ops.convolve("ShortConv", 2, 3, 4, (*test_value(ops.input(x))), taps, initial));
  const auto& dynamic = (*test_value(ops.input(std::array<float, 4>{0.25f,-0.5f,0.75f,1.0f})));
  auto next = test_value(ops.convolve("ShortConv dynamic", 1, 3, 4, (*test_value(ops.input(std::span(x).first(3)))),
                           taps, wave.state, 1, &dynamic));
  test_ok(require_kernel_accuracy("ShortConv known first output",
      std::abs(wave.output.reference[0] - 2.0f / std::sqrt(5.0f)), 1e-6f));
  test_ok(require_kernel_accuracy("ShortConv known rolled state", test_value(kernel_max_error(next.state.reference, std::array<float, 9>{1,2,3,4,5,6,1,2,3})),
                          1e-6f));

  const auto& q = (*test_value(ops.input(std::array<float, 8>{1,0,0,1, 1,0,0,1})));
  const auto& k = (*test_value(ops.input(std::array<float, 4>{1,0,8,0})));
  const auto& v = (*test_value(ops.input(std::array<float, 4>{3,-1,80,0})));
  const auto& oldk = (*test_value(ops.input(std::array<float, 6>{0,1,0,2,0,3})));
  const auto& oldv = (*test_value(ops.input(std::array<float, 6>{1,2,3,4,5,6})));
  const auto& rel = (*test_value(ops.input(std::array<float, 8>{0.1f,0,0,1, 0.1f,0,0,1})));
  const auto& bias = (*test_value(ops.input(std::array<float, 4>{0,-1,0.25f,0.5f})));
  const auto& sink = (*test_value(ops.input(std::array<float, 4>{0.25f,0,0.25f,0})));
  const auto& a = (*test_value(ops.attention({2,2,2,1,4,3,3,2,2}, q, k, v, oldk, oldv, rel, bias, sink, true)));
  if (!(a.reference[0] < 5 && a.reference[4] > 40))
    test_require(false, "GQA reference let a query see a future token");

  const auto& input = (*test_value(ops.input(std::array<float, 2>{1,-1})));
  const auto& message = (*test_value(ops.input(std::array<float, 2>{0,3})));
  const std::array<float, 8> down{1,-1,0.5f,0.5f, 0,-1,0.25f,-0.5f};
  const std::array<float, 4> gain{0.25f,0,-0.5f,0.5f};
  const std::array<float, 4> forget{0.5f,0,0.5f,-0.25f};
  test_value(ops.loop_gate("rank gate", input, message, {4,2,GgufType::F32,bytes(down)},
                {2,2,GgufType::F32,bytes(gain)}, {2,2,GgufType::F32,bytes(forget)}));
  // The fused vector path reads a later message row without a gather dispatch.
  const auto& vector_input = (*test_value(ops.input(std::array<float,4>{1,-1,2,0})));
  const auto& message_bank = (*test_value(ops.input(std::array<float,8>{9,9,9,9,0,3,-1,2})));
  const std::array<float,16> vector_down{1,-1,0.5f,0,0.5f,1,0.25f,0, 0,-1,0.25f,-0.5f,1,0,0.5f,-1};
  const std::array<float,8> vector_up{0.25f,0,-0.5f,0.5f,0.5f,0,0.5f,-0.25f};
  test_value(ops.loop_gate("fused rank gate", vector_input, message_bank, {8,2,GgufType::F32,bytes(vector_down)},
                {2,4,GgufType::F32,bytes(vector_up)}, {2,4,GgufType::F32,bytes(vector_up)}, 1));
  test_value(ops.depth_mix("depth mix", input, message, {2,2,GgufType::F32,bytes(gain)}));
  test_ok(ops.batch().run());
  test_value(ops.verify());
}
void real_attention_shape(VkDeviceContext& ctx) {
  constexpr uint32_t d = 128, heads = 24, kv = 8, relative = 16, extent = 70;
  constexpr uint32_t batch = 2, capacity = 127, window = 129, past = 179;
  auto ops = test_value(InklingKernels::create(ctx));
  auto input = [&](size_t n, uint32_t salt) -> const KernelValue& {
    std::vector<float> data(n);
    for (size_t i = 0; i < n; ++i)
      data[i] = (float(((i + 1) * (salt + 3) + i / 31) % 167) - 83) / 96;
    return (*test_value(ops.input(data)));
  };
  const auto& q = input(batch * d * heads, 1);
  const auto& k = input(batch * d * kv, 2);
  const auto& v = input(batch * d * kv, 3);
  const auto& ck = input(capacity * d * kv, 4);
  const auto& cv = input(capacity * d * kv, 5);
  test_value(ops.attention({batch,d,heads,kv,past,capacity,window,relative,extent}, q,k,v,ck,cv,
                input(batch * heads * relative, 6), input(relative * extent, 7),
                input(batch * heads, 8), true));
  test_ok(ops.batch().run());
  test_value(ops.verify());
}

void grouped_prompt_window(VkDeviceContext& ctx) {
  constexpr uint32_t m = INKLING_PREFILL_BATCH, active = 5, d = INKLING_GQA_HEAD_WIDTH;
  constexpr uint32_t heads = 6, kv = 2, rw = 16, extent = 64, cap = 67, past = 70;
  constexpr uint32_t chunks = 3;
  auto fixture = [](size_t count, uint32_t variant) {
    std::vector<float> data(count);
    for (size_t i = 0; i < count; ++i)
      data[i] = (float(((i + 1) * variant + i / 29) % 131) - 57) / 96;
    return data;
  };
  const auto x = fixture(m*heads*d,3), k = fixture(m*kv*d,5), v = fixture(m*kv*d,7),
             r = fixture(m*heads*rw,13), bias = fixture(extent*rw,17), sink = fixture(m*heads,19);
  auto cache_k = fixture(cap*kv*d,11), cache_v = fixture(cap*kv*d,23);
  auto upload = [&](std::span<const float> values) { return test_value(kernel_upload<float>(ctx,values)); };
  const auto x_gpu = upload(x), k_gpu = upload(k), v_gpu = upload(v), rel_gpu = upload(r),
             bias_gpu = upload(bias), sink_gpu = upload(sink);
  const auto ck = upload(cache_k), cv = upload(cache_v);
  const auto step = test_value(kernel_upload<uint32_t>(ctx,std::array<uint32_t,20>{past,active}));
  const auto params = test_value(kernel_upload<uint32_t>(ctx,std::array{0u,cap,cap,rw,extent,chunks}));
  const auto scratch = test_value(kernel_buffer(ctx,m*heads*chunks*INKLING_GQA_PARTIAL_STRIDE*sizeof(float)));
  const auto out = test_value(kernel_buffer(ctx,m*heads*d*sizeof(float)));
  std::fill_n(out.data<float>(),m*heads*d,-123.0f);
  auto commands = test_value(KernelBatch::create(ctx));
  test_ok(commands.add("grouped prompt partials","shortconv_gqa",{m,d,heads,kv,13},{kv,m,chunks},
               {{0,x_gpu},{1,k_gpu},{2,v_gpu},{4,ck},{5,cv},{6,rel_gpu},{7,bias_gpu},
                {9,scratch,true},{10,step},{11,params}}));
  test_ok(commands.add("grouped prompt merge","shortconv_gqa",{m,d,heads,kv,14},{heads,m,1},
               {{3,out,true},{8,sink_gpu},{9,scratch},{10,step},{11,params}}));
  test_ok(commands.add("grouped prompt append","shortconv_gqa",{m,d,heads,kv,12},{kv*d/128,m,1},
               {{1,k_gpu},{2,v_gpu},{4,ck,true},{5,cv,true},{10,step},{11,params}}));
  test_ok(commands.run());
  auto first = [=](std::span<const float> values, uint32_t width) { return values.first(active*width); };
  std::vector<float> expected(active*heads*d);
  test_ok(gqa_reference(active,d,heads,kv,past,cap,cap,rw,extent,first(x,heads*d),first(k,kv*d),
                first(v,kv*d),expected,cache_k,cache_v,first(r,heads*rw),bias,first(sink,heads)));
  test_ok(require_kernel_accuracy("grouped prompt logits",test_value(kernel_max_error({out.data<float>(),expected.size()},expected))));
  if (!std::ranges::all_of(std::span(out.data<float>()+expected.size(),(m-active)*heads*d),
                          [](float value) { return value == -123.0f; }))
    test_require(false, "grouped prompt wrote inactive outputs");
  test_ok(kv_append_reference(active,d,kv,past,cap,first(k,kv*d),first(v,kv*d),cache_k,cache_v));
  test_ok(require_kernel_accuracy("grouped prompt KV keys",test_value(kernel_max_error({ck.data<float>(),cache_k.size()},cache_k)),1e-6f));
  test_ok(require_kernel_accuracy("grouped prompt KV values",test_value(kernel_max_error({cv.data<float>(),cache_v.size()},cache_v)),1e-6f));
}

}

bool run_non_moe_tests() {
  auto ctx = test_value(VkDeviceContext::create());
  quantization_and_lookup(ctx);
  staged_lm_head(ctx);
  greedy_argmax(ctx);
  block_wave(ctx);
  real_attention_shape(ctx);
  grouped_prompt_window(ctx);
  std::cout << "Non-MoE GPU gates passed: Q8_0 embedding/LM head, F32/F16/BF16/Q8_0 dense, "
               "greedy argmax, rank gates, ShortConv state and causal GQA/KV append\n";
  return true;
}
}
