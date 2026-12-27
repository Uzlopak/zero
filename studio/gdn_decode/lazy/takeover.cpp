// Records written by gdn_replay (a verify pass) read by the lazy gdn_decode, and the two alternating as drafting would.
// Reference: the shipped gdn_decode, token by token. Usage: takeover SHIPPED_DIR LAZY_DIR ROUNDS
// check.cpp covers the other direction (gdn_replay reads what the lazy decode wrote). Not part of the build.
// Build (from build/): g++ -O2 -std=gnu++23 -fno-exceptions -I../src ../studio/gdn_decode/lazy/takeover.cpp -o OUT \
//   libqwen4_reference.a libzero_ze.a libreference_ops.a libzero_core.a libzero_jinja.a libjinja_template_json_writer.a \
//   libsimdjson.a librapidyaml.a -ldl -lze_loader
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include <charconv>
#include <cstdio>
#include <cstring>
using namespace zero;

int main(int argc,char** argv) {
  test_require(argc==4,"usage: takeover SHIPPED_DIR LAZY_DIR ROUNDS");
  constexpr uint32_t H=32,K=16,W=128,rows=H*W,pool=16;
  constexpr size_t state_floats=size_t(rows)*W,x_floats=(2*K+H)*W,log_floats=2*8*H*272;
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const auto ref=test_value(Qwen4ZeKernel::load(c,argv[1],"gdn"));
  const auto replay=test_value(Qwen4ZeKernel::load(c,argv[1],"gdn_replay"));
  const auto lazy=test_value(Qwen4ZeKernel::load(c,argv[2],"gdn_decode"));
  std::mt19937 rng(23);
  const auto device=[&](size_t floats) { return qwen4_test_device(c,floats*4); };
  const auto upload=[&](const ZeBuffer& to,const std::vector<float>& from,size_t at=0) {
    test_ok(c.copy(to.data<char>()+at*4,from.data(),from.size()*4));
  };
  std::vector<std::vector<float>> xs,alphas,betas;
  for (uint32_t t=0;t<pool;++t) {
    xs.push_back(qwen4_test_noise(rng,x_floats,t%5==4?3.f:.2f));
    alphas.push_back(qwen4_test_noise(rng,H,t%3==0?40.f:t%3==1?2.f:.001f));
    betas.push_back(qwen4_test_noise(rng,H,4.f));
  }
  auto rates=qwen4_test_noise(rng,H,2.f);
  for (auto& v:rates) v=-std::abs(v)-.001f;
  const auto dtv=qwen4_test_noise(rng,H,1.f);
  auto dt=device(H),a=device(H);
  upload(dt,dtv);
  upload(a,rates);
  auto x=device(x_floats*8),alpha=device(H*8),beta=device(H*8),y=device(rows*8),ref_y=device(rows);
  auto state=device(state_floats),ref_state=device(state_floats),log=device(log_floats);
  auto step=qwen4_test_device(c,16),word=qwen4_test_device(c,16);
  const auto set=[&](const ZeBuffer& to,uint32_t a0,uint32_t b,uint32_t d) {
    const uint32_t v[4]{a0,b,d,0};
    test_ok(c.copy(to.data<char>(),v,16));
  };
  const auto run=[&](const Qwen4ZeKernel& kernel,const char* name,std::initializer_list<ZeArg> args) {
    auto batch=test_value(ZeBatch::create(c,1));
    test_ok(batch.add(name,kernel.kernel,{2,H,1},{128,1,1},args));
    test_ok(batch.prepare());
    test_ok(batch.run());
  };
  const auto bits=[&](const ZeBuffer& got,size_t got_at,const ZeBuffer& want,size_t floats,const std::string& what) {
    const auto g=qwen4_test_read(c,got),w=qwen4_test_read(c,want);
    test_require(std::memcmp(g.data()+got_at,w.data(),floats*4)==0,what);
  };
  const auto reference=[&](uint32_t t) {
    upload(x,xs[t]);
    upload(alpha,alphas[t]);
    upload(beta,betas[t]);
    set(step,39,1,0);
    // The step buffer is {position, count}: set() writes words 0..2.
    run(ref,"gdn",{x,dt,a,ref_y,ref_state,alpha,beta,step,ZeArg::u32(H),ZeArg::u32(K)});
  };
  int rounds=0;
  std::from_chars(argv[3],argv[3]+std::strlen(argv[3]),rounds);
  size_t checks=0,verify_read=0;
  uint32_t longest=0;
  for (int round=0;round<rounds;++round) {
    const auto initial=qwen4_test_noise(rng,state_floats,.3f);
    upload(state,initial);
    upload(ref_state,initial);
    test_ok(c.fill_zero(log.data<char>(),log.size()));
    uint32_t owed=0,half=rng()&1;
    for (int op=0;op<8;++op) {
      const std::string what="round "+std::to_string(round)+" op "+std::to_string(op);
      if (rng()%2==0) {  // a verify pass of m tokens, k accepted
        const uint32_t m=1+rng()%8,k=1+rng()%m;
        std::vector<uint32_t> ids;
        for (uint32_t t=0;t<m;++t) {
          ids.push_back(rng()%pool);
          upload(x,xs[ids[t]],t*x_floats);
          upload(alpha,alphas[ids[t]],t*H);
          upload(beta,betas[ids[t]],t*H);
        }
        set(step,39,m,0);
        set(word,owed,half,0);
        run(replay,"gdn_replay",{x,dt,a,y,state,alpha,beta,log,step,word,ZeArg::u32(H),ZeArg::u32(K)});
        if (owed) bits(state,0,ref_state,state_floats,what+" state after replay");
        const auto all=qwen4_test_read(c,y);
        for (uint32_t t=0;t<k;++t) {
          reference(ids[t]);
          const auto w=qwen4_test_read(c,ref_y);
          test_require(std::memcmp(all.data()+size_t(t)*rows,w.data(),rows*4)==0,what+" replay y");
          ++checks;
        }
        owed=k;
        half^=1;
        continue;
      }
      // Decode steps, the state stored once N tokens are owed.
      const uint32_t n=1+rng()%9,count=1+rng()%10;
      for (uint32_t s=0;s<count;++s) {
        const uint32_t id=rng()%pool;
        reference(id);
        const bool store=owed+1>=n;
        set(step,39,1,0);
        set(word,owed,half,store);
        run(lazy,"gdn_decode",{x,dt,a,y,state,alpha,beta,step,log,word});
        longest=std::max(longest,owed);
        verify_read+=owed!=0;
        bits(y,0,ref_y,rows,what+" decode y, owed "+std::to_string(owed)+" N "+std::to_string(n));
        ++checks;
        if (store) {
          bits(state,0,ref_state,state_floats,what+" state, owed "+std::to_string(owed));
          owed=0;
          ++checks;
        } else
          ++owed;
      }
    }
  }
  std::printf("takeover: %zu checks passed, %zu decode steps with records owed, longest %u\n",checks,verify_read,longest);
}
