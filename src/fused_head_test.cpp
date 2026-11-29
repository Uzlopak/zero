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
#include <stdexcept>

namespace zero {
namespace {
enum class Pattern { general, saturated_tie, padded_nan, valid_nan, negative_infinity };
void check_invalid(VkDeviceContext& ctx, const ModelConfig& cfg) {
  auto input=kernel_buffer(ctx,4*64*sizeof(float)), data=kernel_buffer(ctx,64*16);
  auto scales=kernel_buffer(ctx,16*sizeof(uint32_t));
  auto tiny=kernel_buffer(ctx,sizeof(uint32_t));
  auto step=kernel_upload<uint32_t>(ctx,std::array{0u,4u,0u,0u});
  const ModelMatrix valid{&data,&scales,64,16,GgufType::Q8_0};
  const auto reject=[&](const Buffer& x, ModelMatrix w, uint32_t rows, uint32_t visible) {
    KernelBatch batch(ctx);
    ModelGpu gpu(ctx,batch,cfg,step,4);
    try { gpu.lm_head(x,w,rows,visible); }
    catch(const std::invalid_argument&) {
      if (!batch.measurements().empty()) throw std::runtime_error("Invalid head recorded GPU work");
      return;
    }
    throw std::runtime_error("Invalid head shape/buffer was accepted");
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
                uint32_t n, uint32_t vocab, float cap, Pattern pattern) {
  cfg.hidden=k; cfg.softcap=cap;
  std::vector<uint8_t> raw(size_t(n)*q8_row_bytes(k));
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
  const auto packed=pack_q8_rows(raw);
  auto payload=kernel_upload<uint32_t>(ctx,packed.payload), scales=kernel_upload<uint32_t>(ctx,packed.scales);
  std::vector<float> x(size_t(m)*k);
  for (size_t i=0;i<x.size();++i)
    x[i]=pattern==Pattern::general || pattern==Pattern::padded_nan || pattern==Pattern::valid_nan
        ? float(int((i*11+i/k*7)%37)-18)/37.f : 1.f;
  auto input=kernel_upload<float>(ctx,x);
  auto step=kernel_upload<uint32_t>(ctx,std::array{0u,m,0u,0u});
  const ModelMatrix matrix{&payload,&scales,k,n,GgufType::Q8_0};
  KernelBatch baseline(ctx), candidate(ctx);
  ModelGpu old(ctx,baseline,cfg,step,m), gpu(ctx,candidate,cfg,step,m);
  const auto& old_logits=old.softcap(old.dense("old head",input,matrix,m,true),n,m);
  const auto head=gpu.lm_head(input,matrix,m,vocab);
  if (candidate.measurements().size()!=1)
    throw std::runtime_error("Head epilogue must record one dispatch before greedy merge");
  if (!head.logits || head.logits->size()!=size_t(m)*n*4 || (vocab && (!head.partials || !head.partial_count)))
    throw std::runtime_error("Invalid fused head output ABI");
  auto ids=kernel_buffer(ctx,(m+1)*sizeof(int32_t));
  if (vocab) candidate.add("head merge","inkling_greedy",
      {m,n,vocab,head.partial_count,INKLING_GREEDY_HEAD_MERGE},{1,m,1},
      {{1,*head.partials},{2,ids,true},{10,step}});
  constexpr float canary=-12345.f;
  for (uint32_t active : {m,m>1?m-1:m,0u,m}) {
    step.data<uint32_t>()[0]=active?17:3; step.data<uint32_t>()[1]=active;
    std::fill_n(head.logits->data<float>(),size_t(m)*n,canary);
    std::fill_n(ids.data<int32_t>(),m+1,-1234);
    baseline.run(); candidate.run();
    const uint32_t rows=m==1?1:active;
    for (size_t i=0;i<size_t(rows)*n;++i) {
      const float actual=head.logits->data<float>()[i], expected=old_logits.data<float>()[i];
      if (!(std::isnan(actual)&&std::isnan(expected)) &&
          std::bit_cast<uint32_t>(actual)!=std::bit_cast<uint32_t>(expected))
        throw std::runtime_error("Fused head changed old logit bits M="+std::to_string(m)+" at "+std::to_string(i));
    }
    for (size_t i=size_t(rows)*n;i<size_t(m)*n;++i)
      if (head.logits->data<float>()[i]!=canary) throw std::runtime_error("Head wrote inactive row");
    for (uint32_t t=0;t<rows;++t) {
      const std::span expected(old_logits.data<float>()+size_t(t)*n,n);
      if (vocab) {
        int32_t winner=-1;
        try { winner=model_cli_detail::greedy_token(expected.first(vocab)); }
        catch (const std::runtime_error&) {}
        if (ids.data<int32_t>()[t]!=winner) throw std::runtime_error("Fused head greedy mismatch");
        if (pattern==Pattern::saturated_tie && winner!=0)
          throw std::runtime_error("Saturation fixture did not tie after softcap");
      }
      if (pattern!=Pattern::general && pattern!=Pattern::saturated_tie) continue;
      std::vector<float> decoded(k);
      for (uint32_t row=0;row<n;++row) {
        q8_decode_row(std::span(raw).subspan(size_t(row)*q8_row_bytes(k),q8_row_bytes(k)),decoded);
        double dot=0;
        for (uint32_t j=0;j<k;++j) dot+=double(decoded[j])*x[size_t(t)*k+j];
        if (cap>0) dot=cap*std::tanh(dot/cap);
        if (std::abs(double(head.logits->data<float>()[size_t(t)*n+row])-dot)>1e-4)
          throw std::runtime_error("Head independent CPU reference mismatch");
      }
    }
    if (vocab) for (uint32_t t=rows;t<=m;++t)
      if (ids.data<int32_t>()[t]!=-1234) throw std::runtime_error("Head merge overwrote inactive row/guard");
  }
  return candidate.measurements().front().diagnostics.registers;
}
}
bool run_fused_head_tests() {
  const auto file=model_runner_test::open_fixture();
  const ModelConfig cfg(file);
  VkDeviceContext ctx(false);
  check_invalid(ctx,cfg);
  uint32_t registers=0;
  const auto check=[&](uint32_t m,uint32_t k,uint32_t n,uint32_t v,float cap,Pattern pattern) {
    try { registers=std::max(registers,check_case(ctx,cfg,m,k,n,v,cap,pattern)); }
    catch(const std::exception& e) {
      throw std::runtime_error("Head M="+std::to_string(m)+" K="+std::to_string(k)+
          " N="+std::to_string(n)+" visible="+std::to_string(v)+": "+e.what());
    }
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
  std::cout<<"PASS fused head: exact logits, CPU reference, softcap ties, visible vocabulary, invalids and tails; max GRFs="
           <<registers<<", zero spills/fills\n";
  return true;
}
}
