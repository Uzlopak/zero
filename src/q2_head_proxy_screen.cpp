#include "q2_head_proxy.hpp"
#include "model_head_capture.hpp"
#include "q8_head_weights.hpp"
#include "q8_codec.hpp"
#include <algorithm>
#include <cmath>
#include <iomanip>
#include <iostream>

namespace zero {
namespace {
[[nodiscard]] Status run(int argc,char** argv) {
  if (argc<3) return failure("usage: q2_head_proxy_screen MODEL CAPTURE [CAPTURE ...]");
  ZERO_ASSIGN(file,GgufFile::open(argv[1]));ZERO_ASSIGN(head,q8_head_weights(file));
  ZERO_ASSIGN(proxy,make_q2_head_proxy(head.raw,head.k,head.n));
  std::cerr<<"k="<<head.k<<" n="<<head.n<<" visible="<<head.visible
      <<" q8_bytes="<<head.raw.size()<<" proxy_bytes="<<(proxy.payload.size()+proxy.scales.size())*4
      <<" input_scope=caller_supplied_head_captures\n";
  std::cout<<"case,full_winner,proxy_rank,hit16,hit32,hit64,rescore_winner,max_rescore_abs_error\n"<<std::setprecision(12);
  std::vector<float> decoded(head.k);
  for (int i=2;i<argc;++i) {
    ZERO_ASSIGN(c,read_head_capture(argv[i]));
    if (c.weight_identity!=head.identity || c.input.size()!=head.k || c.logits.size()!=head.n)
      return failure("Q2 screen capture/checkpoint mismatch",ErrorCode::validation);
    std::cerr<<"case="<<i-2<<" capture="<<argv[i]<<" context="<<c.context_begin<<'\n';
    const uint32_t winner=uint32_t(std::max_element(c.logits.begin(),c.logits.begin()+head.visible)-c.logits.begin());
    ZERO_ASSIGN(ids,q2_head_candidates(proxy,c.input,head.visible,64,head.softcap));
    const auto found=std::find(ids.begin(),ids.end(),winner);
    const size_t rank=found==ids.end()?0:size_t(found-ids.begin())+1;
    double error=0;uint32_t rescored=UINT32_MAX;float best=-INFINITY;
    for (uint32_t id:ids) {
      const size_t bytes=size_t(head.k/32)*34;
      ZERO_CHECK(q8_decode_row(head.raw.subspan(size_t(id)*bytes,bytes),decoded));
      double sum=0;for (uint32_t j=0;j<head.k;++j) sum+=double(decoded[j])*c.input[j];
      const float score=float(head.softcap>0?head.softcap*std::tanh(sum/head.softcap):sum);
      error=std::max(error,std::abs(double(score)-c.logits[id]));
      if (score>best || (score==best && id<rescored)) {best=score;rescored=id;}
    }
    if (error>2e-5) return failure("selected Q8 rows failed independent FP64 screen",ErrorCode::validation);
    std::cout<<i-2<<','<<winner<<','<<rank<<','<<(rank && rank<=16)<<','<<(rank && rank<=32)
        <<','<<(rank!=0)<<','<<rescored<<','<<error<<'\n';
    std::cout.flush();
  }
  if (!std::cout) return failure("writing Q2 screen report failed",ErrorCode::io);
  return {};
}
}
}
int main(int argc,char** argv) {
  const auto result=zero::run(argc,argv);if (!result) {std::cerr<<result.error().message<<'\n';return 1;}
}
