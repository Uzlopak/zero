#include "test_support.hpp"
#include "model_gpu.hpp"
#include "model_runner_test_fixture.hpp"
#include "q8_codec.hpp"
#include <array>
#include <bit>
#include <cmath>
#include <cstring>
#include <iostream>

namespace zero {
namespace {
constexpr float canary = -731.25f;
void check_raw_metadata(VkDeviceContext& ctx,ModelConfig cfg) {
  cfg.hidden=64;
  auto payload=test_value(kernel_buffer(ctx,7*64));
  auto scales=test_value(kernel_buffer(ctx,7*4));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,1u,0u,0u,0u,0u,0u,0u}));
  auto greedy=test_value(kernel_upload<uint32_t>(ctx,std::array{0u}));
  auto short_buffer=test_value(kernel_buffer(ctx,4));const Buffer empty;
  const ModelMatrix full{&payload,&scales,64,7,GgufType::Q8_0};
  const auto rejects=[&](ModelMatrix matrix,const Buffer& tokens,const Buffer& ids){
    auto batch=test_value(KernelBatch::create(ctx));
    auto gpu=test_value(ModelGpu::create(ctx,batch,cfg,step,1));
    const auto result=gpu.embed(tokens,ids,matrix);
    test_require(!result && result.error().code==ErrorCode::invalid_argument,
        "raw embedding accepted malformed metadata");
    test_require(batch.measurements().empty(),"raw embedding recorded invalid metadata");
  };
  auto bad=full;bad.payload=&short_buffer;rejects(bad,step,greedy);
  bad=full;bad.scales=&short_buffer;rejects(bad,step,greedy);
  bad=full;bad.payload=nullptr;rejects(bad,step,greedy);
  bad=full;bad.scales=nullptr;rejects(bad,step,greedy);
  bad=full;bad.k=65;rejects(bad,step,greedy);
  bad=full;bad.k=96;rejects(bad,step,greedy);
  rejects(full,short_buffer,greedy);rejects(full,step,empty);
}
uint32_t check_case(VkDeviceContext& ctx, ModelConfig cfg, uint32_t m, uint32_t k,
                    GgufType type = GgufType::Q8_0) {
  cfg.hidden = k;
  constexpr uint32_t vocab = 7;
  const size_t row_bytes = test_value(q8_row_bytes(k)), count = size_t(m)*k;
  std::vector<uint8_t> raw(vocab*row_bytes);
  constexpr std::array<uint16_t,6> bits{0x0000,0x8000,0x1400,0x3000,0x3c00,0xb800};
  for (uint32_t row = 0; row < vocab; ++row) for (uint32_t b = 0; b < k/32; ++b) {
    const uint16_t d = row == 0 ? 0 : bits[(row+b)%bits.size()];
    auto* block = raw.data()+row*row_bytes+b*34;
    block[0] = uint8_t(d); block[1] = uint8_t(d>>8);
    // Opposed channels prevent a signed sum from masquerading as sum-of-squares.
    for (uint32_t i = 0; i < 32; ++i) {
      const int v = i < 2 ? (i == 0 ? -128 : 127) : (i&1 ? -1 : 1)*int((i+row+b)%113);
      block[2+i] = uint8_t(int8_t(v));
    }
  }
  const auto packed = test_value(pack_q8_rows(raw));
  auto payload = test_value(kernel_upload<uint32_t>(ctx,packed.payload)), scales = test_value(kernel_upload<uint32_t>(ctx,packed.scales));
  std::vector<std::vector<float>> cpu(vocab,std::vector<float>(k));
  for (uint32_t row = 0; row < vocab; ++row)
    test_ok(q8_decode_row(std::span(raw).subspan(row*row_bytes,row_bytes),cpu[row]));
  if (type == GgufType::BF16) {
    std::vector<uint16_t> encoded(size_t(vocab)*k);
    for (uint32_t row = 0; row < vocab; ++row) for (uint32_t i = 0; i < k; ++i) {
      encoded[size_t(row)*k+i] = uint16_t(std::bit_cast<uint32_t>(cpu[row][i])>>16);
      cpu[row][i] = std::bit_cast<float>(uint32_t(encoded[size_t(row)*k+i])<<16);
    }
    payload = test_value(kernel_upload<uint16_t>(ctx,encoded));
  }
  std::vector<float> norm(k);
  for (uint32_t i = 0; i < k; ++i) norm[i] = i%5 == 0 ? 0 : float(int(i%13)-6)*0.1875f;
  auto nw = test_value(kernel_upload<float>(ctx,norm));
  const ModelMatrix embedding{&payload,type == GgufType::Q8_0 ? &scales : nullptr,k,vocab,type};
  const ModelMatrix weight{&nw,&nw,k,1,GgufType::F32};
  std::vector<uint32_t> step_words(4+((m+3)/4)*4);
  for (uint32_t t = 0; t < m; ++t) step_words[4+t] = (t*3+2)%vocab;
  auto step = test_value(kernel_upload<uint32_t>(ctx,step_words));
  // Constructor step differs deliberately: embed_norm must use its explicit step argument.
  auto unused_step = test_value(kernel_upload<uint32_t>(ctx,std::array{0u,0u,0u,0u}));
  std::vector<uint32_t> ids(size_t(m)+2);
  for (uint32_t i = 0; i < ids.size(); ++i) ids[i] = i%vocab;
  ids[0] = 0; ids[m] = vocab-1;
  auto greedy = test_value(kernel_upload<uint32_t>(ctx,ids));
  auto old = test_value(KernelBatch::create(ctx)), fused = test_value(KernelBatch::create(ctx));
  auto legacy = test_value(ModelGpu::create(ctx,old,cfg,unused_step,m)), candidate = test_value(ModelGpu::create(ctx,fused,cfg,unused_step,m));
  const auto decoded_cpu=cpu;
  const Buffer* decoded_expected=nullptr;
  const Buffer* expected = nullptr;
  if (type == GgufType::Q8_0 && uint64_t(k+16u)*sizeof(float)<=ctx.properties().limits.maxComputeSharedMemorySize) {
    const auto& decoded = (*test_value(legacy.embed(step,greedy,embedding)));
    decoded_expected=&decoded;
    expected = test_value(legacy.norm(decoded,1,k,&weight));
  }
  const auto& actual = (*test_value(candidate.embed_norm(step,greedy,embedding,weight)));
  if (fused.measurements().size() != 1) test_require(false, "embedding_norm must use one dispatch");
  test_ok(fused.prepare());
  if ((*test_value(fused.recorded_graph())).dispatches[0].grid != std::array{m,1u,1u})
    test_require(false, "embedding_norm requires one 128-thread WG per token");
  for (uint32_t row = 0; row < vocab; ++row) {
    double sum = 0;
    for (float v : cpu[row]) sum += double(v)*v;
    const double inv = 1/std::sqrt(sum/k+cfg.epsilon);
    for (uint32_t i = 0; i < k; ++i) cpu[row][i] = float(double(cpu[row][i])*norm[i]*inv);
  }
  const auto label = "embedding_norm M="+std::to_string(m)+" K="+std::to_string(k);
  for (uint32_t previous : {0u,1u,m+1})
    for (uint32_t active : {m,m > 1 ? m-1 : 0u,0u,m}) {
      step.data<uint32_t>()[0] = active == 0 ? 2 : 9;
      step.data<uint32_t>()[1] = active; step.data<uint32_t>()[2] = previous;
      std::fill_n(actual.data<float>(),count,canary);
      if (expected) test_ok(old.run());
      test_ok(fused.run()); // Orchestrator grants the serialized GPU lease.
      if (expected && std::memcmp(actual.mapped(),expected->mapped(),count*4))
        test_require(false, label+" differs bitwise from embed + weighted RMS, previous="+std::to_string(previous));
      for (uint32_t t = 0; t < m; ++t) {
        const uint32_t row = t == 0 && previous ? ids[previous-1] : step_words[4+t];
        test_ok(require_kernel_accuracy(label+" independent CPU",test_value(kernel_max_error({actual.data<float>()+t*k,k},cpu[row])),4e-6f));
      }
    }
  // Invalid submitted IDs, greedy IDs, and one-based greedy pointers must
  // uniformly abort only the affected token before any shared-memory barrier.
  for (uint32_t invalid = 0; invalid < 3; ++invalid) {
    std::copy(step_words.begin(),step_words.end(),step.data<uint32_t>());
    step.data<uint32_t>()[1] = m;
    std::copy(ids.begin(),ids.end(),greedy.data<uint32_t>());
    const uint32_t skipped = invalid == 0 ? m-1 : 0;
    if (invalid == 0) step.data<uint32_t>()[4+skipped] = vocab;
    else {
      step.data<uint32_t>()[2] = invalid == 1 ? 1u : uint32_t(ids.size()+1);
      if (invalid == 1) greedy.data<uint32_t>()[0] = vocab;
    }
    std::fill_n(actual.data<float>(),count,canary);
    if(decoded_expected) {
      std::fill_n(decoded_expected->data<float>(),count,canary);
      test_ok(old.run());
      for(uint32_t t=0;t<m;++t)for(uint32_t c=0;c<k;++c) {
        const float value=decoded_expected->data<float>()[t*k+c];
        test_require(t==skipped?value==canary:value==decoded_cpu[step_words[4+t]][c],
            label+" raw embedding dynamic-ID guard failed");
      }
    }
    test_ok(fused.run());
    for (uint32_t t = 0; t < m; ++t) for (uint32_t i = 0; i < k; ++i) {
      const float value = actual.data<float>()[t*k+i];
      if (t == skipped ? value != canary : !(std::abs(value-cpu[step_words[4+t]][i]) < 4e-6f))
        test_require(false, label+" invalid-token/pointer guard failed");
    }
  }
  // Host metadata validation precedes recording, including on this sealed batch.
  const auto rejects = [&](const Buffer& submitted_step, const Buffer& selected, ModelMatrix e, ModelMatrix n) {
    const auto recorded = fused.measurements().size();
    const auto result = candidate.embed_norm(submitted_step,selected,e,n);
    test_require(!result && result.error().code == ErrorCode::invalid_argument,
                 label+" failed to reject malformed metadata");
    test_require(fused.measurements().size() == recorded,
                 label+" recorded work for malformed metadata");
  };
  auto short_step = test_value(kernel_upload<uint32_t>(ctx,std::array{0u,0u,0u,0u}));
  auto short_buffer = test_value(kernel_buffer(ctx,4));
  auto bad = embedding; bad.type = GgufType::F32; rejects(step,greedy,bad,weight);
  bad = embedding; bad.payload = &short_buffer; rejects(step,greedy,bad,weight);
  if (type == GgufType::Q8_0) {
    bad = embedding; bad.scales = &short_buffer; rejects(step,greedy,bad,weight);
  }
  bad = weight; bad.type = GgufType::BF16; rejects(step,greedy,embedding,bad);
  bad = weight; bad.n = 2; rejects(step,greedy,embedding,bad);
  bad = weight; bad.k = k+32; rejects(step,greedy,embedding,bad);
  bad = embedding; bad.n = 0; rejects(step,greedy,bad,weight);
  rejects(short_step,greedy,embedding,weight);
  const Buffer empty;
  rejects(step,empty,embedding,weight);
  return fused.measurements()[0].diagnostics.registers;
}
}
bool run_embedding_norm_tests() {
  const auto file = model_runner_test::open_fixture();
  const auto cfg = test_value(ModelConfig::create(file));
  auto ctx = test_value(VkDeviceContext::create());
  check_raw_metadata(ctx,cfg);
  uint32_t maximum = 0;
  for (uint32_t m : {1u,4u,8u,64u}) for (uint32_t k : {64u,160u,2304u})
    for (auto type : {GgufType::Q8_0,GgufType::BF16})
      maximum = std::max(maximum,check_case(ctx,cfg,m,k,type));
  // Q8 rereads payloads and only retains sixteen RMS partials in SLM.
  // Exercise a row wider than device SLM without invoking the legacy row cache.
  const uint32_t wide=(ctx.properties().limits.maxComputeSharedMemorySize/uint32_t(sizeof(float))/32u+1u)*32u;
  maximum=std::max(maximum,check_case(ctx,cfg,1,wide,GgufType::Q8_0));
  std::cout << "PASS embedding_norm old-chain/CPU, all padded rows, greedy/header IDs, guards and zero rows; max GRFs="
            << maximum << ", zero spills/fills\n";
  return true;
}
}
