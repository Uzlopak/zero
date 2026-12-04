#include "q2_head_gpu.hpp"
#include "q2_head_proxy.hpp"
#include "q2_head_select.hpp"
#include "q8_head_weights.hpp"
#include "q8_codec.hpp"
#include "model_head_capture.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <numeric>

namespace zero {
namespace {
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc<3) return failure("usage: q2_head_gpu_screen MODEL CAPTURE [CAPTURE ...]");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));ZERO_ASSIGN(head,q8_head_weights(file));
  const uint32_t kept=std::min(64u,head.visible);
  ZERO_ASSIGN(proxy,make_q2_head_proxy(head.raw,head.k,head.n));
  ZERO_ASSIGN(ctx,VkDeviceContext::create(false));
  ZERO_ASSIGN(payload,kernel_upload<uint32_t>(ctx,proxy.payload));
  ZERO_ASSIGN(scales,kernel_upload<uint32_t>(ctx,proxy.scales));
  ZERO_ASSIGN(input,kernel_buffer(ctx,head.k*4));
  ZERO_ASSIGN(params,kernel_upload<float>(ctx,std::array{head.softcap}));
  ZERO_ASSIGN(output,kernel_upload<float>(ctx,std::vector<float>(head.visible+16,1234.f)));
  ZERO_ASSIGN(packed,pack_q8_rows(head.raw));
  ZERO_ASSIGN(q8_payload,kernel_upload<uint32_t>(ctx,packed.payload));
  ZERO_ASSIGN(q8_scales,kernel_upload<uint32_t>(ctx,packed.scales));
  packed={};
  ZERO_ASSIGN(selected,kernel_buffer(ctx,64*8));
  ZERO_ASSIGN(exact,kernel_buffer(ctx,size_t(head.n)*4));
  ZERO_ASSIGN(partials,kernel_buffer(ctx,64*8));
  ZERO_ASSIGN(batch,KernelBatch::create(ctx));
  ZERO_CHECK(record_q2_head_scores(batch,{payload,scales,head.k,head.n},input,params,output,head.visible));
  ZERO_ASSIGN(scratch,record_q2_head_shortlist(ctx,batch,output,head.visible,selected));
  ZERO_CHECK(record_q8_head_rescore(batch,{&q8_payload,&q8_scales,head.k,head.n,GgufType::Q8_0},
      input,selected,params,exact,partials,head.visible));
  ZERO_CHECK(batch.prepare());
  for (const auto& m:batch.measurements()) {
    const auto& d=m.diagnostics;
    std::cerr<<"subgroup="<<d.subgroup_size<<" grf="<<d.registers<<" spills="<<d.spills
        <<" fills="<<d.fills<<" slm="<<d.slm_bytes<<'\n';
    if (d.subgroup_size!=16 || !d.register_spill_stats || d.registers>64 || d.spills || d.fills)
      return failure("Q2 score resource gate failed",ErrorCode::validation);
  }
  std::cout<<"case,full_winner,gpu_proxy_rank,hit16,hit32,hit64,rescore_winner,max_proxy_abs_error,max_rescore_abs_error,gpu_rescore_error\n"<<std::setprecision(12);
  std::vector<uint32_t> ids(head.visible);
  std::vector<float> decoded(head.k);
  for (int i=2;i<argc;++i) {
    ZERO_ASSIGN(c,read_head_capture(argv[i]));
    if (c.weight_identity!=head.identity || c.input.size()!=head.k || c.logits.size()!=head.n)
      return failure("Q2 GPU capture/checkpoint mismatch",ErrorCode::validation);
    std::cerr<<"case="<<i-2<<" capture="<<argv[i]<<'\n';
    std::ranges::copy(c.input,input.data<float>());
    std::fill_n(output.data<float>(),head.visible+16,1234.f);
    ZERO_CHECK(batch.run());
    ZERO_ASSIGN(reference,score_q2_head(proxy,c.input,head.visible,head.softcap));
    double error=0;
    for (uint32_t j=0;j<head.visible;++j) {
      const float got=output.data<float>()[j];
      if (!std::isfinite(got)) return failure("nonfinite GPU proxy score",ErrorCode::validation);
      error=std::max(error,std::abs(double(got)-reference[j]));
    }
    if (error>2e-5) return failure("GPU proxy differs from CPU dot",ErrorCode::validation);
    for (uint32_t j=head.visible;j<head.visible+16;++j)
      if (output.data<float>()[j]!=1234.f) return failure("GPU proxy wrote output guard",ErrorCode::validation);
    std::iota(ids.begin(),ids.end(),0);
    std::partial_sort(ids.begin(),ids.begin()+kept,ids.end(),[&](uint32_t a,uint32_t b) {
      return output.data<float>()[a]>output.data<float>()[b] ||
          (output.data<float>()[a]==output.data<float>()[b] && a<b);
    });
    for (uint32_t j=0;j<kept;++j)
      if (selected.data<uint32_t>()[2*j]!=ids[j]) return failure("GPU top64 differs from CPU ranking",ErrorCode::validation);
    const uint32_t winner=uint32_t(std::max_element(c.logits.begin(),c.logits.begin()+head.visible)-c.logits.begin());
    const auto found=std::find(ids.begin(),ids.begin()+kept,winner);
    const size_t rank=found==ids.begin()+kept?0:size_t(found-ids.begin())+1;
    uint32_t best_id=UINT32_MAX,gpu_best=UINT32_MAX;float best=-INFINITY,gpu_max=-INFINITY;
    double exact_error=0,gpu_error=0;
    for (uint32_t j=0;j<kept;++j) {
      const auto id=ids[j];const size_t bytes=size_t(head.k/32)*34;
      ZERO_CHECK(q8_decode_row(head.raw.subspan(size_t(id)*bytes,bytes),decoded));
      double sum=0;for (uint32_t v=0;v<head.k;++v) sum+=double(decoded[v])*c.input[v];
      const float y=float(head.softcap>0?head.softcap*std::tanh(sum/head.softcap):sum);
      exact_error=std::max(exact_error,std::abs(double(y)-c.logits[id]));
      const auto got=exact.data<float>()[id];
      if (!std::isfinite(got)) return failure("nonfinite GPU Q8 rescore",ErrorCode::validation);
      gpu_error=std::max(gpu_error,std::abs(double(got)-y));
      if (got>gpu_max || (got==gpu_max && id<gpu_best)) {gpu_max=got;gpu_best=id;}
      if (y>best || (y==best && id<best_id)) {best=y;best_id=id;}
    }
    if (exact_error>2e-5) return failure("Q8 selected-row bound failed",ErrorCode::validation);
    if (gpu_error>2e-5 || gpu_best!=best_id) return failure("GPU selected-row oracle gate failed",ErrorCode::validation);
    std::cout<<i-2<<','<<winner<<','<<rank<<','<<(rank && rank<=16)<<','<<(rank && rank<=32)
        <<','<<(rank!=0)<<','<<best_id<<','<<error<<','<<exact_error<<','<<gpu_error<<std::endl;
  }
  ZERO_CHECK(ctx.validation_status());
  if (!std::cout) return failure("writing GPU proxy screen failed",ErrorCode::io);
  return {};
}
}
}
int main(int argc,char** argv) {
  const auto status=zero::run(argc,argv);if (!status) {std::cerr<<status.error().message<<'\n';return 1;}
}
