// How precise hc_down_prefill_long is, and where its rounding comes from, against the exact result in double.
//   precision TOKENS [--dump DIR [--every N]] [KERNEL.bin ...]
// First table (CPU): the errors of the row sums, before SiLU, of the short kernel's order, of this kernel's order and of this
// kernel's order with one source of error changed at a time. Second table (GPU): the errors of the outputs of each given build
// of hc_down_prefill_long, and how many output values differ from the first one's.
// --dump writes the inputs and the shipped arithmetic's sums to DIR, for bits.cpp; --every N dumps the order that starts the
// rank sums anew every N chunks instead of 4.
// Build with the flags of ze_studio and link it against the same libraries.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include "studio/dpas.hpp"
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <random>
#include <stdfloat>
#include <string>
#include <thread>
#include <cstring>
#include <vector>
using zero::Dpas;

constexpr uint32_t kRows=260, kCols=8192, kBlocks=256;

struct Data {
  uint32_t m;
  std::vector<float> x, w, norms;
  std::vector<int8_t> q;
  std::vector<std::float16_t> s;
};

struct Mode {
  const char* name;
  int norm;        // 0: in every input (shipped). 1: power of two in the input, the rest in the block scale. 2: the rest at the partial flush.
  bool lo_exact;   // the rounding error of an input not rounded to FP16
  bool sum_exact;  // a block's dot product rounded once
  uint32_t every;  // chunks a partial sum
  uint32_t gates=0; // chunks a partial gate sum, 0: never restarted
};

static float to_hf(float v) { return static_cast<float>(static_cast<std::float16_t>(v)); }

// One token: the FP16 value and FP16 rounding error of every channel.
struct Split { std::vector<float> hi, lo; float mant[4]; };

static Split split(const Data& d,uint32_t t,const Mode& mode) {
  Split o{std::vector<float>(kCols),std::vector<float>(kCols),{}};
  for (uint32_t st=0;st<4;++st) {
    const float n=d.norms[t*4+st];
    float k=n*32.f;
    o.mant[st]=1.f;
    if (mode.norm) {
      const float p=std::ldexp(1.f,std::ilogb(n));
      o.mant[st]=n/p;
      k=p*32.f;
    }
    for (uint32_t c=st*2048;c<(st+1)*2048;++c) {
      const float product=d.x[size_t(t)*kCols+c]*d.w[c];
      const float a=product*k;
      o.hi[c]=to_hf(a);
      const float rest=a-o.hi[c];
      o.lo[c]=mode.lo_exact?rest:to_hf(rest);
    }
  }
  return o;
}

static float block_dot(const Data& d,const Split& a,uint32_t row,uint32_t block,bool exact) {
  const int8_t* q=&d.q[size_t(row)*kCols+block*32];
  const uint32_t first=block*32;
  if (exact) {
    double total=0;
    for (uint32_t i=0;i<32;++i) total+=double(q[i])*(double(a.hi[first+i])+double(a.lo[first+i]));
    return float(total);
  }
  float sum=0.f;
  // The errors first, then the values: channels 0-7 and 16-23 of the block, then 8-15 and 24-31.
  for (const auto* part:{&a.lo,&a.hi})
    for (uint32_t half=0;half<2;++half) {
      float x[16], w[16];
      for (uint32_t j=0;j<8;++j)
        for (uint32_t side=0;side<2;++side) {
          const uint32_t c=side*16+half*8+j;
          x[2*j+side]=(*part)[first+c];
          w[2*j+side]=float(q[c]);
        }
      sum=Dpas::add16(sum,x,w);
    }
  return sum;
}

static float long_row(const Data& d,const Split& a,uint32_t row,const Mode& mode) {
  const std::float16_t* s=&d.s[size_t(row)*kBlocks];
  if (row<256) {
    float total=0.f, partial=0.f;
    for (uint32_t c=0;c<32;++c) {
      const uint32_t st=c/8;
      for (uint32_t b=0;b<8;++b) {
        float scale=float(s[c*8+b]);
        if (mode.norm==1) scale*=a.mant[st];
        partial=std::fma(block_dot(d,a,row,c*8+b,mode.sum_exact),scale,partial);
      }
      if ((c+1)%mode.every) continue;
      if (mode.norm==2) total=std::fma(partial,a.mant[st],total);
      else total=c+1==mode.every?partial:partial+total;
      partial=0.f;
    }
    return total*0.0078125f;
  }
  float g[8]={}, kept[8]={};
  for (uint32_t c=0;c<32;++c)
    for (uint32_t b=0;b<8;++b) {
      float scale=float(s[c*8+b]);
      if (mode.norm) scale*=a.mant[c/8];
      g[b]=std::fma(block_dot(d,a,row,c*8+b,mode.sum_exact),scale,g[b]);
      if (mode.gates && (c+1)%mode.gates==0) { kept[b]+=g[b]; g[b]=0.f; }
    }
  if (mode.gates) for (uint32_t b=0;b<8;++b) g[b]=kept[b];
  return (((g[0]+g[4])+(g[2]+g[6]))+((g[1]+g[5])+(g[3]+g[7])))*0.0078125f;
}

// hc_down_prefill, the short kernel, as studio/hc_down_prefill/reference/reference.cpp orders it.
static float short_row(const Data& d,uint32_t t,uint32_t row) {
  const std::float16_t* s=&d.s[size_t(row)*kBlocks];
  const int8_t* q=&d.q[size_t(row)*kCols];
  float total=0.f;
  for (uint32_t st=0;st<4;++st) {
    float sum=0.f;
    for (uint32_t part=0;part<16;++part) {
      float v[8];
      for (uint32_t lane=0;lane<8;++lane) {
        const uint32_t first=st*2048+part*128+lane*16;
        float lane_total=0.f;
        for (uint32_t chunk=0;chunk<4;++chunk) {
          float w4[4], a4[4];
          for (uint32_t i=0;i<4;++i) {
            const uint32_t c=first+chunk*4+i;
            w4[i]=float(q[c]);
            a4[i]=d.x[size_t(t)*kCols+c]*d.w[c];
          }
          float dot=a4[3]*w4[3];
          dot=std::fma(a4[2],w4[2],dot);
          dot=std::fma(a4[1],w4[1],dot);
          dot=std::fma(a4[0],w4[0],dot);
          lane_total=chunk?lane_total+dot:dot;
        }
        v[lane]=lane_total*float(s[first/32]);
      }
      float h[4];
      for (uint32_t i=0;i<4;++i) h[i]=v[i]+v[i+4];
      sum+=(h[0]+h[2])+(h[1]+h[3]);
    }
    total=std::fma(sum,d.norms[t*4+st],total);
  }
  return total*0.25f;
}

static double exact_row(const Data& d,uint32_t t,uint32_t row) {
  double total=0;
  for (uint32_t st=0;st<4;++st) {
    double sum=0;
    for (uint32_t b=st*64;b<(st+1)*64;++b) {
      double block=0;
      for (uint32_t c=b*32;c<(b+1)*32;++c) block+=double(d.q[size_t(row)*kCols+c])*(double(d.x[size_t(t)*kCols+c])*double(d.w[c]));
      sum+=block*double(float(d.s[size_t(row)*kBlocks+b]));
    }
    total+=sum*double(d.norms[t*4+st]);
  }
  return total*0.25;
}

static Data make(uint32_t m,uint32_t seed) {
  Data d{m,std::vector<float>(size_t(m)*kCols),std::vector<float>(kCols),std::vector<float>(size_t(m)*4),
         std::vector<int8_t>(size_t(264)*kCols),std::vector<std::float16_t>(264*kBlocks)};
  std::mt19937 rng(seed);
  std::normal_distribution<float> noise(0.f,1.f);
  std::uniform_real_distribution<float> scale(5e-4f,2e-3f), size(-7.f,5.f);
  for (auto& v:d.w) v=std::exp(0.3f*noise(rng));
  for (auto& v:d.q) v=int8_t(std::clamp(std::lround(40.f*noise(rng)),-127l,127l));
  for (auto& v:d.s) v=std::float16_t(scale(rng));
  for (uint32_t t=0;t<m;++t)
    for (uint32_t st=0;st<4;++st) {
      const float k=std::exp2(size(rng));
      float* v=&d.x[size_t(t)*kCols+st*2048];
      double squares=0;
      for (uint32_t i=0;i<2048;++i) {
        v[i]=noise(rng)*k*(i%509==7?40.f:1.f);
        squares+=double(v[i])*v[i];
      }
      d.norms[t*4+st]=float(1/std::sqrt(squares/2048+1e-6));
    }
  return d;
}

static void write(const std::string& file,const void* p,size_t bytes) {
  FILE* f=std::fopen(file.c_str(),"wb");
  if (!f || std::fwrite(p,1,bytes,f)!=bytes) { std::fprintf(stderr,"cannot write %s\n",file.c_str()); std::exit(1); }
  std::fclose(f);
}

static void report(const char* name,const std::vector<float>& got,const std::vector<double>& want,uint32_t m,const std::string& note={}) {
  double e[2]={}, z[2]={}, worst[2]={};
  for (size_t i=0;i<want.size();++i) {
    const int gate=i%kRows>=256;
    const double miss=std::fabs(got[i]-want[i]);
    e[gate]+=miss*miss;
    z[gate]+=want[i]*want[i];
    worst[gate]=std::max(worst[gate],miss);
  }
  const double n[2]={double(m)*256,double(m)*4};
  std::printf("%-52s rank %.2e (worst %.1e)   gate %.2e (worst %.1e)%s\n",name,std::sqrt(e[0]/z[0]),worst[0]/std::sqrt(z[0]/n[0]),
      std::sqrt(e[1]/z[1]),worst[1]/std::sqrt(z[1]/n[1]),note.c_str());
}

// The outputs of one build of the kernel on the same inputs.
static std::vector<float> run(zero::ZeContext& c,const std::string& file,const Data& d) {
  using namespace zero;
  auto module=test_value(ZeModule::load(c,file));
  auto kernel=test_value(module.kernel("hc_down_prefill_long"));
  const auto put=[&](const void* p,size_t bytes) {
    auto b=test_value(ZeBuffer::create(c,bytes,ZeMemory::device));
    test_ok(c.copy(b.data<char>(),p,bytes));
    return b;
  };
  const auto x=put(d.x.data(),d.x.size()*4), w=put(d.w.data(),d.w.size()*4), norms=put(d.norms.data(),d.norms.size()*4),
             q=put(d.q.data(),d.q.size()), s=put(d.s.data(),d.s.size()*2);
  std::vector<float> got(size_t(d.m)*kRows,7.f);
  const auto y=put(got.data(),got.size()*4);
  auto batch=test_value(ZeBatch::create(c,1));
  test_ok(batch.add("down",kernel,{1,(d.m+31)/32,1},{256,1,1},{x,norms,q,s,y,ZeArg::u32(d.m),y,ZeArg::u32(0),w}));
  test_ok(batch.prepare());
  test_ok(batch.run());
  test_ok(c.copy(got.data(),y.data<char>(),got.size()*4));
  return got;
}

int main(int argc,char** argv) {
  const uint32_t m=argc>1?uint32_t(std::atoi(argv[1])):64u;
  std::string dump;
  uint32_t dumped=4;
  std::vector<std::string> kernels;
  for (int i=2;i<argc;++i)
    if (std::string(argv[i])=="--dump" && i+1<argc) dump=argv[++i];
    else if (std::string(argv[i])=="--every" && i+1<argc) dumped=uint32_t(std::atoi(argv[++i]));
    else kernels.push_back(argv[i]);
  const Data d=make(m,7);
  std::vector<double> sums(size_t(m)*kRows);
  const uint32_t threads=std::min(8u,m);
  const auto each=[&](auto&& f) {
    std::vector<std::thread> pool;
    for (uint32_t n=0;n<threads;++n) pool.emplace_back([&,n] { for (uint32_t t=n;t<m;t+=threads) f(t); });
    for (auto& t:pool) t.join();
  };
  each([&](uint32_t t) { for (uint32_t r=0;r<kRows;++r) sums[size_t(t)*kRows+r]=exact_row(d,t,r); });

  std::printf("%u tokens, rms error of the sums on the CPU:\n",m);
  std::vector<float> got(sums.size());
  each([&](uint32_t t) { for (uint32_t r=0;r<kRows;++r) got[size_t(t)*kRows+r]=short_row(d,t,r); });
  report("hc_down_prefill (short)",got,sums,m);
  const Mode modes[]={
      {"long, as shipped",0,false,false,4},
      {"long, a: norm's mantissa in the block scale",1,false,false,4},
      {"long, b: norm's mantissa at the partial flush",2,false,false,4},
      {"long, partial sums every 2 chunks",0,false,false,2},
      {"long, b + every 2 chunks",2,false,false,2},
      {"long, input's rounding error not rounded",0,true,false,4},
      {"long, block dot rounded once",0,false,true,4},
      {"long, b + error not rounded",2,true,false,4},
      {"long, b + block dot rounded once",2,false,true,4},
      {"long, partial sums every chunk",0,false,false,1},
      {"long, b + every 2 + gates restart at 8 chunks",2,false,false,2,8},
      {"long, b + every 2 + gates restart at 16 chunks",2,false,false,2,16},
      {"long, b + every 2, gates 8 + error not rounded",2,true,false,2,8},
      {"long, b + every 2, gates 8 + dot rounded once",2,false,true,2,8},
      {"floor: b + every 1, gates 8 + both exact",2,true,true,1,8},
  };
  for (const Mode& mode:modes) {
    each([&](uint32_t t) {
      const Split a=split(d,t,mode);
      for (uint32_t r=0;r<kRows;++r) got[size_t(t)*kRows+r]=long_row(d,a,r,mode);
    });
    report(mode.name,got,sums,m);
    if (!dump.empty() && mode.norm==0 && !mode.lo_exact && !mode.sum_exact && mode.every==dumped) {
      write(dump+"/x.bin",d.x.data(),d.x.size()*4);
      write(dump+"/w.bin",d.w.data(),d.w.size()*4);
      write(dump+"/norms.bin",d.norms.data(),d.norms.size()*4);
      write(dump+"/q.bin",d.q.data(),d.q.size());
      write(dump+"/s.bin",d.s.data(),d.s.size()*2);
      write(dump+"/want.bin",got.data(),got.size()*4);
    }
  }
  if (kernels.empty()) return 0;

  // The kernels apply SiLU to the rank rows.
  std::vector<double> outputs=sums;
  for (size_t i=0;i<outputs.size();++i) if (i%kRows<256) outputs[i]/=1+std::exp(-outputs[i]);
  auto context=zero::test_value(zero::ZeContext::create());
  std::printf("rms error of the outputs on the GPU:\n");
  std::vector<float> first;
  for (const auto& file:kernels) {
    const auto y=run(*context,file,d);
    if (first.empty()) first=y;
    size_t differ=0;
    for (size_t i=0;i<y.size();++i) differ+=std::memcmp(&y[i],&first[i],4)!=0;
    report(file.c_str(),y,outputs,m,"   differ from the first: "+std::to_string(differ));
  }
}
