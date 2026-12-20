// Derived from PFFFT pffft_new_setup and rffti1_ps in libsoxr revision
// 88eeb1a20a1854b47af268e972b2a8122110a924.
// Copyright (c) 2013 Julien Pommier; FFTPACK copyright (c) 2004 UCAR.
// See src/qwen-asr/soxr_port for the upstream notices.
#include "qwen-asr/resample_twiddle_plan.hpp"
#include <cmath>
#include <numbers>
namespace zero::asr {
ResampleTwiddlePlan resample_twiddle_plan_2048() {
  ResampleTwiddlePlan p{};
  for(int k=0;k<256;++k) {
    const int i=k/4,j=k%4;
    for(int m=0;m<3;++m) {
      const float angle=float(-2*std::numbers::pi*(m+1)*k/2048);
      p.finalization[size_t((2*(i*3+m))*4+j)]=std::cos(angle);
      p.finalization[size_t((2*(i*3+m)+1)*4+j)]=std::sin(angle);
    }
  }
  constexpr int factors[]{2,4,4,4,4};
  const float argh=float((2*std::numbers::pi)/512);
  int offset=0,l1=1;
  for(int k=0;k<4;++k) {
    const int ip=factors[k],l2=l1*ip,ido=512/l2;
    int ld=0;
    for(int j=1;j<ip;++j) {
      int i=offset,fi=0; ld+=l1; const float argld=float(ld)*argh;
      for(int ii=3;ii<=ido;ii+=2) {
        i+=2; ++fi; const float angle=float(fi)*argld;
        p.butterfly[size_t(i-2)]=std::cos(angle);
        p.butterfly[size_t(i-1)]=std::sin(angle);
      }
      offset+=ido;
    }
    l1=l2;
  }
  return p;
}
}
