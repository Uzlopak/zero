// check KERNELS VARIANTS ROUNDS: the Q8_0 DiT kernels at the engine's shapes (4,096 tokens or T): all variants' bits against each
// other, and their times beside the Q4_K and Q5_K kernels. KERNELS is build/ze, VARIANTS holds <kernel>/<variant>/<kernel>.bin.
#include "qwen-image/dit_tiles.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/arena.hpp"
#include "ze/batch.hpp"
#include <algorithm>
#include <cstdio>
#include <cstdlib>
#include <sstream>
using namespace zero;
using namespace zero::qwen_image;
int main(int argc, char** argv) {
  test_require(argc==4,"check KERNELS VARIANTS ROUNDS");
  const std::string shipped=argv[1], studio=argv[2];
  const int rounds=atoi(argv[3]);
  const uint32_t m=getenv("T")?atoi(getenv("T")):4096, m16=(m+15)/16*16, hidden=4096, ffn=12288, eights=(m+511)/512, across=std::min(8u,(m+63)/64);
  auto context=test_value(ZeContext::create());
  auto arena=test_value(ZeArena::create(*context));
  std::mt19937 rng(5);
  // V: comma list of what to run; q4k and q5k are the shipped kernels.
  std::vector<std::string> kinds;
  { std::istringstream in(getenv("V")?getenv("V"):"q4k,q5k,bytes,wide-scales,scales-apart"); std::string kind; while (std::getline(in,kind,',')) kinds.push_back(kind); }
  const auto device=[&](size_t bytes) { return test_value(arena.take(bytes)); };
  const auto upload=[&](const auto& v) { auto b=device(v.size()*4); test_ok(context->copy(b.mapped(),v.data(),b.size())); return b; };
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  // Packed activations: 16 scales and 16 sums, then random bytes.
  const auto words=[&](uint32_t channels) {
    std::vector<uint32_t> v(size_t(m16)*channels/32*18);
    for (size_t i=0;i<v.size();++i) v[i]=i%288<32?std::bit_cast<uint32_t>(1e-4f*float(1+rng()%9)):uint32_t(rng());
    return upload(v);
  };
  const auto narrow=words(hidden), wide=words(ffn);
  const auto rope=upload(qwen4_test_noise(rng,size_t(m16)*256,1.0f)), norms=upload(qwen4_test_noise(rng,256,1.0f));
  struct Job { const char *family; uint32_t rows, columns, per; };
  for (const Job job:{Job{"dit_heads",3*hidden,hidden,1024},Job{"dit_proj",hidden,hidden,1024},Job{"dit_swiglu",2*ffn,hidden,1024},Job{"dit_proj",hidden,ffn,1024}}) {
    const std::string family=job.family;
    const bool heads=family=="dit_heads", gated=family=="dit_swiglu";
    struct Run { std::string name; ZeBatch batch; Qwen4ZeKernel kernel; ZeBuffer weights, out, keys; std::vector<double> ms; };
    std::vector<std::unique_ptr<Run>> runs;
    for (const std::string& kind:kinds) {
      const bool q8=kind.size()>3;
      if (gated && kind=="q5k") continue;
      const GgufType type=q8?GgufType::Q8_0:kind=="q5k"?GgufType::Q5_K:GgufType::Q4_K;
      rng.seed(9);
      const auto raw=q8?qwen4_test_blocks(rng,size_t(job.rows)*job.columns/32,34,{0},1e-4f)
                       :qwen4_test_blocks(rng,size_t(job.rows)*job.columns/256,type==GgufType::Q5_K?176:144,{0,2},1e-4f);
      const Matrix w{type,raw,job.rows,job.columns};
      const Matrix* parts[]={&w};
      const std::string name=family+(q8?"_q8":gated?"":"_"+kind);
      auto run=std::unique_ptr<Run>(new Run{kind,test_value(ZeBatch::create(*context,1)),
          test_value(Qwen4ZeKernel::load(*context,q8?studio+"/"+name+"/"+kind:shipped,name.c_str())),
          upload(test_value(gated?tile_gate_up(w):tile_weight(parts)).words),
          device(heads?size_t(m16)*8192:gated?size_t(m16)*ffn/32*72:size_t(m)*job.rows*4),device(heads?size_t(m16)*16384:64),{}});
      const ZeBuffer& from=job.columns==ffn?wide:narrow;
      const std::array<uint32_t,3> grid{across,(job.rows+job.per-1)/job.per,eights};
      if (heads) test_ok(run->batch.add(name,run->kernel.kernel,grid,{512,1,1},{from,run->weights,run->out,run->keys,rope,norms,u(m),u(job.columns),u(job.rows),u(0)}));
      else test_ok(run->batch.add(name,run->kernel.kernel,grid,{512,1,1},{from,run->weights,run->out,u(m),u(job.columns),u(job.rows)}));
      test_ok(run->batch.prepare());
      runs.push_back(std::move(run));
    }
    for (int r=0;r<=rounds;++r)
      for (size_t i=0;i<runs.size();++i) {
        Run& run=*runs[(i+r)%runs.size()];
        test_ok(run.batch.run(true));
        if (r) run.ms.push_back(test_value(run.batch.timings()).total_ms);
      }
    std::printf("%s, %u x %u, %u tokens\n",family.c_str(),job.rows,job.columns,m);
    std::vector<uint32_t> first;
    for (auto& run:runs) {
      std::ranges::sort(run->ms);
      std::printf("  %-12s %7.2f ms (%.2f-%.2f)",run->name.c_str(),run->ms[run->ms.size()/2],run->ms.front(),run->ms.back());
      if (run->name.size()>3) {
        std::vector<uint32_t> bits((run->out.size()+run->keys.size())/4);
        test_ok(context->copy(bits.data(),run->out.mapped(),run->out.size()));
        test_ok(context->copy(bits.data()+run->out.size()/4,run->keys.mapped(),run->keys.size()));
        if (first.empty()) first=std::move(bits);
        else std::printf("  %s",bits==first?"same bits":"DIFFERENT BITS");
      }
      std::printf("\n");
    }
  }
}
