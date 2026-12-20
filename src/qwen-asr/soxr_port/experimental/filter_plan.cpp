// Derived from libsoxr filter.c and soxr.c, revision 88eeb1a20a1854b47af268e972b2a8122110a924.
// Copyright (c) 2007-2016 robs@users.sourceforge.net. License: LGPL 2.1 or later.
// See src/qwen-asr/soxr_port for the upstream license and notices.
#include "qwen-asr/resample_filter_plan.hpp"
#include "qwen-asr/resample_poly_plan.hpp"
#include <algorithm>
#include <cmath>
#include <numbers>
#include <vector>
extern "C" double _soxr_bessel_I_0(double);
namespace zero::asr {
namespace {
double inverse_response(double drop,double a) {
  double x=((2.0517e-07*a-1.1303e-04)*a+.023154)*a+.55924;
  const double exponent=std::log(.5)/std::log(std::sin(x*.5));
  drop=std::exp(drop*(std::numbers::ln10*.05));
  const double s=drop>.5?1-drop:drop;
  x=std::asin(std::pow(s,1/exponent))/x;
  return drop>.5?x:1-x;
}
double beta_for(double att,double bandwidth) {
  constexpr double c[][4]={
    {-6.784957e-10,1.02856e-05,0.1087556,-0.8988365+.001},
    {-6.897885e-10,1.027433e-05,0.10876,-0.8994658+.002},
    {-1.000683e-09,1.030092e-05,0.1087677,-0.9007898+.003},
    {-3.654474e-10,1.040631e-05,0.1087085,-0.8977766+.006},
    {8.106988e-09,6.983091e-06,0.1091387,-0.9172048+.015},
    {9.519571e-09,7.272678e-06,0.1090068,-0.9140768+.025},
    {-5.626821e-09,1.342186e-05,0.1083999,-0.9065452+.05},
    {-9.965946e-08,5.073548e-05,0.1040967,-0.7672778+.085},
    {1.604808e-07,-5.856462e-05,0.1185998,-1.34824+.1},
    {-1.511964e-07,6.363034e-05,0.1064627,-0.9876665+.18},
  };
  const double realm=std::log(bandwidth/.0005)/std::log(2.);
  const auto* c0=c[std::clamp(static_cast<int>(realm),0,9)];
  const auto* c1=c[std::clamp(1+static_cast<int>(realm),0,9)];
  const double b0=((c0[0]*att+c0[1])*att+c0[2])*att+c0[3];
  const double b1=((c1[0]*att+c1[1])*att+c1[2])*att+c1[3];
  return b0+(b1-b0)*(realm-static_cast<int>(realm));
}
}
Result<ResampleFilterPlan> resample_filter_plan(uint32_t rate) {
  if(rate!=44100 && rate!=48000) return failure("fixed-rate filter planner probe supports only 44.1/48 kHz",ErrorCode::unsupported);
  const double db2=std::log10(2.)*20;
  const double Fp0=1-.05/(1-inverse_response(-3.,20*db2));
  double att=21*db2;
  if(rate==44100)att+=db2;
  const double Fn=rate==44100?441./160.:3.;
  const double Fp=Fp0/Fn,Fs=1/Fn;
  double tr_bw=.5*(Fs-Fp); tr_bw=std::min(tr_bw,.5*Fs);
  const double Fc=Fs-tr_bw;
  const double beta=beta_for(att,tr_bw*.5/Fc);
  const double adjusted=((.0007528358-1.577737e-05*beta)*beta+.6248022)*beta+.06186902;
  int taps=static_cast<int>(std::ceil(adjusted/tr_bw+1));
  taps=(taps+2)/4*4+1;
  if(taps<=0 || taps>2048)return failure("filter dimensions invalid",ErrorCode::validation);
  ResampleFilterPlan result{};result.taps=static_cast<uint32_t>(taps);result.preload=result.taps/2;
  const int m=taps-1,offset=2048-taps+1;
  const double mult=1/_soxr_bessel_I_0(beta),mult1=1/(.5*m+.5);
  for(int i=0;i<=m/2;++i) {
    const double z=i-.5*m,x=z*std::numbers::pi,y=z*mult1;
    double h=x!=0?std::sin(Fc*x)/x:Fc;
    h*=_soxr_bessel_I_0(beta*std::sqrt(1-y*y))*mult;
    result.time[static_cast<size_t>((i+offset)&2047)]=float(h/2048.);
    if(m-i!=i) result.time[static_cast<size_t>((m-i+offset)&2047)]=float(h/2048.);
  }
  return result;
}
Result<ResamplePolyPlan> resample_poly_plan_44100() {
  const double db2=std::log10(2.)*20;
  const double Fp0=1-.05/(1-inverse_response(-3.,20*db2));
  double att=21*db2; att+=db2;
  const double Fn1=441./160.;
  const double Fp1=Fp0/Fn1,Fs1=1/Fn1;
  const double Fs=2-(Fp1+(Fs1-Fp1)*.7);
  const double Fp=Fs-(Fs-Fp1)/(1-inverse_response(double(-.01f),att));
  const int phases=160;
  double tr_bw=.5*(Fs-Fp); tr_bw/=phases;
  const double stop=Fs/phases;
  tr_bw=std::min(tr_bw,.5*stop);
  const double Fc=stop-tr_bw;
  const double beta=beta_for(att,tr_bw*.5/Fc);
  const double adjusted=((.0007528358-1.577737e-05*beta)*beta+.6248022)*beta+.06186902;
  int estimated=static_cast<int>(std::ceil(adjusted/tr_bw+1));
  estimated=estimated/phases*phases+phases-1;
  int taps=estimated/phases+1; taps+=taps&1;
  if(taps!=12)return failure("unexpected 44.1 kHz polyphase dimensions",ErrorCode::validation);
  const int count=taps*phases-1,m=count-1;
  const double mult=double(phases)/_soxr_bessel_I_0(beta),mult1=1/(.5*m+.75);
  std::vector<double> h(static_cast<size_t>(count));
  for(int i=0;i<=m/2;++i) {
    const double z=i-.5*m,x=z*std::numbers::pi,y=z*mult1;
    double v=x!=0?std::sin(Fc*x)/x:Fc;
    v*=_soxr_bessel_I_0(beta*std::sqrt(1-y*y))*mult;
    h[static_cast<size_t>(i)]=v;
    if(m-i!=i)h[static_cast<size_t>(m-i)]=v;
  }
  ResamplePolyPlan result{};result.taps=static_cast<uint32_t>(taps);result.phases=phases;result.preload=(result.taps-1)/2;
  double previous=h[0];
  for(int i=taps-1;i>=0;--i) for(int j=phases-1;j>=0;--j) {
    const double value=previous;const int pos=i*phases+j-1;
    previous=pos>0?h[static_cast<size_t>(pos-1)]:0;
    result.coefficients[static_cast<size_t>(j*taps+(taps-1-i))]=float(value);
  }
  return result;
}

}
