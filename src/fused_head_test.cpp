#include "test_support.hpp"
#include "model_gpu.hpp"
#include "model_runner_test_fixture.hpp"
#include "model_sampling.hpp"
#include "q8_codec.hpp"
#include "specialization_ids.hpp"
#include <array>
#include <bit>
#include <cmath>
#include <iostream>
#include <limits>

namespace zero {
namespace {
enum class Pattern { general, saturated_tie, padded_nan, valid_nan, negative_infinity, k_edges };
void check_invalid(VkDeviceContext& ctx, const ModelConfig& cfg) {
  auto input=test_value(kernel_buffer(ctx,4*64*sizeof(float))), data=test_value(kernel_buffer(ctx,64*16));
  auto scales=test_value(kernel_buffer(ctx,16*sizeof(uint32_t)));
  auto tiny=test_value(kernel_buffer(ctx,sizeof(uint32_t)));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,4u,0u,0u}));
  const ModelMatrix valid{&data,&scales,64,16,GgufType::Q8_0};
  const auto reject=[&](const Buffer& x, ModelMatrix w, uint32_t rows, uint32_t visible) {
    auto batch = test_value(KernelBatch::create(ctx));
    auto gpu = test_value(ModelGpu::create(ctx,batch,cfg,step,4));
    const auto result = gpu.lm_head(x,w,rows,visible);
    test_require(!result && result.error().code == ErrorCode::invalid_argument,
                 "Invalid head shape/buffer was accepted");
    test_require(batch.measurements().empty(), "Invalid head recorded GPU work");
  };
  reject(input,valid,0,16); reject(input,valid,5,16); reject(input,valid,4,17);
  reject(tiny,valid,4,16);
  for (uint32_t fault=0; fault<6; ++fault) {
    auto w=valid;
    if (fault==0) w.type=GgufType::F32;
    if (fault==1) w.payload=nullptr;
    if (fault==2) w.scales=nullptr;
    if (fault==3) w.k=63;
    if (fault==4) w.payload=&tiny;
    if (fault==5) w.scales=&tiny;
    reject(input,w,4,16);
  }
}
uint32_t check_case(VkDeviceContext& ctx, ModelConfig cfg, uint32_t m, uint32_t k,
                uint32_t n, uint32_t vocab, float cap, Pattern pattern,
                GgufType type = GgufType::Q8_0) {
  cfg.hidden=k; cfg.softcap=cap;
  std::vector<uint8_t> raw(size_t(n)*test_value(q8_row_bytes(k)));
  const uint32_t blocks=k/32;
  for (uint32_t row=0; row<n; ++row) for (uint32_t block=0; block<blocks; ++block) {
    auto* p=raw.data()+(size_t(row)*blocks+block)*34;
    uint16_t scale=uint16_t(0x2400u+(row+block)%11u); // Small finite FP16, with irregular mantissas.
    if ((row+block)%3u==0u) scale|=0x8000u;
    if (pattern==Pattern::saturated_tie) scale=0x3800;
    if ((pattern==Pattern::padded_nan && row>=vocab) ||
        (pattern==Pattern::valid_nan && row==3) || pattern==Pattern::negative_infinity) scale=0x7c00;
    p[0]=uint8_t(scale); p[1]=uint8_t(scale>>8);
    for (uint32_t i=0;i<32;++i) {
      int q=int((row*13+block*7+i*3)%31)-15;
      if (pattern==Pattern::saturated_tie) q=row==0?126:row==1?127:0;
      if ((pattern==Pattern::padded_nan && row>=vocab) ||
          (pattern==Pattern::valid_nan && row==3)) q=0;
      if (pattern==Pattern::negative_infinity) q=-1;
      p[2+i]=uint8_t(int8_t(q));
    }
  }
  const auto packed=test_value(pack_q8_rows(raw));
  auto payload=test_value(kernel_upload<uint32_t>(ctx,packed.payload)), scales=test_value(kernel_upload<uint32_t>(ctx,packed.scales));
  std::vector<float> bf16;
  if (type == GgufType::BF16) {
    bf16.resize(size_t(k)*n);
    for (uint32_t row=0; row<n; ++row)
      test_ok(q8_decode_row(std::span(raw).subspan(size_t(row)*blocks*34,blocks*34),
                           std::span(bf16).subspan(size_t(row)*k,k)));
    std::vector<uint16_t> bits(bf16.size());
    for (size_t i=0; i<bits.size(); ++i) {
      bits[i]=uint16_t(std::bit_cast<uint32_t>(bf16[i])>>16);
      bf16[i]=std::bit_cast<float>(uint32_t(bits[i])<<16);
    }
    payload=test_value(kernel_upload<uint16_t>(ctx,bits));
  }
  std::vector<float> x(size_t(m)*k);
  for (size_t i=0;i<x.size();++i)
    x[i]=pattern==Pattern::general || pattern==Pattern::padded_nan || pattern==Pattern::valid_nan
        ? float(int((i*11+i/k*7)%37)-18)/37.f : 1.f;
  if (pattern==Pattern::k_edges) for (uint32_t j=0;j<k;++j)
    x[j]=(j%256<4 || j%256>=252)?float(int(j%13)-6)*0.125f:0.f;
  auto input=test_value(kernel_upload<float>(ctx,x));
  auto step=test_value(kernel_upload<uint32_t>(ctx,std::array{0u,m,0u,0u}));
  const ModelMatrix matrix{&payload,type == GgufType::Q8_0 ? &scales : nullptr,k,n,type};
  auto baseline = test_value(KernelBatch::create(ctx)), candidate = test_value(KernelBatch::create(ctx));
  auto old = test_value(ModelGpu::create(ctx,baseline,cfg,step,m)), gpu = test_value(ModelGpu::create(ctx,candidate,cfg,step,m));
  const ModelMatrix legacy{&payload,&scales,k,n,type};
  const auto& old_logits=(*test_value(old.softcap((*test_value(old.dense("old head",input,legacy,m,type == GgufType::Q8_0))),n,m)));
  const auto head=test_value(gpu.lm_head(input,matrix,m,vocab));
  if (candidate.measurements().size()!=1)
    test_require(false, "Head epilogue must record one dispatch before greedy merge");
  if (!head.logits || head.logits->size()!=size_t(m)*n*4 || (vocab && (!head.partials || !head.partial_count)))
    test_require(false, "Invalid fused head output ABI");
  auto ids=test_value(kernel_buffer(ctx,(m+1)*sizeof(int32_t)));
  if (vocab) test_ok(candidate.add("head merge","inkling_greedy",
      {m,n,vocab,head.partial_count,INKLING_GREEDY_HEAD_MERGE},{1,m,1},
      {{1,*head.partials},{2,ids,true},{10,step}}));
  constexpr float canary=-12345.f;
  uint32_t replay=0;
  for (uint32_t active : {m,m>1?m-1:m,0u,m}) {
    if (pattern==Pattern::k_edges && replay++!=0) {
      // Isolate first/last K16 panels and then zero, exercising the odd nine-
      // iteration K stripe without depending on the shader's address mapping.
      for (uint32_t j=0;j<k;++j)
        x[j]=((replay==2 && j<16) || (replay==3 && j>=k-16))?float(int(j%9)-4)*0.25f:0.f;
      std::ranges::copy(x,input.data<float>());
    }
    // Reuse the M1 graph with changed and zero FP32 inputs. The uncapped
    // case below exposes low-bit arithmetic differences hidden by saturation.
    if (m==1 && pattern==Pattern::general && replay++!=0) {
      for (size_t i=0;i<x.size();++i)
        x[i]=replay==3?0.f:float(int((i*23+replay*17)%47)-23)/47.f;
      std::ranges::copy(x,input.data<float>());
    }
    step.data<uint32_t>()[0]=active?17:3; step.data<uint32_t>()[1]=active;
    std::fill_n(head.logits->data<float>(),size_t(m)*n,canary);
    std::fill_n(ids.data<int32_t>(),m+1,-1234);
    test_ok(baseline.run()); test_ok(candidate.run());
    const uint32_t rows=m==1?1:active;
    for (size_t i=0;i<size_t(rows)*n;++i) {
      const float actual=head.logits->data<float>()[i], expected=old_logits.data<float>()[i];
      if (!(std::isnan(actual)&&std::isnan(expected)) &&
          !test_fp32_close(actual,expected)) {
        std::cerr << "head type=" << uint32_t(type) << " cap=" << cap
                  << " actual=" << actual << " expected=" << expected << '\n';
        test_require(false, "Fused head changed old logit bits M="+std::to_string(m)+" at "+std::to_string(i));
      }
    }
    for (size_t i=size_t(rows)*n;i<size_t(m)*n;++i)
      if (head.logits->data<float>()[i]!=canary) test_require(false, "Head wrote inactive row");
    for (uint32_t t=0;t<rows;++t) {
      const std::span expected(old_logits.data<float>()+size_t(t)*n,n);
      if (vocab) {
        const auto winner_result=model_cli_detail::greedy_token(expected.first(vocab));
        if (!winner_result)
          test_require(winner_result.error().code == ErrorCode::validation,
                       "Head scalar reference returned an unexpected error");
        const int32_t winner=winner_result ? *winner_result : -1;
        if (ids.data<int32_t>()[t]!=winner) test_require(false, "Fused head greedy mismatch");
        if (pattern==Pattern::saturated_tie && winner!=0)
          test_require(false, "Saturation fixture did not tie after softcap");
      }
      if (pattern!=Pattern::general && pattern!=Pattern::saturated_tie && pattern!=Pattern::k_edges) continue;
      std::vector<float> decoded(k);
      for (uint32_t row=0;row<n;++row) {
        test_ok(q8_decode_row(std::span(raw).subspan(size_t(row)*test_value(q8_row_bytes(k)),test_value(q8_row_bytes(k))),decoded));
        if (type == GgufType::BF16)
          std::copy_n(bf16.begin()+size_t(row)*k,k,decoded.begin());
        double dot=0;
        for (uint32_t j=0;j<k;++j) dot+=double(decoded[j])*x[size_t(t)*k+j];
        if (cap>0) dot=cap*std::tanh(dot/cap);
        if (std::abs(double(head.logits->data<float>()[size_t(t)*n+row])-dot)>1e-4)
          test_require(false, "Head independent CPU reference mismatch");
      }
    }
    if (vocab) for (uint32_t t=rows;t<=m;++t)
      if (ids.data<int32_t>()[t]!=-1234) test_require(false, "Head merge overwrote inactive row/guard");
  }
  const auto& diagnostics=candidate.measurements().front().diagnostics;
  if (m==1 && k==2304 && type==GgufType::Q8_0 && ctx.xmx_anv_accumulator_layout() &&
      require_kernel_subgroup(ctx.subgroup_support(),8,true)) {
    const bool wide=n>=128;
    const auto tile=wide?128u:8u;
    test_require(head.partial_count==(vocab+tile-1)/tile,"decode head must emit one candidate per output tile");
    test_require(diagnostics.subgroup_size==8 && diagnostics.registers<=(wide?48u:32u) &&
        diagnostics.slm_bytes<=(wide?10500u:88u) && !diagnostics.spills && !diagnostics.fills,
        "decode head N="+std::to_string(n)+" GRF="+std::to_string(diagnostics.registers)+" SLM="+std::to_string(diagnostics.slm_bytes));
  }
  return diagnostics.registers;
}
}
bool run_fused_head_tests() {
  const auto file=model_runner_test::open_fixture();
  const auto cfg = test_value(ModelConfig::create(file));
  auto ctx = test_value(VkDeviceContext::create(false));
  check_invalid(ctx,cfg);
  uint32_t registers=0;
  const auto check=[&](uint32_t m,uint32_t k,uint32_t n,uint32_t v,float cap,Pattern pattern) {
    registers=std::max(registers,check_case(ctx,cfg,m,k,n,v,cap,pattern));
  };
  check(1,64,37,0,1.4f,Pattern::general);
  for (uint32_t m : {1u,4u,8u,64u}) {
    check(m,160,37,31,1.4f,Pattern::general);
    check(m,64,13,9,1.4f,Pattern::saturated_tie);
    check(m,64,13,9,1.4f,Pattern::padded_nan);
    check(m,64,13,9,0.f,Pattern::valid_nan);
    check(m,64,13,9,0.f,Pattern::negative_infinity);
    check(m,64,13,9,1.4f,Pattern::negative_infinity);
  }
  for (uint32_t m : {1u,4u,8u,64u}) check(m,2304,41,37,1.4f,Pattern::general);
  check(1,2304,41,37,0.f,Pattern::general);
  check(1,2304,41,0,0.f,Pattern::general);
  check(1,2304,259,251,0.f,Pattern::general);
  check(1,2304,257,129,1.4f,Pattern::padded_nan);
  check(1,2304,137,0,0.f,Pattern::general);
  check(1,2304,129,129,0.f,Pattern::k_edges);
  check(1,2304,257,251,1.4f,Pattern::k_edges);
  check(1,2304,13,9,1.4f,Pattern::padded_nan);
  check(1,2304,13,9,1.4f,Pattern::saturated_tie);
  for (uint32_t m : {1u,4u,8u,64u}) {
    for (auto pattern : {Pattern::general,Pattern::saturated_tie,Pattern::padded_nan,
                         Pattern::valid_nan,Pattern::negative_infinity})
      check_case(ctx,cfg,m,160,37,31,1.4f,pattern,GgufType::BF16);
    check_case(ctx,cfg,m,2304,41,37,0.f,Pattern::general,GgufType::BF16);
    check_case(ctx,cfg,m,64,13,9,0.f,Pattern::valid_nan,GgufType::BF16);
    check_case(ctx,cfg,m,64,13,9,0.f,Pattern::negative_infinity,GgufType::BF16);
    check_case(ctx,cfg,m,64,13,0,1.4f,Pattern::general,GgufType::BF16);
  }
  std::cout<<"PASS fused head: exact logits, CPU reference, softcap ties, visible vocabulary, invalids and tails; max GRFs="
           <<registers<<", zero spills/fills\n";
  return true;
}
}
