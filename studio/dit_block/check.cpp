// check STAGE OLD_KERNELS NEW_KERNELS ROUNDS: one stage of a DiT block at the engine's shapes, the shipped chain against the
// new kernels on the same data. Compares every output bit, then times both. NEW_KERNELS holds <kernel>/<variant>/<kernel>.bin.
// T: tokens (4096), V: comma list of variants (kernel), Q5: Q5_K weights. Stages: swiglu, project (N: rows, default 4096), norm, heads (P, SPLIT), attention (P: text
// tokens, default 18; CAUSAL: the prefix pass, T = P).
#include "layout.hpp"
#include "qwen-image/dit_tiles.hpp"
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
double median(std::vector<double> v) { std::ranges::nth_element(v,v.begin()+v.size()/2); return v[v.size()/2]; }
std::vector<uint32_t> read(ZeContext& c, const ZeBuffer& b, size_t dwords) { std::vector<uint32_t> v(dwords); test_ok(c.copy(v.data(),b.mapped(),dwords*4)); return v; }
std::vector<float> read_floats(ZeContext& c, const ZeBuffer& b, size_t from, size_t count) { std::vector<float> v(count); test_ok(c.copy(v.data(),static_cast<const float*>(b.mapped())+from,count*4)); return v; }
void compare(const std::string& what, const std::vector<uint32_t>& got, const std::vector<uint32_t>& want) {
  size_t bad=0, first=0; for (size_t i=0;i<want.size();++i) if (got[i]!=want[i]) { if (!bad) first=i; ++bad; }
  if (bad) std::printf("  %s: %zu of %zu WRONG, first at %zu: %08x, not %08x\n",what.c_str(),bad,want.size(),first,got[first],want[first]);
  else std::printf("  %s: same bits\n",what.c_str());
}
void time_runs(std::vector<Run>& runs, int rounds) {
  if (!rounds) return;
  std::vector<std::vector<ZeBatch::Times>> seen(runs.size());
  for (int r=0;r<rounds+1;++r) for (size_t q=0;q<runs.size();++q) { const size_t j=(q+r)%runs.size(); test_ok(runs[j].batch.run(true)); if (r) seen[j].push_back(test_value(runs[j].batch.timings())); }
  double base=0;
  for (size_t q=0;q<runs.size();++q) {
    std::vector<double> total; for (auto& t:seen[q]) total.push_back(t.total_ms);
    const double ms=median(total); if (!q) base=ms;
    std::printf("  %-22s %8.2f ms (%.2fx)  %.2f-%.2f ",runs[q].name.c_str(),ms,base/ms,*std::ranges::min_element(total),*std::ranges::max_element(total));
    for (size_t i=0;i<runs[q].batch.size();++i) { std::vector<double> d; for (auto& t:seen[q]) d.push_back(t.dispatch_ms[i]); std::printf(" %s %.2f",runs[q].batch.name(i).c_str(),median(d)); }
    std::printf("\n");
    if (getenv("ZET_ENABLE_METRICS")) {
      const auto counted=test_value(runs[q].batch.counters());
      for (size_t i=0;i<counted.size();++i) { const auto& k=counted[i]; if (k.ns>0) std::printf("    %-10s %.2f ms at %.0f MHz: active %.0f%%, stall %.0f%%, occupancy %.0f%%, fpu %.0f%%, xmx %.0f%%, send %.0f%%, read %.0f MB, written %.0f MB\n",runs[q].batch.name(i).c_str(),k.ns/1e6,k.mhz,k.active,k.stall,k.occupancy,k.fpu,k.xmx,k.send,k.read_bytes/1e6,k.write_bytes/1e6); }
    }
  }
}
}
int main(int argc,char** argv) {
  test_require(argc==5,"check STAGE OLD_KERNELS NEW_KERNELS ROUNDS");
  const std::string stage=argv[1], old_dir=argv[2], new_dir=argv[3]; const int rounds=atoi(argv[4]);
  const uint32_t m=getenv("T")?atoi(getenv("T")):4096, m16=(m+15)/16*16, hidden=getenv("K")?atoi(getenv("K")):4096, ffn=getenv("F")?atoi(getenv("F")):12288;
  std::vector<std::string> variants; { std::istringstream in(getenv("V")?getenv("V"):"kernel"); std::string v; while (std::getline(in,v,',')) variants.push_back(v); }
  auto context=test_value(ZeContext::create()); auto& c=*context; auto arena=test_value(ZeArena::create(c));
  std::mt19937_64 rng(7); std::normal_distribution<float> normal;
  const auto device=[&](size_t bytes) { return test_value(arena.take(bytes)); };
  const auto upload=[&](const auto& v) { auto b=device(v.size()*sizeof(v[0])); test_ok(c.copy(b.mapped(),v.data(),b.size())); return b; };
  const auto noise=[&](size_t n) { std::vector<float> v(n); for (size_t i=0;i<n;++i) v[i]=normal(rng)*float(1u<<((i/32)%5))/8.0f; return v; };
  const auto old_kernel=[&](const char* name) { return test_value(Qwen4ZeKernel::load(c,old_dir,name)); };
  // Random Q4_K or Q5_K rows: scales of about 1e-3.
  const bool five=getenv("Q5"); const size_t words8=five?22:18;
  const std::string proj=five?"dit_proj_q5k":"dit_proj_q4k", head=five?"dit_heads_q5k":"dit_heads_q4k";
  const auto q4k=[&](uint32_t rows,uint32_t columns) {
    std::vector<uint64_t> raw(size_t(rows)*columns/256*words8); for (auto& x:raw) x=rng();
    for (size_t at=0;at<raw.size();at+=words8) { const _Float16 f[2]={_Float16(1e-4f*float(1+rng()%30)),_Float16(1e-4f*float(1+rng()%30))}; std::memcpy(raw.data()+at,f,4); }
    return raw;
  };
  const auto matrix=[](const std::vector<uint64_t>& raw,uint32_t rows,uint32_t columns) { return Matrix{getenv("Q5")?GgufType::Q5_K:GgufType::Q4_K,{reinterpret_cast<const uint8_t*>(raw.data()),raw.size()*8},rows,columns}; };
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const Qwen4ZeKernel pack=old_kernel("dit_pack"), gemm=old_kernel("dit_gemm");
  std::printf("%s, %u tokens%s%s\n",stage.c_str(),m,getenv("ZET_ENABLE_METRICS")?"; ":"",getenv("ZET_ENABLE_METRICS")?c.metrics_note().c_str():"");
  std::vector<Run> runs;
  if (stage=="swiglu") {
    const uint32_t n=2*ffn; const auto raw=q4k(n,hidden); const Matrix w=matrix(raw,n,hidden);
    const auto x=upload(noise(size_t(m)*hidden));
    const auto words=device(size_t(m16)*hidden/32*72), wide=device(size_t(m)*n*4), want=device(size_t(m16)*ffn/32*72);
    const auto old_w=upload(rows8(w));
    { auto b=test_value(ZeBatch::create(c,1)); test_ok(b.add("pack",pack.kernel,{m16,hidden/32,1},{8,1,1},{x,words,u(m),u(hidden),u(hidden),u(0)})); test_ok(b.prepare()); test_ok(b.run()); }
    const auto words2=upload(convert_words<true>(read(c,words,words.size()/4),m,hidden));
    const auto order=[&](size_t r,size_t i) { return (i<32?0:ffn)+r*32+i%32; }; const auto new_w=upload(tiles64(w,order)), direct_w=upload(tiles64(w,order,Nibbles::direct)); const auto halves_w=upload(tiles64(w,order,Nibbles::halves));
    const auto got=device(want.size()+256);
    { Run r{"shipped",test_value(ZeBatch::create(c,2))};
      test_ok(r.batch.add("gemm",gemm.kernel,{(m+63)/64,n/16,1},{8,1,1},{words,old_w,wide,u(m),u(hidden),u(n),u(0)}));
      test_ok(r.batch.add("pack",pack.kernel,{m16,ffn/32,1},{8,1,1},{wide,want,u(m),u(ffn),u(2*ffn),u(1)}));
      test_ok(r.batch.prepare()); runs.push_back(std::move(r)); }
    std::vector<Qwen4ZeKernel> loaded; loaded.reserve(variants.size());
    for (const auto& v:variants) {
      loaded.push_back(test_value(Qwen4ZeKernel::load(c,new_dir+"/dit_swiglu/"+v,"dit_swiglu")));
      Run r{v,test_value(ZeBatch::create(c,1))}; const bool flat=getenv("FLAT");
      const std::array<uint32_t,3> grid=flat?std::array<uint32_t,3>{(m+63)/64,(ffn+511)/512,1}:std::array<uint32_t,3>{std::min(8u,(m+63)/64),(ffn+511)/512,(m+511)/512};
      test_ok(r.batch.add("swiglu",loaded.back().kernel,grid,{512,1,1},{words2,v.starts_with("u4")?direct_w:v.starts_with("wide-unpack")?halves_w:new_w,got,u(m),u(hidden),u(n)}));
      test_ok(r.batch.prepare()); runs.push_back(std::move(r));
    }
    test_ok(runs[0].batch.run()); const auto truth=read(c,want,want.size()/4);
    size_t zero=0; for (uint32_t v:truth) zero+=!v; std::printf("  shipped output: %.1f%% zero dwords\n",100.0*double(zero)/double(truth.size()));
    for (size_t i=1;i<runs.size();++i) for (int again=0;again<2;++again) {
      test_ok(c.copy(got.mapped(),std::vector<uint32_t>(got.size()/4,0x5a5a5a5a).data(),got.size())); test_ok(runs[i].batch.run());
      const auto all=read(c,got,got.size()/4); compare(runs[i].name,convert_words<false>(all,m,ffn),truth);
      for (size_t j=want.size()/4;j<all.size();++j) test_require(all[j]==0x5a5a5a5a,"wrote past the end");
    }
    time_runs(runs,rounds);
  } else if (stage=="project") {
    const uint32_t n=getenv("N")?atoi(getenv("N")):4096; const auto raw=q4k(n,hidden); const Matrix w=matrix(raw,n,hidden);
    const auto x=upload(noise(size_t(m)*hidden));
    const auto words=device(size_t(m16)*hidden/32*72), want=device(size_t(m)*n*4), got=device(want.size()+256);
    const auto old_w=upload(rows8(w)), new_w=upload(tiles64(w,[](size_t r,size_t i) { return r*64+i; })), direct_w=upload(tiles64(w,[](size_t r,size_t i) { return r*64+i; },Nibbles::direct)), halves_w=upload(tiles64(w,[](size_t r,size_t i) { return r*64+i; },Nibbles::halves)), byte_w=five?ZeBuffer{}:upload(tiles64_bytes(w,[](size_t r,size_t i) { return r*64+i; }));
    { auto b=test_value(ZeBatch::create(c,1)); test_ok(b.add("pack",pack.kernel,{m16,hidden/32,1},{8,1,1},{x,words,u(m),u(hidden),u(hidden),u(0)})); test_ok(b.prepare()); test_ok(b.run()); }
    const auto words2=upload(convert_words<true>(read(c,words,words.size()/4),m,hidden));
    { Run r{"shipped",test_value(ZeBatch::create(c,1))};
      test_ok(r.batch.add("gemm",gemm.kernel,{(m+63)/64,n/16,1},{8,1,1},{words,old_w,want,u(m),u(hidden),u(n),u(five)}));
      test_ok(r.batch.prepare()); runs.push_back(std::move(r)); }
    std::vector<Qwen4ZeKernel> loaded; loaded.reserve(variants.size());
    for (const auto& v:variants) {
      loaded.push_back(test_value(Qwen4ZeKernel::load(c,new_dir+"/"+proj+"/"+v,proj.c_str())));
      Run r{v,test_value(ZeBatch::create(c,1))};
      const uint32_t row_groups=v.contains("all-rows")?1:(n+1023)/1024;
      const std::array<uint32_t,3> grid=row_groups==1&&v.contains("all-rows")?std::array<uint32_t,3>{std::min(8u,(m+63)/64),(m+511)/512,1}:std::array<uint32_t,3>{std::min(8u,(m+63)/64),row_groups,(m+511)/512};
      test_ok(r.batch.add("gemm",loaded.back().kernel,grid,{512,1,1},{words2,v.starts_with("u4-byte")?byte_w:v.starts_with("u4")?direct_w:v.starts_with("wide-unpack")?halves_w:new_w,got,u(m),u(hidden),u(n)}));
      test_ok(r.batch.prepare()); runs.push_back(std::move(r));
    }
    test_ok(runs[0].batch.run()); const auto truth=read(c,want,want.size()/4);
    for (size_t i=1;i<runs.size();++i) for (int again=0;again<2;++again) {
      test_ok(c.copy(got.mapped(),std::vector<uint32_t>(got.size()/4,0x5a5a5a5a).data(),got.size())); test_ok(runs[i].batch.run());
      const auto all=read(c,got,got.size()/4); compare(runs[i].name,all,truth);
      for (size_t j=want.size()/4;j<all.size();++j) test_require(all[j]==0x5a5a5a5a,"wrote past the end");
    }
    time_runs(runs,rounds);
  } else if (stage=="attention") {
    const Qwen4ZeKernel qkv=old_kernel("dit_qkv"), attention=old_kernel("dit_attn");
    const bool causal=getenv("CAUSAL"); const uint32_t heads=hidden/128, text=causal?m:getenv("P")?atoi(getenv("P")):18, image=causal?0:m;
    const uint32_t columns=m%64?m:64, rows=m/columns, query_tiles=(m+7)/8, prefix_groups=(text+15)/16, image_groups=(image+15)/16;
    const auto norm_q=upload(noise(128)), norm_k=upload(noise(128));
    const auto zeros=[&](size_t bytes) { return upload(std::vector<uint32_t>(bytes/4)); };
    const auto q=zeros(size_t(heads)*query_tiles*2048), scrap=zeros(size_t(heads)*((text+7)/8)*2048);
    const auto prefix_k=zeros(size_t(heads)*prefix_groups*4096), prefix_v=zeros(prefix_k.size());
    const auto image_k=zeros(size_t(heads)*std::max(1u,image_groups)*4096), image_v=zeros(image_k.size());
    const auto heads_of=[&](uint32_t count, const ZeBuffer& to_q, const ZeBuffer& to_k, const ZeBuffer& to_v, uint32_t groups, bool of_image) {
      const auto a=upload(noise(size_t(count)*hidden)), b=upload(noise(size_t(count)*hidden)), v=upload(noise(size_t(count)*hidden));
      auto run=test_value(ZeBatch::create(c,1));
      test_ok(run.add("qkv",qkv.kernel,{count,heads,1},{8,1,1},{a,b,v,norm_q,norm_k,to_q,to_k,to_v,u(hidden),u((count+7)/8),u(groups*2),u(of_image),u(text),u(rows),u(columns)}));
      test_ok(run.prepare()); test_ok(run.run());
    };
    heads_of(text,causal?q:scrap,prefix_k,prefix_v,prefix_groups,false);
    if (!causal) heads_of(m,q,image_k,image_v,image_groups,true);
    const auto all=[&](const ZeBuffer& b) { return read(c,b,b.size()/4); };
    const auto q2=upload(even_queries(all(q),heads,query_tiles)), prefix=upload(key_stream(all(prefix_k),all(prefix_v),heads,prefix_groups));
    // The prefix pass takes, in place of the image keys, how many keys each query may see.
    std::vector<uint32_t> visible(size_t(m+15)/16*16,1); for (uint32_t t=0;t<m;++t) visible[t]=t+1;
    const auto image_kv=causal?upload(visible):image?upload(key_stream(all(image_k),all(image_v),heads,image_groups)):zeros(4096);
    const auto mixed=device(size_t(m)*hidden*4), want=device(size_t(m16)*hidden/32*72), got=device(want.size()+256);
    { Run r{"shipped",test_value(ZeBatch::create(c,2))};
      test_ok(r.batch.add("attn",attention.kernel,{query_tiles,heads,1},{8,1,1},{q,prefix_k,prefix_v,image_k,image_v,mixed,u(hidden),u(m),u(query_tiles),u(text),u(prefix_groups*2),u(image),u(image_groups*2),u(causal),u(1)}));
      test_ok(r.batch.add("pack",pack.kernel,{m16,hidden/32,1},{8,1,1},{mixed,want,u(m),u(hidden),u(hidden),u(0)}));
      test_ok(r.batch.prepare()); runs.push_back(std::move(r)); }
    std::vector<Qwen4ZeKernel> loaded; loaded.reserve(variants.size());
    for (const auto& v:variants) {
      loaded.push_back(test_value(Qwen4ZeKernel::load(c,new_dir+"/dit_attn_pack/"+v,"dit_attn_pack")));
      Run r{v,test_value(ZeBatch::create(c,1))};
      test_ok(r.batch.add("attn",loaded.back().kernel,{(query_tiles+63)/64,heads,1},{512,1,1},{q2,prefix,image_kv,got,u(m),u(text),u(image),u(heads),u(causal)}));
      test_ok(r.batch.prepare()); runs.push_back(std::move(r));
    }
    test_ok(runs[0].batch.run()); auto truth=read(c,want,want.size()/4); clear_tail(truth,m,hidden);
    for (size_t i=1;i<runs.size();++i) for (int again=0;again<2;++again) {
      test_ok(c.copy(got.mapped(),std::vector<uint32_t>(got.size()/4,0x5a5a5a5a).data(),got.size())); test_ok(runs[i].batch.run());
      const auto seen=read(c,got,got.size()/4); auto old_order=convert_words<false>(seen,m,hidden); clear_tail(old_order,m,hidden);
      compare(runs[i].name,old_order,truth);
      for (size_t j=want.size()/4;j<seen.size();++j) test_require(seen[j]==0x5a5a5a5a,"wrote past the end");
    }
    time_runs(runs,rounds);
  } else if (stage=="norm") {
    // The gated add of one half of a block, then the LayerNorm and packing for the next one.
    const Qwen4ZeKernel rows=old_kernel("dit_rows");
    const auto x=upload(noise(size_t(m)*hidden)), start=upload(noise(size_t(m)*hidden)), mod=upload(noise(2*hidden));
    const auto old_stream=device(start.size()), new_stream=device(start.size()+256), normed=device(start.size());
    const auto want=device(size_t(m16)*hidden/32*72), got=device(want.size()+256);
    // factors: tanh(gate), then 1 + scale, with the bits of dit_rows: 0 + tanh(p) * 1 and 1 + p.
    std::vector<float> begin(2*hidden,1.0f); std::fill_n(begin.begin(),hidden,0.0f);
    const auto ones=upload(std::vector<float>(hidden,1.0f)), factors=upload(begin), scale=upload(read_floats(c,mod,hidden,hidden)), one_plus=upload(std::vector<float>(hidden,1.0f));
    { auto b=test_value(ZeBatch::create(c,2));
      test_ok(b.add("tanh",rows.kernel,{1,1,1},{8,1,1},{ones,mod,factors,u(1),u(hidden),u(4),u(0)}));
      test_ok(b.add("plus",rows.kernel,{1,1,1},{8,1,1},{scale,mod,one_plus,u(1),u(hidden),u(10),u(0)})); test_ok(b.prepare()); test_ok(b.run()); }
    test_ok(c.copy(static_cast<float*>(factors.mapped())+hidden,one_plus.mapped(),hidden*4));
    { Run r{"shipped",test_value(ZeBatch::create(c,3))};
      test_ok(r.batch.add("add",rows.kernel,{m,1,1},{8,1,1},{x,mod,old_stream,u(m),u(hidden),u(4),u(0)}));
      test_ok(r.batch.add("norm",rows.kernel,{m,1,1},{8,1,1},{old_stream,mod,normed,u(m),u(hidden),u(0),u(hidden)}));
      test_ok(r.batch.add("pack",pack.kernel,{m16,hidden/32,1},{8,1,1},{normed,want,u(m),u(hidden),u(hidden),u(0)}));
      test_ok(r.batch.prepare()); runs.push_back(std::move(r)); }
    std::vector<Qwen4ZeKernel> loaded; loaded.reserve(variants.size());
    for (const auto& v:variants) {
      loaded.push_back(test_value(Qwen4ZeKernel::load(c,new_dir+"/dit_norm_pack/"+v,"dit_norm_pack")));
      Run r{v,test_value(ZeBatch::create(c,1))};
      test_ok(r.batch.add("norm",loaded.back().kernel,{m,1,1},{8,1,1},{new_stream,x,factors,got,u(m),u(hidden),u(0),u(hidden)}));
      test_ok(r.batch.prepare()); runs.push_back(std::move(r));
    }
    test_ok(c.copy(old_stream.mapped(),start.mapped(),start.size())); test_ok(runs[0].batch.run());
    const auto stream=read(c,old_stream,start.size()/4); auto truth=read(c,want,want.size()/4); clear_tail(truth,m,hidden);
    for (size_t i=1;i<runs.size();++i) for (int again=0;again<2;++again) {
      test_ok(c.copy(got.mapped(),std::vector<uint32_t>(got.size()/4,0x5a5a5a5a).data(),got.size()));
      test_ok(c.copy(new_stream.mapped(),std::vector<uint32_t>(new_stream.size()/4,0x5a5a5a5a).data(),new_stream.size()));
      test_ok(c.copy(new_stream.mapped(),start.mapped(),start.size())); test_ok(runs[i].batch.run());
      const auto sums=read(c,new_stream,new_stream.size()/4), seen=read(c,got,got.size()/4);
      compare(runs[i].name+" stream",sums,stream);
      auto old_order=convert_words<false>(seen,m,hidden); clear_tail(old_order,m,hidden); compare(runs[i].name+" words",old_order,truth);
      for (size_t j=want.size()/4;j<seen.size();++j) test_require(seen[j]==0x5a5a5a5a,"wrote past the end");
      for (size_t j=stream.size();j<sums.size();++j) test_require(sums[j]==0x5a5a5a5a,"wrote past the stream");
    }
    time_runs(runs,rounds);
  } else if (stage=="heads") {
    // q, k and v projections, norm, RoPE and the attention's order. SPLIT: a dispatch each for q, k and v.
    const Qwen4ZeKernel qkv=old_kernel("dit_qkv"), rope=test_value(Qwen4ZeKernel::load(c,new_dir+"/dit_rope/kernel","dit_rope"));
    const bool of_image=!getenv("CAUSAL"); const uint32_t heads=hidden/128, text=getenv("P")?atoi(getenv("P")):18, rows=3*hidden;
    const uint32_t columns=m%64?m:64, height=m/columns, query_tiles=(m+7)/8, groups=(m+15)/16;
    const auto x=upload(noise(size_t(m)*hidden)); const auto words=device(size_t(m16)*hidden/32*72);
    { auto b=test_value(ZeBatch::create(c,1)); test_ok(b.add("pack",pack.kernel,{m16,hidden/32,1},{8,1,1},{x,words,u(m),u(hidden),u(hidden),u(0)})); test_ok(b.prepare()); test_ok(b.run()); }
    const auto words2=upload(convert_words<true>(read(c,words,words.size()/4),m,hidden));
    std::vector<std::vector<uint64_t>> raw; std::vector<ZeBuffer> old_w, wide; std::vector<uint32_t> tiled, direct;
    for (int i=0;i<3;++i) {
      raw.push_back(q4k(hidden,hidden)); const Matrix w=matrix(raw.back(),hidden,hidden);
      old_w.push_back(upload(rows8(w))); wide.push_back(device(size_t(m)*hidden*4));
      const auto order=[](size_t r,size_t l) { return r*64+l; };
      const auto t=tiles64(w,order), d=tiles64(w,order,five?Nibbles::halves:Nibbles::direct); tiled.insert(tiled.end(),t.begin(),t.end()); direct.insert(direct.end(),d.begin(),d.end());
    }
    const auto new_w=upload(tiled), direct_w=upload(direct); auto both=noise(256); const auto norms=upload(both), norm_q=upload(std::vector<float>(both.begin(),both.begin()+128)), norm_k=upload(std::vector<float>(both.begin()+128,both.end()));
    const auto zeros=[&](size_t bytes) { return upload(std::vector<uint32_t>(bytes/4)); };
    const auto q=zeros(size_t(heads)*query_tiles*2048), k=zeros(size_t(heads)*groups*4096), v=zeros(k.size());
    const auto table=device(size_t(groups)*16384), new_q=device(size_t(heads)*groups*4096+256), new_keys=device(size_t(heads)*groups*8192+256);
    { Run r{"shipped",test_value(ZeBatch::create(c,4))};
      for (int i=0;i<3;++i) test_ok(r.batch.add("gemm",gemm.kernel,{(m+63)/64,hidden/16,1},{8,1,1},{words,old_w[i],wide[i],u(m),u(hidden),u(hidden),u(five)}));
      test_ok(r.batch.add("qkv",qkv.kernel,{m,heads,1},{8,1,1},{wide[0],wide[1],wide[2],norm_q,norm_k,q,k,v,u(hidden),u(query_tiles),u(groups*2),u(of_image),u(text),u(height),u(columns)}));
      test_ok(r.batch.prepare()); runs.push_back(std::move(r)); }
    // (sequence, row, column) a token, as dit_layout.cpp gives them: text counts up, a picture is centred after the text.
    std::vector<float> places(size_t(m)*3);
    for (uint32_t t=0;t<m;++t) {
      const float at[3]={float(of_image?text:t),of_image?float(t/columns)-float(height-height/2):float(t),of_image?float(t%columns)-float(columns-columns/2):float(t)};
      std::memcpy(places.data()+size_t(t)*3,at,12);
    }
    const auto positions=upload(places);
    { auto b=test_value(ZeBatch::create(c,1)); test_ok(b.add("rope",rope.kernel,{m,1,1},{8,1,1},{table,positions})); test_ok(b.prepare()); test_ok(b.run(true));
      std::printf("  table: %.2f ms, once a picture size\n",test_value(b.timings()).total_ms); }
    std::vector<Qwen4ZeKernel> loaded; loaded.reserve(variants.size());
    for (const auto& name:variants) {
      loaded.push_back(test_value(Qwen4ZeKernel::load(c,new_dir+"/"+head+"/"+name,head.c_str())));
      const uint32_t parts=getenv("SPLIT")?3:1; const bool packed=name.starts_with("u4")||name.starts_with("wide-unpack"); const auto& source=packed?direct:tiled; Run r{name,test_value(ZeBatch::create(c,parts))};
      for (uint32_t i=0;i<parts;++i) {
        const uint32_t n=rows/parts;
        if (parts>1) old_w.push_back(upload(std::vector<uint32_t>(source.begin()+source.size()/3*i,source.begin()+source.size()/3*(i+1))));
        test_ok(r.batch.add("heads",loaded.back().kernel,{std::min(8u,(m+63)/64),(n+1023)/1024,(m+511)/512},{512,1,1},{words2,parts>1?old_w.back():packed?direct_w:new_w,new_q,new_keys,table,norms,u(m),u(hidden),u(n),u(i*n)}));
      }
      test_ok(r.batch.prepare()); runs.push_back(std::move(r));
    }
    test_ok(runs[0].batch.run()); const auto all=[&](const ZeBuffer& b) { return read(c,b,b.size()/4); };
    const auto want_q=even_queries(all(q),heads,query_tiles), want_keys=key_stream(all(k),all(v),heads,groups);
    // Tokens past the end are zero of either sign.
    const auto settle=[](std::vector<uint32_t>& got, const std::vector<uint32_t>& want) { size_t signs=0; for (size_t i=0;i<want.size();++i) for (uint32_t h:{0u,16u}) if (((got[i]>>h)&0xffff)==0x8000 && !((want[i]>>h)&0xffff)) { got[i]&=~(0xffffu<<h); ++signs; } return signs; };
    for (size_t i=1;i<runs.size();++i) for (int again=0;again<2;++again) {
      for (const ZeBuffer* b:{&new_q,&new_keys}) test_ok(c.copy(b->mapped(),std::vector<uint32_t>(b->size()/4,0x5a5a5a5a).data(),b->size()));
      test_ok(runs[i].batch.run()); auto got_q=all(new_q), got_keys=all(new_keys);
      for (size_t j=want_q.size();j<got_q.size();++j) test_require(got_q[j]==0x5a5a5a5a,"wrote past the queries");
      for (size_t j=want_keys.size();j<got_keys.size();++j) test_require(got_keys[j]==0x5a5a5a5a,"wrote past the keys");
      const size_t signs=settle(got_q,want_q)+settle(got_keys,want_keys); if (signs) std::printf("  (%zu zeros with a minus sign, %u tokens missing)\n",signs,m16-m);
      compare(runs[i].name+" queries",got_q,want_q); compare(runs[i].name+" keys",got_keys,want_keys);
    }
    time_runs(runs,rounds);
  } else test_require(false,"unknown stage");
}
