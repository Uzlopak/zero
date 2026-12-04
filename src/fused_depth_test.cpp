#include "test_support.hpp"
#include "model_gpu.hpp"
#include "q8_codec.hpp"
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <iostream>
#include <iomanip>
#include <sstream>

namespace zero {
namespace {
// Independent scalar/double reference: no shader layout or subgroup reduction emulation.
std::vector<float> reference(const std::vector<std::vector<float>>& inputs,
    const std::vector<float>& query, const std::vector<float>& norm, uint32_t m,
    uint32_t k, uint32_t n, uint32_t selected) {
  const uint32_t rows = selected == UINT32_MAX ? n : 1;
  std::vector<float> result(size_t(m) * rows * k);
  for (uint32_t t = 0; t < m; ++t) {
    std::vector<std::vector<double>> x(inputs.size(), std::vector<double>(k));
    for (size_t s = 0; s < inputs.size(); ++s) {
      double sum = 0;
      for (uint32_t i = 0; i < k; ++i) sum += double(inputs[s][t*k+i]) * inputs[s][t*k+i];
      const double inv = 1 / std::sqrt(sum / k + 1e-6);
      for (uint32_t i = 0; i < k; ++i) x[s][i] = inputs[s][t*k+i] * inv;
    }
    for (uint32_t r = 0; r < rows; ++r) {
      const uint32_t q = selected == UINT32_MAX ? r : selected;
      std::vector<double> scores(inputs.size());
      for (size_t s = 0; s < inputs.size(); ++s)
        for (uint32_t i = 0; i < k; ++i) scores[s] += x[s][i] * query[q*k+i];
      const auto maximum = std::max_element(scores.begin(), scores.end());
      test_require(maximum != scores.end(),"depth reference requires at least one source");
      const double peak = *maximum;
      double denom = 0;
      for (auto& score : scores) { score = std::exp((score-peak) / std::sqrt(double(k))); denom += score; }
      std::vector<double> mixed(k);
      double squares = 0;
      for (uint32_t i = 0; i < k; ++i) {
        for (size_t s = 0; s < inputs.size(); ++s) mixed[i] += x[s][i] * (scores[s] / denom);
        squares += mixed[i] * mixed[i];
      }
      const double inv = norm.empty() ? 1 : 1 / std::sqrt(squares / k + 3e-5);
      for (uint32_t i = 0; i < k; ++i)
        result[(t*rows+r)*k+i] = float(mixed[i] * (norm.empty() ? 1 : norm[i]) * inv);
    }
  }
  return result;
}

uint32_t check_case(VkDeviceContext& ctx, uint32_t m, uint32_t k, GgufType type,
                uint32_t sources, uint32_t n, bool weighted, uint32_t selected, bool cancellation = false, bool wide_range = false) {
  std::vector<std::vector<float>> x(sources, std::vector<float>(size_t(m)*k));
  std::deque<Buffer> input;
  for (uint32_t s = 0; s < sources; ++s) {
    for (size_t i = 0; i < x[s].size(); ++i) {
      float v = float(int(i%29)-14) * 0.125f;
      // Unequal virtual-subgroup magnitudes make RMS reduction-order changes visible.
      if (wide_range) v = std::ldexp(v*(1.f+float((i%k)%5)*0.031f),int(((i%k)/16)%8)-3);
      // Opposed sources and zero channels exercise cancellation and RMS epsilon.
      x[s][i] = i%7 == 0 ? 0 : (s&1 ? -v : v) + (cancellation ? 0.f : float(s)*0.015625f);
    }
    input.push_back(test_value(kernel_upload<float>(ctx,x[s])));
  }
  std::vector<float> query(k*n), norm(weighted ? k : 0);
  for (size_t i = 0; i < query.size(); ++i) query[i] = cancellation ? 0.f : float(int(i%11)-5)*0.125f;
  for (uint32_t i = 0; i < norm.size(); ++i) norm[i] = float(int(i%9)-4)*0.25f;
  std::vector<uint16_t> halves(query.size());
  for (size_t i = 0; i < query.size(); ++i)
    halves[i] = type == GgufType::F16 ? std::bit_cast<uint16_t>(_Float16(query[i]))
                                    : uint16_t(std::bit_cast<uint32_t>(query[i]) >> 16);
  std::vector<uint8_t> raw(size_t(k)*n/32*34);
  for (size_t b = 0; b < raw.size()/34; ++b) {
    raw[b*34] = 0; raw[b*34+1] = 0x30; // half scale 0.125
    for (uint32_t i = 0; i < 32; ++i) raw[b*34+2+i] = uint8_t(int8_t(query[b*32+i]*8));
  }
  const auto packed = test_value(pack_q8_rows(raw));
  auto w = type == GgufType::F32 ? test_value(kernel_upload<float>(ctx,query))
      : type == GgufType::Q8_0 ? test_value(kernel_upload<uint32_t>(ctx,packed.payload))
      : test_value(kernel_upload<uint16_t>(ctx,halves));
  auto scales = test_value(kernel_upload<uint32_t>(ctx,packed.scales));
  auto nw = test_value(kernel_upload<float>(ctx,weighted ? std::span<const float>(norm) : std::span<const float>(query)));
  auto params = test_value(kernel_upload<float>(ctx,std::array{1e-6f,3e-5f}));
  auto mix_params = test_value(kernel_upload<float>(ctx,std::array{1e-6f,0.f,1.f,0.f}));
  auto norm_params = test_value(kernel_upload<float>(ctx,std::array{3e-5f,0.f,1.f,0.f}));
  auto step = test_value(kernel_upload<uint32_t>(ctx,std::array{9u,m,0u,0u}));
  const uint32_t rows = selected == UINT32_MAX ? n : 1u;
  auto normalized = test_value(kernel_buffer(ctx,size_t(m)*sources*k*4));
  auto scores = test_value(kernel_buffer(ctx,size_t(m)*sources*n*4));
  auto mixed = test_value(kernel_buffer(ctx,size_t(m)*n*k*4));
  auto picked = test_value(kernel_buffer(ctx,size_t(m)*rows*k*4));
  auto expected = test_value(kernel_buffer(ctx,size_t(m)*rows*k*4));
  auto actual = test_value(kernel_buffer(ctx,size_t(m)*rows*k*4));
  std::array<const Buffer*,5> in{};
  for (uint32_t s = 0; s < 5; ++s) in[s] = &input[std::min(s,sources-1)];
  auto batch = test_value(KernelBatch::create(ctx));
  test_ok(batch.add("reference sources","block_ops",{sources,k,1,1,8},{sources,m,1},
      {{0,*in[0]},{1,*in[1]},{2,mix_params},{3,normalized,true},{4,*in[2]},{5,*in[3]},{6,*in[4]}}));
  test_ok(batch.add("reference scores","dense_proj",{m*sources,k,n,1,uint32_t(type)},{1,m*sources,1},
      {{0,normalized},{1,w},{2,scales},{3,scores,true}}));
  test_ok(batch.add("reference mix","block_ops",{n,k,sources,1,4},{(k+127)/128,n,m},
      {{0,normalized},{1,scores},{3,mixed,true}}));
  const Buffer* old = &mixed;
  if (selected != UINT32_MAX) {
    test_ok(batch.add("reference select","block_ops",{m,k,selected+1,n,11},{(k+127)/128,m,1},
        {{0,mixed},{3,picked,true}}));
    old = &picked;
  }
  if (weighted) {
    test_ok(batch.add("reference norm","block_ops",{m*rows,k,1,1,0},{m*rows,1,1},
        {{0,*old},{1,nw},{2,norm_params},{3,expected,true}}));
    old = &expected;
  }
  // FORMAT: low byte GGUF query type; bit 8 RMS; bit 9 select; bits 10..11 query.
  const uint32_t format = uint32_t(type) | (weighted ? 256u : 0u) |
      (selected == UINT32_MAX ? 0u : 512u | (selected<<10));
  const auto label = "fused depth M=" + std::to_string(m) + " K=" + std::to_string(k) +
      " sources=" + std::to_string(sources) + " queries=" + std::to_string(n) +
      " format=" + std::to_string(format) + " cancellation=" + std::to_string(cancellation) +
      " wide_range=" + std::to_string(wide_range);
  test_ok(batch.add(label,m>=64?"fused_depth_prefill":"fused_depth",{m,k,n,sources,format},{m,rows,1},
      {{0,*in[0]},{1,*in[1]},{2,*in[2]},{3,*in[3]},{4,*in[4]},
       {5,w},{6,nw},{7,actual,true},{8,params},{9,scales},{10,step}}));
  const auto cpu = reference(x,query,norm,m,k,n,selected);
  // Reuse the graph across active-tail changes and a cursor rollback. This
  // stateless kernel must neither depend on position nor overwrite inactive rows.
  for (uint32_t active : {m, m > 1 ? m-1 : 0u, 0u, m}) {
    step.data<uint32_t>()[0] = active == 0 ? 2 : 9;
    step.data<uint32_t>()[1] = active;
    std::fill_n(actual.data<float>(),size_t(m)*rows*k,-12345.f);
    test_ok(batch.run()); // Only invoked by the orchestrator's serialized test entry.
    const size_t count = size_t(active)*rows*k;
    for (size_t i = 0; i < count; ++i) {
      const uint32_t got = std::bit_cast<uint32_t>(actual.data<float>()[i]);
      const uint32_t expected_bits = std::bit_cast<uint32_t>(old->data<float>()[i]);
      if (!test_fp32_close(actual.data<float>()[i],old->data<float>()[i])) {
        std::ostringstream message;
        message << label << " changed baseline FP32 order at " << i
                << " active=" << active << std::setprecision(9)
                << " actual=" << actual.data<float>()[i] << " expected=" << old->data<float>()[i]
                << std::hex << " actual_bits=0x" << got << " expected_bits=0x" << expected_bits;
        test_require(false, message.str());
      }
    }
    if (count) {
      const auto expected_cpu = std::span(cpu).first(count);
      const float error = test_value(kernel_max_error({actual.data<float>(),count},expected_cpu));
      float max_reference = 0.f;
      for (float value : expected_cpu) max_reference = std::max(max_reference,std::abs(value));
      // Adversarial source cancellation magnifies the baseline FP32 reduction
      // error versus double. Use an absolute + L-infinity relative bound only
      // there; every element must still match the old GPU chain bit for bit.
      const float limit = wide_range ? std::min(1e-4f,4e-5f+1e-5f*max_reference) : 4e-5f;
      if (!(error < limit)) {
        const float old_error = test_value(kernel_max_error({old->data<float>(),count},expected_cpu));
        size_t worst = 0;
        for (size_t i = 0; i < count; ++i) {
          if (std::abs(actual.data<float>()[i]-cpu[i]) >
              std::abs(actual.data<float>()[worst]-cpu[worst])) worst = i;
        }
        std::ostringstream message;
        message << std::setprecision(9) << label << " active=" << active
                << " past=" << step.data<uint32_t>()[0]
                << " CPU max_abs_err=" << error << " limit=" << limit
                << " old_chain_CPU_max_abs_err=" << old_error
                << " max_CPU_reference_magnitude=" << max_reference
                << " worst_index=" << worst << " actual=" << actual.data<float>()[worst]
                << " old_chain=" << old->data<float>()[worst] << " CPU=" << cpu[worst];
        test_require(false, message.str());
      }
    }
    for (size_t i = count; i < size_t(m)*rows*k; ++i)
      if (actual.data<float>()[i] != -12345.f) test_require(false, "fused depth wrote inactive tail");
  }
  return batch.measurements().back().diagnostics.registers;
}

// ModelGpu::mix_pair must record one dispatch whose outputs equal, bit for bit,
// the two ModelGpu::mix launches it replaces. The banks may differ in depth.
uint32_t check_pair(VkDeviceContext& ctx, uint32_t m, uint32_t h, uint32_t attention_sources,
                    uint32_t message_sources, uint32_t selected, bool reject) {
  ModelConfig config{};
  config.hidden = h;
  config.epsilon = 3e-5f;
  const uint32_t attention_rows = selected == UINT32_MAX ? 1u : 3u;
  std::deque<Buffer> input;
  for (uint32_t s = 0; s < 10; ++s) {
    std::vector<float> values(size_t(m)*h);
    for (size_t i = 0; i < values.size(); ++i) {
      const float v = float(int((i*(s+3)+s)%31)-15)*0.0625f;
      // Wide magnitudes expose any change in FP32 reduction order.
      values[i] = std::ldexp(v,int(((i%h)/16)%8)-3);
    }
    input.push_back(test_value(kernel_upload<float>(ctx,values)));
  }
  std::vector<float> weights(size_t(h)*4);
  for (size_t i = 0; i < weights.size(); ++i) weights[i] = float(int((i*7)%17)-8)*0.125f;
  auto message_query = test_value(kernel_upload<float>(ctx,weights));
  auto attention_query = test_value(kernel_upload<float>(ctx,
      std::span<const float>(weights).subspan(h,size_t(h)*attention_rows)));
  const ModelMatrix mq{&message_query,&message_query,h,4,GgufType::F32};
  const ModelMatrix aq{&attention_query,&attention_query,h,attention_rows,GgufType::F32};
  std::vector<const Buffer*> attention_earlier, message_earlier;
  for (uint32_t s = 0; s+1 < attention_sources; ++s) attention_earlier.push_back(&input[s]);
  for (uint32_t s = 0; s+1 < message_sources; ++s) message_earlier.push_back(&input[5+s]);
  const Buffer& attention_current = input[4];
  const Buffer& message_current = input[9];
  // Row 2 is inactive when M > 2: both paths must leave it untouched.
  const uint32_t active = m > 2 ? m-1 : m;
  auto step = test_value(kernel_upload<uint32_t>(ctx,std::array{0u,active,0u,0u}));
  auto split_batch = test_value(KernelBatch::create(ctx));
  auto pair_batch = test_value(KernelBatch::create(ctx));
  auto split = test_value(ModelGpu::create(ctx,split_batch,config,step,m));
  auto paired = test_value(ModelGpu::create(ctx,pair_batch,config,step,m));
  if (reject) {
    const auto refused = [&](const Result<ModelDepthPair>& result, std::string_view what) {
      test_require(!result && result.error().code == ErrorCode::invalid_argument,
                   "mix_pair accepted " + std::string(what));
      test_require(pair_batch.measurements().empty(), "rejected mix_pair recorded work");
    };
    const std::vector<const Buffer*> many(5,&input[0]), hole{nullptr};
    auto tiny = test_value(kernel_buffer(ctx,4));
    refused(paired.mix_pair(many,attention_current,aq,message_earlier,message_current,mq,selected),"six sources");
    refused(paired.mix_pair(attention_earlier,attention_current,aq,many,message_current,mq,selected),"six messages");
    refused(paired.mix_pair(hole,attention_current,aq,message_earlier,message_current,mq,selected),"a null source");
    refused(paired.mix_pair(attention_earlier,tiny,aq,message_earlier,message_current,mq,selected),"a short source");
    refused(paired.mix_pair(attention_earlier,attention_current,aq,message_earlier,tiny,mq,selected),"a short message");
    refused(paired.mix_pair(attention_earlier,attention_current,aq,message_earlier,message_current,aq,selected),
            "a short message query");
    refused(paired.mix_pair(attention_earlier,attention_current,aq,message_earlier,message_current,mq,3),
            "an out-of-range selection");
    refused(paired.mix_pair(attention_earlier,attention_current,mq,message_earlier,message_current,mq,UINT32_MAX),
            "an unselected multi-row attention query");
    auto half = mq;
    half.type = GgufType::F16;
    refused(paired.mix_pair(attention_earlier,attention_current,aq,message_earlier,message_current,half,selected),
            "a half-precision query");
  }
  const auto* attention = test_value(split.mix(attention_earlier,attention_current,aq,nullptr,selected));
  const auto* messages = test_value(split.mix(message_earlier,message_current,mq));
  const auto result = test_value(paired.mix_pair(attention_earlier,attention_current,aq,
      message_earlier,message_current,mq,selected));
  test_require(pair_batch.measurements().size() == 1, "mix_pair must record one dispatch");
  if(m>=64) {
    test_ok(pair_batch.prepare());
    const auto& graph=*test_value(pair_batch.recorded_graph());
    test_require(graph.dispatches.front().workgroup==std::array{128u,1u,1u},
                 "prefill paired depth must use a 128-thread workgroup");
  }
  for (const Buffer* b : {attention,result.attention,messages,result.messages})
    std::fill_n(b->data<float>(),b->size()/4,-12345.f);
  test_ok(split_batch.run());
  test_ok(pair_batch.run());
  const auto label = "paired depth M=" + std::to_string(m) + " K=" + std::to_string(h) + " sources=" +
      std::to_string(attention_sources) + "/" + std::to_string(message_sources) +
      " selected=" + std::to_string(selected);
  test_require(std::memcmp(attention->mapped(),result.attention->mapped(),size_t(m)*h*4) == 0,
               label + " changed attention bits");
  test_require(std::memcmp(messages->mapped(),result.messages->mapped(),size_t(m)*4*h*4) == 0,
               label + " changed message bits");
  test_require(active == m || result.messages->data<float>()[size_t(active)*4*h] == -12345.f,
               label + " wrote an inactive row");
  const auto& d = pair_batch.measurements().front().diagnostics;
  test_require(d.register_spill_stats && d.registers <= 64 && !d.spills && !d.fills,
               label + " exceeded 64 GRFs or spilled");
  return d.registers;
}
}

bool run_fused_depth_tests() {
  auto ctx = test_value(VkDeviceContext::create());
  uint32_t max_registers = 0;
  const auto check = [&](uint32_t m,uint32_t k,GgufType type,uint32_t sources,uint32_t n,
                         bool weighted,uint32_t selected,bool cancellation=false,bool wide_range=false) {
    max_registers = std::max(max_registers,check_case(ctx,m,k,type,sources,n,weighted,selected,cancellation,wide_range));
  };
  for (uint32_t m : {1u,4u,8u,64u}) {
    for (auto type : {GgufType::F32,GgufType::F16,GgufType::BF16,GgufType::Q8_0}) {
      check(m,160,type,5,4,false,UINT32_MAX);
      check(m,160,type,3,3,true,2);
    }
    check(m,2304,GgufType::F32,1,1,true,UINT32_MAX);
    check(m,2304,GgufType::F32,5,4,true,UINT32_MAX);
    check(m,160,GgufType::F32,4,4,true,3,true);
    // Prepared RMS for every source count, scalar projection, and unequal partials.
    check(m,160,GgufType::F32,2,1,false,UINT32_MAX);
    check(m,160,GgufType::F32,2,1,true,UINT32_MAX);
    check(m,129,GgufType::F32,3,3,true,1,false,true);
    check(m,2304,GgufType::F32,3,4,true,0,false,true);
    check(m,2304,GgufType::F32,4,4,true,3,false,true);
    // The refined path also covers two-source projections and RMS subgroups
    // with no elements when the source width is smaller than the workgroup.
    check(m,2304,GgufType::F32,2,4,true,2,false,true);
    check(m,17,GgufType::F32,1,3,false,UINT32_MAX,false,true);
  }
  std::cout << "Fused depth baseline/CPU, query formats, selected RMS, active tails and rewind passed; max GRFs="
            << max_registers << ", zero spills/fills\n";
  uint32_t pair_registers = 0;
  // Every depth combination the loop graph can produce, at both query layouts.
  for (uint32_t attention = 1; attention <= 5; ++attention)
    for (uint32_t message = 1; message <= 5; ++message)
      for (const uint32_t selected : {UINT32_MAX,0u})
        pair_registers = std::max(pair_registers,
            check_pair(ctx,1,2304,attention,message,selected,attention == 2 && message == 3));
  for (const uint32_t m : {4u,8u,64u})
    pair_registers = std::max(pair_registers,check_pair(ctx,m,160,3,5,2,false));
  pair_registers = std::max(pair_registers,check_pair(ctx,1,17,4,2,1,false));
  std::cout << "Paired depth mix matched both single mixes bit for bit; max GRFs="
            << pair_registers << ", zero spills/fills\n";
  return true;
}
}
