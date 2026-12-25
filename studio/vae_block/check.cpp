// check STAGE OLD_KERNELS NEW_KERNELS ROUNDS: one step of the VAE decoder at the engine's shapes, the shipped kernel against the new
// one on the same data in its own layout. Compares every output bit, then times both.
// prep: IN channels, H, W of the input, MODE 0 copy 1 norm 2 norm and SiLU 3 twice the size; the old pair is vae_prep and vae_border.
// prep (OLD_KERNELS: studio/_archive/vae_prep and shaders vae_border assembled); fused (OLD_KERNELS: build/ze): vae_conv and vae_prep
// against vae_conv_prep.
// conv (OLD_KERNELS: studio/_archive/vae_conv assembled): IN, OUT channels, K 1 or 3, H, W, ADD; V: comma list of variants.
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
  if (stage=="prep") {
    const uint32_t in=number("IN",1152), h=number("H",128), w=number("W",128), mode=number("MODE",2), scale=mode==3?2:1;
    const Planes from{in,h,w}, to{in,h*scale,w*scale};
    std::printf("prep %u channels, %u x %u, mode %u\n",in,w,h,mode);
    std::vector<float> x(from.values(),7.0f);  // the border must not matter
    { const auto v=noise(size_t(in)*h*w,3.0f); size_t at=0; for (uint32_t ch=0;ch<in;++ch) for (uint32_t y=0;y<h;++y) for (uint32_t i=0;i<w;++i,++at) x[from.index(ch,y,i)]=v[at]*(1.0f+float(ch%5)*0.3f); }
    const auto xb=upload(x), gamma=upload(noise((in+15)/16*16,1.0f));
    const size_t halves=to.values(); const std::vector<uint16_t> before(halves+64,0x5a5a);
    const auto want=upload(before), got=upload(before);
    const auto prep=test_value(Qwen4ZeKernel::load(c,old_dir,"vae_prep")), border=test_value(Qwen4ZeKernel::load(c,old_dir,"vae_border"));
    std::vector<Run> runs; const auto& o=to;
    { Run r{"shipped",test_value(ZeBatch::create(c,2))};
      test_ok(r.batch.add("vae_prep",prep.kernel,{(o.width+7)/8,o.height,1},{8,1,1},{xb,gamma,want,u(o.width),u(from.stride()),u(from.plane()),u(o.stride()),u(o.plane()),u(from.groups()),u(mode)}));
      test_ok(r.batch.add("vae_border",border.kernel,{(std::max(o.width+2,o.height)+7)/8,o.groups(),1},{8,1,1},{want,u(o.width),u(o.height),u(o.stride()),u(o.plane())}));
      test_ok(r.batch.prepare()); runs.push_back(std::move(r)); }
    std::vector<Qwen4ZeKernel> loaded; loaded.reserve(variants.size());
    if (getenv("V")) for (const auto& v:variants) {
      loaded.push_back(test_value(Qwen4ZeKernel::load(c,new_dir+"/vae_prep/"+v,"vae_prep")));
      Run r{v,test_value(ZeBatch::create(c,1))};
      test_ok(r.batch.add("vae_prep",loaded.back().kernel,{(o.width+9)/8,o.height+2,1},{8,1,1},{xb,gamma,got,u(o.width),u(o.height),u(from.groups()),u(mode)}));
      test_ok(r.batch.prepare()); runs.push_back(std::move(r));
    }
    test_ok(runs[0].batch.run()); std::vector<uint16_t> a(before.size()), b(before.size()); test_ok(c.copy(a.data(),want.mapped(),a.size()*2));
    for (size_t i=1;i<runs.size();++i) for (int again=0;again<2;++again) {
      test_ok(c.copy(got.mapped(),before.data(),before.size()*2)); test_ok(runs[i].batch.run()); test_ok(c.copy(b.data(),got.mapped(),b.size()*2));
      size_t wrong=0, first=0; for (size_t j=0;j<b.size();++j) if (a[j]!=b[j] && !wrong++) first=j;
      if (wrong) std::printf("  %s: %zu of %zu WRONG, first at row %zu group %zu column %zu channel %zu: %04x, not %04x\n",runs[i].name.c_str(),wrong,b.size(),first/16/o.stride(),first/16%o.stride()/o.plane(),first/16%o.plane(),first%16,b[first],a[first]);
      else std::printf("  %s: same bits\n",runs[i].name.c_str());
    }
    time_runs(runs,rounds);
    return 0;
  }
  if (stage=="fused") {
    // vae_conv, vae_prep with SiLU and what the fused kernel writes, all in the new layout. NEW_KERNELS/PREP and NEW_KERNELS/vae_conv_prep/V.
    const uint32_t in=number("IN",144), out=number("OUT",144), h=number("H",1024), w=number("W",1024), k=number("K",3);
    const Planes from{in,h,w}, to{out,h,w}; const uint32_t tiles=to.groups(), pairs=(tiles+1)/2, blocks=std::min(7u,32/pairs);
    std::printf("fused %u to %u channels, %u x %u\n",in,out,w,h);
    Conv conv{out,in,k,noise(size_t(out)*in*k*k,0.05f),noise(out,0.5f)};
    const PackedConv packed=test_value(pack_conv(conv)); const auto weights=upload(packed.weights), bias=upload(packed.bias), gamma=upload(noise(size_t(tiles)*16,1.0f));
    std::vector<_Float16> x(from.values()); { const auto v=noise(size_t(in)*h*w,2.0f); size_t at=0; for (uint32_t ch=0;ch<in;++ch) for (uint32_t y=0;y<h;++y) for (uint32_t i=0;i<w;++i,++at) x[from.index(ch,y,i)]=_Float16(v[at]*(1.0f+float(i%7)*0.2f)); }
    const auto xb=upload(x); const std::vector<uint16_t> before(to.values()+64,0);
    const auto middle=test_value(ZeBuffer::create(c,to.values()*4,ZeMemory::device)); const auto want=upload(before), got=upload(before);
    const auto conv_kernel=test_value(Qwen4ZeKernel::load(c,old_dir,"vae_conv")), prep=test_value(Qwen4ZeKernel::load(c,new_dir+"/vae_prep/slm-8192","vae_prep"));
    std::vector<Run> runs; const ConvGrid split=conv_grid(h,w,tiles);
    { Run r{"vae_conv + vae_prep",test_value(ZeBatch::create(c,2))};
      test_ok(r.batch.add("vae_conv",conv_kernel.kernel,split.groups,{512,1,1},{xb,weights,bias,middle,u(w),u(h),u(from.plane()),u(from.groups()),u(tiles),u(k),u(0),u(split.chunk)}));
      test_ok(r.batch.add("vae_prep",prep.kernel,{(w+9)/8,h+2,1},{8,1,1},{middle,gamma,want,u(w),u(h),u(tiles),u(2)}));
      test_ok(r.batch.prepare()); runs.push_back(std::move(r)); }
    std::vector<Qwen4ZeKernel> loaded; loaded.reserve(variants.size());
    for (const auto& v:variants) {
      loaded.push_back(test_value(Qwen4ZeKernel::load(c,new_dir+"/vae_conv_prep/"+v,"vae_conv_prep")));
      Run r{v,test_value(ZeBatch::create(c,1))};
      test_ok(r.batch.add("vae_conv_prep",loaded.back().kernel,{((w+63)/64*h+blocks-1)/blocks,1,1},{512,1,1},{xb,weights,bias,got,gamma,u(w),u(h),u(from.plane()),u(from.groups()),u(tiles),u(k),u(blocks),u(pairs)}));
      test_ok(r.batch.prepare()); runs.push_back(std::move(r));
    }
    test_ok(runs[0].batch.run()); std::vector<uint16_t> a(before.size()), b(before.size()); test_ok(c.copy(a.data(),want.mapped(),a.size()*2));
    for (size_t i=1;i<runs.size();++i) for (int again=0;again<3;++again) {
      test_ok(c.copy(got.mapped(),before.data(),before.size()*2)); test_ok(runs[i].batch.run()); test_ok(c.copy(b.data(),got.mapped(),b.size()*2));
      size_t wrong=0, first=0; for (size_t j=0;j<b.size();++j) if (a[j]!=b[j] && !wrong++) first=j;
      if (wrong) std::printf("  %s: %zu of %zu WRONG, first at row %zu group %zu column %zu channel %zu: %04x, not %04x\n",runs[i].name.c_str(),wrong,b.size(),first/16/to.stride(),first/16%to.stride()/to.plane(),first/16%to.plane(),first%16,b[first],a[first]);
      else std::printf("  %s: same bits\n",runs[i].name.c_str());
    }
    time_runs(runs,rounds);
    return 0;
  }
  test_require(stage=="conv","unknown stage");
  const uint32_t in=number("IN",1152), out=number("OUT",1152), k=number("K",3), h=number("H",128), w=number("W",128); const bool add=getenv("ADD");
  const OldPlanes from{in,h,w}, to{out,h,w}; const Rows new_from{in,h,w}, new_to{out,h,w};
  std::printf("conv %ux%u, %u to %u channels, %u x %u%s\n",k,k,in,out,w,h,add?", added":"");
  Conv conv{out,in,k,noise(size_t(out)*in*k*k,0.05f),noise(out,0.5f)};
  const PackedConv packed=old_conv(conv);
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
