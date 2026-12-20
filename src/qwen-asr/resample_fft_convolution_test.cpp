#include "core/test_support.hpp"
#include "ze/batch.hpp"
#include "ze/module.hpp"
#include <algorithm>
#include <cstdio>
#include <fstream>
namespace {
using namespace zero;
std::vector<uint32_t> read(const std::string& path) {
  std::ifstream file(path,std::ios::binary|std::ios::ate); test_require(bool(file),"open FFT fixture");
  auto n=file.tellg(); test_require(n>0 && n%4==0,"FFT fixture length");
  std::vector<uint32_t> v(static_cast<size_t>(n)/4); file.seekg(0);
  file.read(reinterpret_cast<char*>(v.data()),n); test_require(bool(file),"read FFT fixture"); return v;
}
void check(ZeContext& ctx,const ZeKernel& f,const ZeKernel& g,const ZeKernel& l,const ZeKernel& z, const ZeKernel& mul, const ZeKernel& pre, const ZeKernel& b2, const ZeKernel& b4, const std::string& dir) {
  auto input=read(dir+"/fft_input.bin"), expected=read(dir+"/fft_inverse.bin");
  constexpr size_t width=2048; test_require(input.size()==expected.size() && input.size()%width==0,"FFT fixture shape");
  const size_t blocks=input.size()/width; test_require(blocks>1 && blocks<=UINT32_MAX/516,"FFT block count");
  auto t2=read(dir+"/radf4_pass2_twiddle.bin"),t3=read(dir+"/radf4_pass3_twiddle.bin");
  auto t4=read(dir+"/radf4_pass4_twiddle.bin"),t5=read(dir+"/radf2_last_twiddle.bin"),tc=read(dir+"/pffft_finalize_coeff.bin");
  test_require(t2.size()==(blocks+1)*512 && t3.size()==t2.size() && t4.size()==t2.size() && t5.size()==t2.size() && tc.size()==(blocks+1)*1536,"forward FFT coefficient shapes");
  t2.resize(blocks*512);t3.resize(blocks*512);t4.resize(blocks*512);t5.resize(blocks*512);tc.resize(blocks*1536);
  auto u1=read(dir+"/radb_pass1_twiddle.bin"),u2=read(dir+"/radb_pass2_twiddle.bin"),u3=read(dir+"/radb_pass3_twiddle.bin");
  auto u4=read(dir+"/radb_pass4_twiddle.bin"),u5=read(dir+"/radb_pass5_twiddle.bin"),filter=read(dir+"/fft_filter.bin");
  auto inv_coeff=read(dir+"/pffft_preprocess_coeff.bin");
  test_require(u1.size()==blocks*512 && u2.size()==u1.size() && u3.size()==u1.size() && u4.size()==u1.size() && u5.size()==u1.size() && filter.size()==2048,"inverse FFT coefficient shapes");
  test_require(inv_coeff.size()==blocks*1536 && std::equal(tc.begin(),tc.begin()+1536,inv_coeff.begin()),"forward/inverse shared coefficients");
  for (const auto* v : {&u1,&u2,&u3,&u4,&u5}) for (size_t block=1;block<blocks;++block)
    test_require(std::equal(v->begin(),v->begin()+512,v->begin()+static_cast<std::ptrdiff_t>(block*512)),"inverse twiddles shared across blocks");
  for (const auto* v : {&t2,&t3,&t4,&t5}) for (size_t block=1;block<blocks;++block)
    test_require(std::equal(v->begin(),v->begin()+512,v->begin()+static_cast<std::ptrdiff_t>(block*512)),"shared butterfly twiddles");
  for (size_t block=1;block<blocks;++block)
    test_require(std::equal(tc.begin(),tc.begin()+1536,tc.begin()+static_cast<std::ptrdiff_t>(block*1536)),"shared finalization coefficients");
  auto upload=[&](const std::vector<uint32_t>& v,size_t n) {auto b=test_value(ZeBuffer::create(ctx,n*4,ZeMemory::device_unfilled));test_ok(ctx.copy(b.mapped(),v.data(),n*4));return b;};
  auto c2=upload(t2,t2.size()),c3=upload(t3,t3.size()),c4=upload(t4,t4.size()),c5=upload(t5,t5.size()),cf=upload(tc,1536);
  auto d1=upload(u1,u1.size()),d2=upload(u2,u2.size()),d3=upload(u3,u3.size()),d4=upload(u4,u4.size()),d5=upload(u5,u5.size()),df=upload(filter,filter.size());
  auto a=test_value(ZeBuffer::create(ctx,(input.size()+32)*4,ZeMemory::device_unfilled));
  auto b=test_value(ZeBuffer::create(ctx,(input.size()+32)*4,ZeMemory::device_unfilled));
  auto batch=test_value(ZeBatch::create(ctx,13));
  auto groups=[&](size_t n){return static_cast<uint32_t>(1+(blocks*n-1)/64);}; const auto n=static_cast<uint32_t>(blocks);
  test_ok(batch.add("radf4_first",f,{groups(512),1,1},{64,1,1},{a,b,ZeArg::u32(n)}));
  test_ok(batch.add("radf4_2",g,{groups(384),1,1},{64,1,1},{b,c2,a,ZeArg::u32(n),ZeArg::u32(2)}));
  test_ok(batch.add("radf4_3",g,{groups(288),1,1},{64,1,1},{a,c3,b,ZeArg::u32(n),ZeArg::u32(3)}));
  test_ok(batch.add("radf4_4",g,{groups(264),1,1},{64,1,1},{b,c4,a,ZeArg::u32(n),ZeArg::u32(4)}));
  test_ok(batch.add("radf2",l,{groups(516),1,1},{64,1,1},{a,c5,b,ZeArg::u32(n)}));
  test_ok(batch.add("finalize",z,{groups(256),1,1},{64,1,1},{b,cf,a,ZeArg::u32(n)}));
  test_ok(batch.add("spectrum",mul,{groups(1024),1,1},{64,1,1},{a,df,b,ZeArg::u32(n)}));
  test_ok(batch.add("preprocess",pre,{groups(256),1,1},{64,1,1},{b,cf,a,ZeArg::u32(n)}));
  test_ok(batch.add("radb2",b2,{groups(516),1,1},{64,1,1},{a,d1,b,ZeArg::u32(n)}));
  test_ok(batch.add("radb4_2",b4,{groups(264),1,1},{64,1,1},{b,d2,a,ZeArg::u32(n),ZeArg::u32(2)}));
  test_ok(batch.add("radb4_3",b4,{groups(288),1,1},{64,1,1},{a,d3,b,ZeArg::u32(n),ZeArg::u32(3)}));
  test_ok(batch.add("radb4_4",b4,{groups(384),1,1},{64,1,1},{b,d4,a,ZeArg::u32(n),ZeArg::u32(4)}));
  test_ok(batch.add("radb4_5",b4,{groups(512),1,1},{64,1,1},{a,d5,b,ZeArg::u32(n),ZeArg::u32(5)})); test_ok(batch.prepare());
  std::vector<uint32_t> poison(input.size()+32,0x7fa12345), result(poison.size());
  for(int replay=0;replay<2;++replay) {
    if(replay) {std::swap_ranges(input.begin(),input.begin()+static_cast<std::ptrdiff_t>(width),input.begin()+static_cast<std::ptrdiff_t>(width));std::swap_ranges(expected.begin(),expected.begin()+static_cast<std::ptrdiff_t>(width),expected.begin()+static_cast<std::ptrdiff_t>(width));}
    test_ok(ctx.copy(a.mapped(),poison.data(),a.size())); test_ok(ctx.copy(b.mapped(),poison.data(),b.size()));
    test_ok(ctx.copy(a.mapped(),input.data(),input.size()*4)); test_ok(batch.run()); test_ok(ctx.copy(result.data(),b.mapped(),b.size()));
    size_t bad=0;for(size_t i=0;i<expected.size();++i)bad+=result[i]!=expected[i];
    std::fprintf(stderr,"%s convolution replay=%d bit_differences=%zu/%zu\n",dir.c_str(),replay,bad,expected.size());
    test_require(bad==0,"FFT convolution matches CPU exactly");
    test_require(std::equal(result.begin()+static_cast<std::ptrdiff_t>(expected.size()),result.end(),poison.begin()+static_cast<std::ptrdiff_t>(expected.size())),"convolution output guard unchanged");
    test_ok(ctx.copy(result.data(),a.mapped(),a.size()));
    test_require(std::equal(result.begin()+static_cast<std::ptrdiff_t>(expected.size()),result.end(),poison.begin()+static_cast<std::ptrdiff_t>(expected.size())),"convolution scratch guard unchanged");
  }
}
}
int main(int argc,char** argv) {
  using namespace zero; test_require(argc==11,"usage: fft_convolution_test F G L FINAL MUL PRE B2 B4 FIXTURE_44100 FIXTURE_48000");
  auto ctx=test_value(ZeContext::create(false)); auto fm=test_value(ZeModule::load(*ctx,argv[1])),gm=test_value(ZeModule::load(*ctx,argv[2]));
  auto lm=test_value(ZeModule::load(*ctx,argv[3])),zm=test_value(ZeModule::load(*ctx,argv[4]));
  auto mm=test_value(ZeModule::load(*ctx,argv[5])),pm=test_value(ZeModule::load(*ctx,argv[6]));
  auto bm=test_value(ZeModule::load(*ctx,argv[7])),cm=test_value(ZeModule::load(*ctx,argv[8]));
  auto f=test_value(fm.kernel("asr_resample_radf4_first")),g=test_value(gm.kernel("asr_resample_radf4_general"));
  auto l=test_value(lm.kernel("asr_resample_radf2_last")),z=test_value(zm.kernel("asr_resample_pffft_finalize"));
  auto mul=test_value(mm.kernel("asr_resample_spectrum")),pre=test_value(pm.kernel("asr_resample_pffft_preprocess"));
  auto b2=test_value(bm.kernel("asr_resample_radb2_first")),b4=test_value(cm.kernel("asr_resample_radb4_general"));
  for(const auto* k:{&f,&g,&l,&z,&mul,&pre,&b2,&b4})test_require(k->info().spill_bytes==0 && k->info().private_bytes==0,"FFT kernel spills");
  check(*ctx,f,g,l,z,mul,pre,b2,b4,argv[9]);check(*ctx,f,g,l,z,mul,pre,b2,b4,argv[10]);
}
