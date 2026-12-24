// check STAGE OLD_KERNELS NEW_KERNELS ROUNDS: one step of the VAE decoder at the engine's shapes, the shipped kernel against the new
// one on the same data in its own layout. Compares every output bit, then times both.
// conv: IN, OUT channels, K 1 or 3, H, W, ADD; V: comma list of variants.
#include "layout.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <random>
#include <sstream>
#include <string>
using namespace zero;
using namespace zero::qwen_image;
using namespace zero::studio;
namespace {
struct Run { std::string name; ZeBatch batch; };
uint32_t number(const char* name, uint32_t other) { const char* v=getenv(name); return v?uint32_t(atoi(v)):other; }
double median(std::vector<double> v) { std::ranges::nth_element(v,v.begin()+v.size()/2); return v[v.size()/2]; }
void time_runs(std::vector<Run>& runs, int rounds) {
  if (!rounds) return;
  std::vector<std::vector<double>> seen(runs.size());
  for (int r=0;r<rounds+1;++r) for (size_t q=0;q<runs.size();++q) { const size_t j=(q+r)%runs.size(); test_ok(runs[j].batch.run(true)); if (r) seen[j].push_back(test_value(runs[j].batch.timings()).total_ms); }
  const double base=median(seen[0]);
  for (size_t q=0;q<runs.size();++q) std::printf("  %-22s %8.2f ms (%.2fx)  %.2f-%.2f\n",runs[q].name.c_str(),median(seen[q]),base/median(seen[q]),*std::ranges::min_element(seen[q]),*std::ranges::max_element(seen[q]));
}
}
int main(int argc, char** argv) {
  test_require(argc==5,"usage: check STAGE OLD_KERNELS NEW_KERNELS ROUNDS");
  const std::string stage=argv[1], old_dir=argv[2], new_dir=argv[3]; const int rounds=atoi(argv[4]);
  const auto context=test_value(ZeContext::create()); ZeContext& c=*context;
  std::vector<std::string> variants; { std::stringstream s(getenv("V")?getenv("V"):"shared-pixels"); for (std::string v;std::getline(s,v,',');) variants.push_back(v); }
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  std::mt19937_64 rng(7);
  // Values are drawn once per 1 MiB block, so that the large shapes do not take minutes.
  const auto noise=[&](size_t n, float scale) { std::vector<float> v(n); std::normal_distribution<float> d(0,scale); const size_t some=std::min<size_t>(n,(1<<20)+7); for (size_t i=0;i<some;++i) v[i]=float(_Float16(d(rng))); for (size_t i=some;i<n;++i) v[i]=v[i-some]; return v; };
  const auto upload=[&](const auto& v) { auto b=test_value(ZeBuffer::create(c,v.size()*sizeof(v[0]),ZeMemory::device)); test_ok(c.copy(b.mapped(),v.data(),v.size()*sizeof(v[0]))); return b; };
  test_require(stage=="conv","unknown stage");
  const uint32_t in=number("IN",1152), out=number("OUT",1152), k=number("K",3), h=number("H",128), w=number("W",128); const bool add=getenv("ADD");
  const Planes from{in,h,w}, to{out,h,w}; const Rows new_from{in,h,w}, new_to{out,h,w};
  std::printf("conv %ux%u, %u to %u channels, %u x %u%s\n",k,k,in,out,w,h,add?", added":"");
  Conv conv{out,in,k,noise(size_t(out)*in*k*k,0.05f),noise(out,0.5f)};
  const PackedConv packed=test_value(pack_conv(conv));
  const auto old_w=upload(packed.weights), old_b=upload(packed.bias), new_w=upload(conv_weights(conv));
  conv.bias.resize((out+15)/16*16); const auto new_b=upload(conv.bias);
  std::vector<_Float16> old_x(from.values()), new_x(new_from.values());
  { const auto x=noise(size_t(in)*h*w,2.0f); size_t at=0; for (uint32_t ch=0;ch<in;++ch) for (uint32_t y=0;y<h;++y) for (uint32_t i=0;i<w;++i,++at) old_x[from.index(ch,y,i)]=new_x[new_from.index(ch,y,i)]=_Float16(x[at]); }
  const auto xa=upload(old_x), xb=upload(new_x); old_x.clear(); new_x.clear();
  // y before: a pattern outside the image that must survive, values inside.
  std::vector<float> ya(to.values(),-77.0f), yb(new_to.values(),-77.0f);
  { const auto y=noise(size_t(out)*h*w,1.0f); size_t at=0; for (uint32_t ch=0;ch<out;++ch) for (uint32_t r=0;r<h;++r) for (uint32_t i=0;i<w;++i,++at) ya[to.index(ch,r,i)]=yb[new_to.index(ch,r,i)]=y[at]; }
  const auto want=upload(ya), got=upload(yb);
  std::vector<Run> runs;
  const auto old_kernel=test_value(Qwen4ZeKernel::load(c,old_dir,"vae_conv"));
  { Run r{"shipped",test_value(ZeBatch::create(c,1))};
    test_ok(r.batch.add("vae_conv",old_kernel.kernel,{(w+31)/32,h,(out+15)/16},{8,1,1},{xa,old_w,old_b,want,u(w),u(from.stride()),u(uint32_t(from.plane())),u(from.groups()),u(k),u(add)}));
    test_ok(r.batch.prepare()); runs.push_back(std::move(r)); }
  std::vector<Qwen4ZeKernel> loaded; loaded.reserve(variants.size());
  const uint32_t pairs=(new_to.groups()+1)/2, chunks=(pairs+8)/9, chunk=(pairs+chunks-1)/chunks, blocks=(w+63)/64*h;
  for (const auto& v:variants) {
    loaded.push_back(test_value(Qwen4ZeKernel::load(c,new_dir+"/vae_conv/"+v,"vae_conv")));
    Run r{v,test_value(ZeBatch::create(c,1))};
    test_ok(r.batch.add("vae_conv",loaded.back().kernel,{(blocks*chunk+31)/32,1,chunks},{512,1,1},{xb,new_w,new_b,got,u(w),u(h),u(new_from.stride()),u(new_from.groups()),u(new_to.groups()),u(k),u(add),u(chunk)}));
    test_ok(r.batch.prepare()); runs.push_back(std::move(r));
  }
  test_ok(runs[0].batch.run()); std::vector<float> a(ya.size()); test_ok(c.copy(a.data(),want.mapped(),a.size()*4));
  for (size_t i=1;i<runs.size();++i) for (int again=0;again<2;++again) {
    test_ok(c.copy(got.mapped(),yb.data(),yb.size()*4)); test_ok(runs[i].batch.run());
    std::vector<float> b(yb.size()); test_ok(c.copy(b.data(),got.mapped(),b.size()*4));
    size_t wrong=0, outside=0; std::string first;
    // Channels past the last one are padding: both kernels write their bias there.
    std::vector<bool> inside(again?0:b.size());
    for (uint32_t ch=0;ch<new_to.groups()*16;++ch) for (uint32_t r=0;r<h;++r) for (uint32_t x=0;x<w;++x) {
      const size_t at=new_to.index(ch,r,x); if (!again) inside[at]=true; if (ch>=out) continue;
      if (std::memcmp(&a[to.index(ch,r,x)],&b[at],4)) { if (!wrong++) { char t[128]; std::snprintf(t,sizeof t,"channel %u row %u column %u: %g, not %g",ch,r,x,b[at],a[to.index(ch,r,x)]); first=t; } }
    }
    for (size_t j=0;j<inside.size();++j) outside+=!inside[j]&&b[j]!=-77.0f;
    if (wrong) std::printf("  %s: %zu of %zu WRONG, first %s\n",runs[i].name.c_str(),wrong,size_t(out)*h*w,first.c_str()); else std::printf("  %s: same bits\n",runs[i].name.c_str());
    test_require(!outside,"wrote outside the image");
  }
  time_runs(runs,rounds);
}
