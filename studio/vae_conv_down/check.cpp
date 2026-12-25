// check OLD_KERNELS NEW_STUDIO ROUNDS: the VAE encoder's halving convolution. Old: vae_prep, vae_conv at full size, vae_down
// step 1. New: vae_prep_down, vae_conv_down. IN channels, H, W of the input (even); V, P: variants of vae_conv_down and
// vae_prep_down. Compares vae_prep_down with the CPU and the two chains' y bit for bit, then times both.
#include "qwen-image/vae_planes.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <random>
#include <string>
using namespace zero;
using namespace zero::qwen_image;
namespace {
uint32_t number(const char* name, uint32_t other) { const char* v=getenv(name); return v?uint32_t(atoi(v)):other; }
std::string word(const char* name, const char* other) { const char* v=getenv(name); return v?v:other; }
double median(std::vector<double> v) { std::ranges::nth_element(v,v.begin()+v.size()/2); return v[v.size()/2]; }
void report(const char* name, const std::vector<std::vector<double>>& times) {
  std::printf("  %s",name);
  for (const auto& t:times) std::printf("  %8.3f ms (%.3f-%.3f)",median(t),*std::ranges::min_element(t),*std::ranges::max_element(t));
  std::printf("\n");
}
}
int main(int argc, char** argv) {
  test_require(argc==4,"usage: check OLD_KERNELS NEW_STUDIO ROUNDS");
  const std::string old_dir=argv[1], new_dir=argv[2]; const int rounds=atoi(argv[3]);
  const uint32_t channels=number("IN",96), height=number("H",1024), width=number("W",1024);
  test_require(channels%16==0 && height%2==0 && width%2==0,"IN in sixteens, H and W even");
  const auto context=test_value(ZeContext::create()); ZeContext& c=*context;
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  std::mt19937_64 rng(7);
  // Values are drawn once per 1 MiB block, so that the large shapes do not take minutes.
  const auto noise=[&](size_t n, float scale) { std::vector<float> v(n); std::normal_distribution<float> d(0,scale);
    const size_t some=std::min<size_t>(n,(1<<20)+7); for (size_t i=0;i<some;++i) v[i]=d(rng); for (size_t i=some;i<n;++i) v[i]=v[i-some]; return v; };
  const auto upload=[&](const auto& v) { auto b=test_value(ZeBuffer::create(c,v.size()*sizeof(v[0]),ZeMemory::device)); test_ok(c.copy(b.mapped(),v.data(),v.size()*sizeof(v[0]))); return b; };

  const Planes in{channels,height,width}, out{channels,height/2,width/2};
  const uint32_t half_w=width/2, half_h=height/2, groups=in.groups(), tiles=groups;
  const uint32_t odd=(half_w/8+1)*8, stride=odd+(half_w+7)/8*8;
  std::printf("%u channels, %u x %u to %u x %u (odd %u, stride %u)\n",channels,width,height,half_w,half_h,odd,stride);

  std::vector<float> x(in.values(),0.0f);
  { const auto v=noise(size_t(channels)*height*width,2.0f); size_t at=0; for (uint32_t ch=0;ch<channels;++ch) for (uint32_t r=0;r<height;++r) for (uint32_t i=0;i<width;++i,++at) x[in.index(ch,r,i)]=v[at]; }
  const auto xb=upload(x);
  Conv conv{channels,channels,3,noise(size_t(channels)*channels*9,0.05f),noise(channels,0.5f)};
  const PackedConv packed=test_value(pack_conv(conv));
  const auto weights=upload(packed.weights), bias=upload(packed.bias);
  // y before: a pattern outside the picture that must survive, values inside.
  std::vector<float> before(out.values(),-77.0f);
  { const auto v=noise(size_t(channels)*half_h*half_w,1.0f); size_t at=0; for (uint32_t ch=0;ch<channels;++ch) for (uint32_t r=0;r<half_h;++r) for (uint32_t i=0;i<half_w;++i,++at) before[out.index(ch,r,i)]=v[at]; }
  const auto want=upload(before), got=upload(before);

  auto plain=test_value(ZeBuffer::create(c,in.values()*2,ZeMemory::device)), full=test_value(ZeBuffer::create(c,in.values()*4,ZeMemory::device));
  const size_t split_values=size_t(height+2)*groups*stride*16;
  auto split=test_value(ZeBuffer::create(c,split_values*2,ZeMemory::device));

  const auto prep=test_value(Qwen4ZeKernel::load(c,old_dir,"vae_prep")), full_conv=test_value(Qwen4ZeKernel::load(c,old_dir,"vae_conv")),
      down=test_value(Qwen4ZeKernel::load(c,old_dir,"vae_down"));
  const auto prep_down=test_value(Qwen4ZeKernel::load(c,new_dir+"/vae_prep_down/"+word("P","block-messages"),"vae_prep_down"));
  const auto conv_down=test_value(Qwen4ZeKernel::load(c,new_dir+"/vae_conv_down/"+word("V","parity-planes"),"vae_conv_down"));
  const ConvGrid whole=conv_grid(height,width,tiles), halved=conv_grid(half_h,half_w,tiles);
  auto old_chain=test_value(ZeBatch::create(c,3)), new_chain=test_value(ZeBatch::create(c,2));
  test_ok(old_chain.add("vae_prep",prep.kernel,{(width+9)/8,height+2,1},{8,1,1},{xb,xb,plain,u(width),u(height),u(groups),u(0)}));
  test_ok(old_chain.add("vae_conv",full_conv.kernel,whole.groups,{512,1,1},
      {plain,weights,bias,full,u(width),u(height),u(in.plane()),u(groups),u(tiles),u(3),u(0),u(whole.chunk)}));
  test_ok(old_chain.add("vae_down",down.kernel,{(half_w+7)/8,half_h,groups},{8,1,1},
      {full,want,u(in.stride()),u(in.plane()),u(out.stride()),u(out.plane()),u(1),u(1)}));
  test_ok(new_chain.add("vae_prep_down",prep_down.kernel,{odd/8,height+2,groups},{8,1,1},
      {xb,split,u(half_w),u(height),u(groups),u(in.plane()),u(odd),u(stride)}));
  test_ok(new_chain.add("vae_conv_down",conv_down.kernel,halved.groups,{512,1,1},
      {split,weights,bias,got,u(half_w),u(half_h),u(stride),u(groups),u(tiles),u(odd),u(out.plane()),u(halved.chunk)}));
  test_ok(old_chain.prepare()); test_ok(new_chain.prepare());

  std::vector<uint16_t> pattern(split_values,0x5a5a), expected(split_values,0);
  for (uint32_t r=0;r<height;++r) for (uint32_t g=0;g<groups;++g) for (uint32_t i=0;i<width;++i) for (uint32_t k=0;k<16;++k) {
    const size_t at=((size_t(r+1)*groups+g)*stride+(i%2?odd:0)+i/2)*16+k;
    const _Float16 value=static_cast<_Float16>(x[in.index(g*16+k,r,i)]); std::memcpy(&expected[at],&value,2);
  }
  // Run twice: a missing wait can fail only now and then.
  for (int again=0;again<2;++again) {
    test_ok(c.copy(split.mapped(),pattern.data(),split_values*2));
    test_ok(c.copy(want.mapped(),before.data(),before.size()*4)); test_ok(c.copy(got.mapped(),before.data(),before.size()*4));
    test_ok(old_chain.run()); test_ok(new_chain.run());
    std::vector<uint16_t> made(split_values); test_ok(c.copy(made.data(),split.mapped(),split_values*2));
    size_t wrong=0, first=0; for (size_t j=0;j<split_values;++j) if (made[j]!=expected[j] && !wrong++) first=j;
    if (wrong) std::printf("  vae_prep_down: %zu of %zu WRONG, first at row %zu group %zu pixel %zu channel %zu: %04x, not %04x\n",wrong,split_values,
        first/16/stride/groups,first/16/stride%groups,first/16%stride,first%16,made[first],expected[first]);
    std::vector<float> a(out.values()), b(out.values()); test_ok(c.copy(a.data(),want.mapped(),a.size()*4)); test_ok(c.copy(b.data(),got.mapped(),b.size()*4));
    size_t differ=0, outside=0; std::string where;
    std::vector<bool> inside(b.size());
    for (uint32_t ch=0;ch<channels;++ch) for (uint32_t r=0;r<half_h;++r) for (uint32_t i=0;i<half_w;++i) {
      const size_t at=out.index(ch,r,i); inside[at]=true;
      if (std::memcmp(&a[at],&b[at],4) && !differ++) { char t[128]; std::snprintf(t,sizeof t,"channel %u row %u column %u: %g, not %g",ch,r,i,b[at],a[at]); where=t; }
    }
    for (size_t j=0;j<b.size();++j) outside+=!inside[j]&&b[j]!=-77.0f;
    if (differ) std::printf("  vae_conv_down: %zu of %zu WRONG, first %s\n",differ,size_t(channels)*half_h*half_w,where.c_str());
    if (outside) std::printf("  vae_conv_down: wrote %zu values outside the picture\n",outside);
    test_require(!wrong && !differ && !outside,"not the same");
  }
  std::printf("  same bits\n");
  if (!rounds) return 0;
  std::vector<std::vector<double>> seen_old(3), seen_new(2);
  for (int r=0;r<=rounds;++r) for (int q=0;q<2;++q) {
    const bool first=(q+r)%2==0; ZeBatch& batch=first?old_chain:new_chain;
    test_ok(batch.run(true)); const auto times=test_value(batch.timings());
    if (r) for (size_t j=0;j<times.dispatch_ms.size();++j) (first?seen_old:seen_new)[j].push_back(times.dispatch_ms[j]);
  }
  report("old prep, conv, down ",seen_old);
  report("new prep_down, conv_down",seen_new);
  double a=0,b=0; for (const auto& t:seen_old) a+=median(t); for (const auto& t:seen_new) b+=median(t);
  std::printf("  total %.3f ms to %.3f ms (%.2fx)\n",a,b,a/b);
}
