// What `dit_rows` computes on [m][w] rows, by mode (the kernel's header lists them).
#include "studio/image_reference.hpp"
#include <cmath>

namespace zero {
Result<std::vector<char>> studio_reference_dit_rows(const StudioCase& spec, const StudioBytes& inputs) {
  const ImageReference r(spec,inputs);
  ZERO_ASSIGN(m,r.u32(3));
  ZERO_ASSIGN(w,r.u32(4));
  ZERO_ASSIGN(mode,r.u32(5));
  ZERO_ASSIGN(offset,r.u32(6));
  // Mode 11 is y += p x with p taken as it is, in the studio variants only; it takes any w.
  if (!w || (w%8 && mode!=11) || mode>11) return failure("studio: dit_rows width or mode");
  const size_t count=size_t(m)*w;
  ZERO_ASSIGN(x,r.input<float>(0,count));
  const bool parametric=mode<2 || mode==4 || mode==5 || mode==8 || mode==9 || mode==11;
  std::vector<float> p;
  if (parametric) {
    ZERO_ASSIGN(values,r.input<float>(1,size_t(offset)+(mode==5 || mode==8?1:w)));
    p=std::move(values);
  }
  ZERO_ASSIGN(y,r.output<float>(2,count));
  for (size_t row=0;row<m;++row) {
    const size_t at=row*w;
    float mean=0, factor=1;
    if (mode<2 || mode==9) {
      if (mode==0) {
        for (size_t i=0;i<w;++i) mean+=x[at+i];
        mean/=float(w);
      }
      float sum=0;
      for (size_t i=0;i<w;++i) sum+=(x[at+i]-mean)*(x[at+i]-mean);
      factor=1.0f/std::sqrt(sum/float(w)+1e-6f);
    }
    for (size_t i=0;i<w;++i) {
      const float v=x[at+i];
      if (mode<2) y[at+i]=(v-mean)*factor*(1.0f+p[offset+i]);
      else if (mode==2) y[at+i]=v/(1.0f+std::exp(-v));
      else if (mode==3) y[at+i]=0.5f*v*(1.0f+std::tanh(0.79788456080286535588f*v*(1.0f+0.044715f*v*v)));
      else if (mode==4) y[at+i]+=std::tanh(p[offset+i])*v;
      else if (mode==5) y[at+i]+=p[offset]*v;
      else if (mode==6) y[at+i]=x[i*m+row];
      else if (mode==7) y[i*m+row]=v;
      else if (mode==9) y[at+i]=v*factor*p[offset+i];
      else if (mode==10) y[at+i]+=v;
      else if (mode==11) y[at+i]=std::fma(v,p[offset+i],y[at+i]);
      else {
        const size_t half=w/2, j=i%half;
        const float angle=1000.0f*p[offset]*std::exp(-9.210340371976184f*float(j)/float(half));
        y[at+i]=i<half?std::cos(angle):std::sin(angle);
      }
    }
  }
  return studio_bytes(y);
}
}
