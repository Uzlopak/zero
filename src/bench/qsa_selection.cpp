// Alternate the installed selector and an isolated candidate on identical
// device inputs. This is a dispatch diagnostic, separate from zero bench.
#include "layers/attn.hpp"
#include "reference/qsa.hpp"
#include <iostream>
#include <random>

namespace {
using namespace zero;
constexpr uint32_t blocks=512, width=qwen4_qsa_row(blocks);
constexpr Qwen4QsaShape shape{4,128,4,blocks,64,10000,1e-6f};

template<class T>
[[nodiscard]] Result<ZeBuffer> upload(ZeContext& ctx,const std::vector<T>& data) {
  ZERO_ASSIGN(buf,ZeBuffer::create(ctx,data.size()*sizeof(T),ZeMemory::device_unfilled));
  ZERO_CHECK(ctx.copy(buf.mapped(),data.data(),buf.size()));
  return buf;
}

[[nodiscard]] Status compare(ZeContext& ctx,ZeKernel& base,ZeKernel& trial,uint32_t length,
                             uint32_t rows,uint32_t distribution) {
  const uint32_t stride=length/shape.pool;
  std::mt19937 rng(31);
  constexpr uint32_t poison=0xcacacaca;
  std::vector<float> scores(stride*rows);
  std::vector<uint32_t> steps(rows*4),expected(width*rows+32,poison);
  for (uint32_t t=0;t<rows;++t) {
    const uint32_t pos=length-1-t%shape.pool;
    steps[4*t]=pos;
    auto span=std::span(scores).subspan(t*stride,(pos+1)/shape.pool);
    for (auto& x:span) {
      if (!distribution) x=float(rng()%1000000)/32768;
      else x=distribution==1?1.f:float(rng()%8);
    }
    if (distribution==2) { span[0]=-0.f; span[1]=NAN; span[2]=INFINITY; }
    ZERO_ASSIGN(cells,qwen4_qsa_cells(span,pos,shape));
    expected[t*width]=uint32_t(cells.size());
    std::copy(cells.begin(),cells.end(),expected.begin()+t*width+1);
  }
  ZERO_ASSIGN(input,upload(ctx,scores));
  ZERO_ASSIGN(step,upload(ctx,steps));
  std::vector<uint32_t> host(expected.size(),poison);
  ZERO_ASSIGN(a,upload(ctx,host));
  ZERO_ASSIGN(b,upload(ctx,host));
  const auto u=ZeArg::u32;
  constexpr unsigned repeats=4, pairs=6;
  ZERO_ASSIGN(before,ZeBatch::create(ctx,repeats));
  ZERO_ASSIGN(after,ZeBatch::create(ctx,repeats));
  for (bool candidate:{false,true}) {
    auto& batch=candidate?after:before;
    auto& dest=candidate?b:a;
    for (unsigned i=0;i<repeats;++i)
      ZERO_CHECK(batch.add("select",candidate?trial:base,{rows,1,1},{128,1,1},
                           {input,dest,step,u(blocks),u(stride),u(width)}));
    ZERO_CHECK(batch.prepare());
    ZERO_CHECK(batch.run(true));
    ZERO_CHECK(ctx.copy(host.data(),dest.mapped(),dest.size()));
    if (host!=expected) return failure(std::string(candidate?"trial":"baseline")+
        " changed QSA cells or guard at length "+std::to_string(length));
  }
  std::array<std::vector<double>,2> times;
  for (unsigned r=0;r<pairs;++r) for (unsigned arm:{r%2,1-r%2}) {
    auto& batch=arm?after:before;
    ZERO_CHECK(batch.run(true));
    ZERO_ASSIGN(t,batch.timings());
    for (auto ms:t.dispatch_ms) times[arm].push_back(ms*1000);
  }
  for (auto& v:times) {
    if (v.size()!=repeats*pairs) return failure("missing QSA timestamps");
    std::sort(v.begin(),v.end());
  }
  constexpr size_t mid=repeats*pairs/2;
  const double old_us=times[0][mid],new_us=times[1][mid];
  if (old_us<=0) return failure("invalid QSA baseline time");
  std::cout<<length<<','<<rows<<','<<distribution<<','<<old_us<<','<<new_us<<','<<100*(new_us/old_us-1)<<'\n';
  return {};
}

[[nodiscard]] Status run(int argc,char** argv) {
  if (argc!=3) return failure("usage: qsa_selection_bench BASE_KERNELS TRIAL_KERNELS");
  ZERO_ASSIGN(ctx,ZeContext::create());
  ZERO_ASSIGN(base,Qwen4ZeKernel::load(*ctx,argv[1],"qsa_select"));
  ZERO_ASSIGN(trial,Qwen4ZeKernel::load(*ctx,argv[2],"qsa_select"));
  const auto& info=trial.kernel.info();
  if (info.spill_bytes || info.private_bytes) return failure("selector uses scratch");
  std::cerr<<info.registers<<" GRF, "<<info.local_bytes<<" bytes SLM\n";
  std::cout<<"length,rows,distribution,base_us,trial_us,change_pct\n";
  for (uint32_t length:{2048u,4096u,8192u,16384u,24576u,65536u,131072u,262144u})
    for (uint32_t rows=1;rows<=8;++rows)
      for (uint32_t kind=0;kind<3;++kind)
        ZERO_CHECK(compare(*ctx,base.kernel,trial.kernel,length,rows,kind));
  return {};
}
}
int main(int argc,char** argv) {
  const auto status=run(argc,argv);
  if (!status) std::cerr<<status.error().message<<'\n';
  return status?0:1;
}
