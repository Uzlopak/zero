#include "speculation/verify.hpp"

namespace zero {
Status Qwen4ZeVerify::joint_ple(ZeBatch& batch,const std::string& p,const ZeBuffer& conv) {
  const uint32_t wide=c_.hidden*c_.hc_count;
  const auto u=ZeArg::u32;
  for(auto& s:segments_) {
    ZERO_ASSIGN(history,s.weights->cache(p+"ple_history"));
    const auto at=[&](const char* name){return ZeArg(*buffers_.at(name),size_t(s.first)*wide*4);};
    ZERO_CHECK(batch.add("ple_conv_m",kernels_.at("ple_conv_m").kernel,{wide/128,1,1},{128,1,1},
      {at("ple_normed"),at("ple_gated"),conv,*history,at("residual"),u(wide),u(c_.ple.conv_taps),u(c_.ple.ngram),u(s.count)},
      s.first+s.count==width));
    ZERO_CHECK(commit_->add("ple_accept",kernels_.at("ple_accept").kernel,{wide/128,1,1},{128,1,1},
      {at("ple_normed"),*history,s.commit,u(wide),u(c_.ple.conv_taps),u(c_.ple.ngram)},false));
  }
  return {};
}
Status Qwen4ZeVerify::joint_gdn(ZeBatch& batch,const std::string& p,const ZeBuffer& input,const ZeBuffer& mixed,
    const ZeBuffer& alpha,const ZeBuffer& deltas,const ZeBuffer& conv,const ZeBuffer& dt,const ZeBuffer& a) {
  const uint32_t state=c_.state_size,vh=c_.value_heads,kh=c_.key_heads,heads=2*kh+vh,channels=heads*state;
  const auto u=ZeArg::u32;
  // Each segment owns disjoint token rows and its own history and state.
  // Wait once for all convolution outputs, then once for all GDN outputs.
  const auto at=[](const Segment& s,const ZeBuffer& b,size_t row){return ZeArg(b,size_t(s.first)*row*4);};
  for(auto& s:segments_) {
    ZERO_ASSIGN(history,s.weights->cache(p+"history"));
    const auto x=at(s,input,channels);
    ZERO_CHECK(batch.add("conv",kernels_.at("conv").kernel,{heads,1,1},{128,1,1},
      {x,conv,at(s,mixed,channels),*history,s.step,u(heads),u(2*kh),u(2)},s.first+s.count==width));
    ZERO_CHECK(commit_->add("conv_commit",kernels_.at("conv_commit").kernel,{(channels+127)/128,1,1},{128,1,1},
      {x,*history,s.commit,u(channels)},false));
  }
  for(auto& s:segments_) {
    ZERO_ASSIGN(memory,s.weights->cache(p+"memory"));
    const auto y=at(s,mixed,channels),rates=at(s,alpha,vh),d=at(s,deltas,size_t(vh)*state);
    ZERO_CHECK(batch.add("gdn",kernels_.at("gdn").kernel,{state/16,vh,1},{128,1,1},
      {y,dt,a,at(s,*buffers_.at("delta"),c_.inner),*memory,rates,at(s,*buffers_.at("beta"),vh),d,s.step,
       u(vh),u(kh),u(2)},s.first+s.count==width));
    ZERO_CHECK(commit_->add("gdn_accept",kernels_.at("gdn_accept").kernel,{state/16,vh,1},{128,1,1},
      {y,dt,a,*memory,rates,d,s.commit,u(vh),u(kh)},false));
  }
  return {};
}
Status Qwen4ZeVerify::joint_taps(ZeBatch& batch,uint32_t layer) {
  for(const auto& s:segments_)if(s.taps) {
    ZERO_ASSIGN(input,view(*buffers_.at("mixed"),size_t(s.first)*c_.hidden*4,size_t(s.count)*c_.hidden*4));
    ZERO_CHECK(s.taps->record(batch,layer,*input,s.step,s.count));
  }
  return {};
}
}
