#include "moe_reference.hpp"
#include "q4k_codec.hpp"
#include <algorithm>
#include <cmath>
#include <cstring>
#include <numeric>

namespace zero {
namespace {
constexpr uint32_t K=8;
void put(std::vector<float>& v,size_t off,uint32_t salt){BlockQ4K b{0x1419,0x1019,{},{}};for(auto&x:b.scales)x=1;for(uint32_t i=0;i<128;++i)b.qs[i]=uint8_t(salt*13u+i*7u);std::memcpy(reinterpret_cast<std::byte*>(v.data())+off,&b,sizeof b);}
void fill_q4(std::vector<float>& v,uint32_t e,uint32_t rows,uint32_t cols,uint32_t salt){size_t bytes=size_t(e)*rows*(cols/256)*sizeof(BlockQ4K);v.assign((bytes+3)/4,0);for(uint32_t x=0;x<e;++x)for(uint32_t r=0;r<rows;++r)for(uint32_t q=0;q<cols/256;++q)put(v,(size_t(x)*rows*(cols/256)+size_t(r)*(cols/256)+q)*sizeof(BlockQ4K),salt+x*17+r*3+q);}
float q4(const std::vector<float>&v,uint32_t e,uint32_t r,uint32_t c,uint32_t rows,uint32_t cols){BlockQ4K b{};size_t off=(size_t(e)*rows*(cols/256)+size_t(r)*(cols/256)+c/256)*sizeof(BlockQ4K);std::memcpy(&b,reinterpret_cast<const std::byte*>(v.data())+off,sizeof b);return decode_q4k(b,c&255u).value;}
}
MoEFixture make_fixture(uint32_t m,uint32_t kind){MoEFixture f;f.m=m;f.input.assign(size_t(m)*f.hidden,0);f.norm.assign(f.hidden,1);f.router.assign(size_t(f.experts)*f.hidden,0);
  for(uint32_t t=0;t<m;++t){if(kind==1)f.input[size_t(t)*f.hidden+3]=2.f;else if(kind==2)f.input[size_t(t)*f.hidden+t]=1.f;}
  const float scale=std::sqrt(float(f.hidden));
  for(uint32_t t=0;t<m;++t){for(uint32_t rank=0;rank<f.experts;++rank){uint32_t e=(t*29+rank*7+3)%f.experts;float logit=8.f-.03125f*float(rank);if(kind==1)logit=(e==7)?100.f:-100.f;if(kind==0)logit=0.f;uint32_t channel=kind==1?3:t;f.router[size_t(e)*f.hidden+channel]=logit*scale;}}
  fill_q4(f.gate_q4k,f.experts,f.intermediate,f.hidden,1);fill_q4(f.up_q4k,f.experts,f.intermediate,f.hidden,9);fill_q4(f.down_q4k,f.experts,f.hidden,f.intermediate,23);f.output.assign(f.input.size(),0);
  std::vector<float> logits(f.experts);for(uint32_t t=0;t<m;++t){float ss=0;for(uint32_t k=0;k<f.hidden;++k){float x=f.input[size_t(t)*f.hidden+k];ss+=x*x;}float inv=1/std::sqrt(ss/float(f.hidden)+1e-5f);for(uint32_t e=0;e<f.experts;++e){float z=0;for(uint32_t k=0;k<f.hidden;++k)z+=f.input[size_t(t)*f.hidden+k]*inv*f.norm[k]*f.router[size_t(e)*f.hidden+k];logits[e]=z;}std::vector<uint32_t> ids(f.experts);std::iota(ids.begin(),ids.end(),0);std::partial_sort(ids.begin(),ids.begin()+K,ids.end(),[&](uint32_t a,uint32_t b){return logits[a]>logits[b]||(logits[a]==logits[b]&&a<b);});for(uint32_t r=0;r<K;++r)f.routed_experts.push_back(ids[r]);}
  return f;
}
void moe_reference(const MoEFixture&f,std::vector<float>&out){out.assign(size_t(f.m)*f.hidden,0);std::vector<float> logits(f.experts),norm(f.hidden),prob(K),act(f.intermediate);std::vector<uint32_t>ids(f.experts);
  for(uint32_t t=0;t<f.m;++t){float ss=0;for(uint32_t k=0;k<f.hidden;++k){float x=f.input[size_t(t)*f.hidden+k];ss+=x*x;}float inv=1/std::sqrt(ss/float(f.hidden)+1e-5f);for(uint32_t k=0;k<f.hidden;++k)norm[k]=f.input[size_t(t)*f.hidden+k]*inv*f.norm[k];for(uint32_t e=0;e<f.experts;++e){logits[e]=0;for(uint32_t k=0;k<f.hidden;++k)logits[e]+=norm[k]*f.router[size_t(e)*f.hidden+k];}std::iota(ids.begin(),ids.end(),0);std::partial_sort(ids.begin(),ids.begin()+K,ids.end(),[&](uint32_t a,uint32_t b){return logits[a]>logits[b]||(logits[a]==logits[b]&&a<b);});float mx=*std::max_element(logits.begin(),logits.end()),den=0;for(uint32_t e=0;e<f.experts;++e)den+=std::exp(logits[e]-mx);for(uint32_t r=0;r<K;++r)prob[r]=std::exp(logits[ids[r]]-mx)/den;for(uint32_t r=0;r<K;++r){uint32_t e=ids[r];for(uint32_t j=0;j<f.intermediate;++j){float g=0,u=0;for(uint32_t k=0;k<f.hidden;++k){g+=q4(f.gate_q4k,e,j,k,f.intermediate,f.hidden)*norm[k];u+=q4(f.up_q4k,e,j,k,f.intermediate,f.hidden)*norm[k];}act[j]=g/(1+std::exp(-g))*u;}for(uint32_t k=0;k<f.hidden;++k){float d=0;for(uint32_t j=0;j<f.intermediate;++j)d+=q4(f.down_q4k,e,k,j,f.hidden,f.intermediate)*act[j];out[size_t(t)*f.hidden+k]+=prob[r]*d;}}}
}
Status copy_fixture_router(std::span<float> destination, const MoEFixture& fixture) {
  if (destination.size() != fixture.router.size()) return failure("router fixture size differs from its upload buffer");
  std::ranges::copy(fixture.router, destination.begin());
  return {};
}
float max_abs_error(const std::vector<float>& a, const std::vector<float>& b) {
  if (a.size() != b.size()) return INFINITY;
  float error = 0;
  for (size_t i = 0; i < a.size(); ++i) {
    if (!std::isfinite(a[i]) || !std::isfinite(b[i])) return INFINITY;
    error = std::max(error, std::fabs(a[i] - b[i]));
  }
  return error;
}
uint32_t distinct_experts(const MoEFixture&f){std::vector<bool>s(f.experts);uint32_t n=0;for(uint32_t e:f.routed_experts)if(e<f.experts&&!s[e])s[e]=true,n++;return n;}
}
