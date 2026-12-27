// Bits of a lazy-state gdn_decode against gdn, which writes the state every token, one layer, token by token. Not part
// of the build. Usage: check SHIPPED_DIR LAZY_DIR [alone]
//   SHIPPED_DIR holds gdn.bin and gdn_replay.bin, LAZY_DIR a lazy gdn_decode.bin (build/ze is both). `alone` runs one short
//   sequence first and stops: for a kernel that has not run before.
// Checked, for every period N (the state goes to memory every Nth token) and both log halves: y of every token, the
// state after every storing token, the state after gdn_replay settles what is owed, a verify pass (gdn_replay) that
// takes over with records owed, a step of 0 tokens, the guards, and all of it with the state or the log across a
// 4 GiB address boundary.
// Build (from build/): g++ -O2 -std=gnu++23 -fno-exceptions -I../src ../studio/gdn_decode/lazy/check.cpp -o OUT \
//   libqwen4_reference.a libzero_ze.a libreference_ops.a libzero_core.a libzero_jinja.a libjinja_template_json_writer.a \
//   libsimdjson.a librapidyaml.a -ldl -lze_loader
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include "ze/boundary.hpp"

#include <cstdio>
#include <memory>
using namespace zero;

namespace {
constexpr uint32_t H=32, K=16, W=128, rows=H*W;
constexpr size_t state_floats=size_t(rows)*W, x_floats=(2*K+H)*W, log_floats=2*8*H*272, guard=64;

struct Token { ZeBuffer x,alpha,beta; };
struct Sim {
  ZeContext& c;
  const Qwen4ZeKernel &ref,&lazy,&replay;
  ZeBuffer dt,a,step,idle,zero;
  std::vector<Token> tokens;
  std::vector<float> initial;
  ZeBuffer ref_state,ref_y;
  // The lazy side's buffers, moved across a 4 GiB boundary by the caller.
  const ZeBuffer* state=nullptr;
  const ZeBuffer* log=nullptr;
  ZeBuffer y,pending,replay_y;
  uint32_t owed=0,half=0;
  size_t checks=0;

  void upload(const ZeBuffer& to,const std::vector<float>& from) { test_ok(c.copy(to.data<char>(),from.data(),from.size()*4)); }
  void word(const ZeBuffer& to,uint32_t a0,uint32_t b,uint32_t d) {
    const uint32_t v[4]{a0,b,d,0};
    test_ok(c.copy(to.data<char>(),v,16));
  }
  void run(const Qwen4ZeKernel& kernel,const char* name,std::initializer_list<ZeArg> args,uint32_t groups) {
    auto batch=test_value(ZeBatch::create(c,1));
    test_ok(batch.add(name,kernel.kernel,{groups,H,1},{128,1,1},args));
    test_ok(batch.prepare());
    test_ok(batch.run());
  }
  void same(const ZeBuffer& got,const ZeBuffer& want,size_t floats,const std::string& what) {
    const auto g=qwen4_test_read(c,got), w=qwen4_test_read(c,want);
    for (size_t i=0;i<floats;++i) test_require(g[i]==w[i],what+": differs at "+std::to_string(i));
    ++checks;
  }
  void zeros(const ZeBuffer& b,size_t from,const std::string& what) {
    const auto v=qwen4_test_read(c,b);
    for (size_t i=from;i<v.size();++i) test_require(v[i]==0,what+": guard written at "+std::to_string(i));
    ++checks;
  }
  void start(uint32_t side) {
    upload(ref_state,initial);
    upload(*state,initial);
    test_ok(c.fill_zero(log->data<char>(),log->size()));
    test_ok(c.fill_zero(y.data<char>(),y.size()));
    test_ok(c.fill_zero(ref_y.data<char>(),ref_y.size()));
    owed=0;
    half=side;
  }
  void reference(uint32_t t) {
    const Token& tok=tokens[t];
    run(ref,"gdn",{tok.x,dt,a,ref_y,ref_state,tok.alpha,tok.beta,step,ZeArg::u32(H),ZeArg::u32(K)},2);
  }
  // One token of each; the lazy one stores its state when `period` tokens are owed with this one.
  void decode(uint32_t t,uint32_t period,const std::string& what) {
    const Token& tok=tokens[t];
    reference(t);
    const bool store=owed+1>=period;
    word(pending,owed,half,store);
    run(lazy,"gdn_decode",{tok.x,dt,a,y,*state,tok.alpha,tok.beta,step,*log,pending},2);
    same(y,ref_y,rows,what+" y");
    zeros(y,rows,what+" y");
    if (store) {
      same(*state,ref_state,state_floats,what+" state");
      owed=0;
    } else
      ++owed;
  }
  void replay_run(const ZeBuffer& x,const ZeBuffer& alpha,const ZeBuffer& beta,const ZeBuffer& st,const ZeBuffer& out) {
    word(pending,owed,half,0);
    run(replay,"gdn_replay",{x,dt,a,out,*state,alpha,beta,*log,st,pending,ZeArg::u32(H),ZeArg::u32(K)},2);
  }
  void settle(const std::string& what) {
    if (!owed) return;
    const Token& tok=tokens[0];  // without tokens the kernel reads none of these
    replay_run(tok.x,tok.alpha,tok.beta,idle,replay_y);
    owed=0;
    same(*state,ref_state,state_floats,what+" settled state");
  }
};
}

int main(int argc,char** argv) {
  test_require(argc>=3,"usage: check SHIPPED_DIR LAZY_DIR [alone]");
  const bool alone=argc>3;
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const auto ref=test_value(Qwen4ZeKernel::load(c,argv[1],"gdn"));
  const auto replay=test_value(Qwen4ZeKernel::load(c,argv[1],"gdn_replay"));
  const auto lazy=test_value(Qwen4ZeKernel::load(c,argv[2],"gdn_decode"));
  std::mt19937 rng(11);
  const auto device=[&](size_t floats) { return qwen4_test_device(c,floats*4); };
  const auto noise=[&](size_t n,float scale) {
    const auto v=qwen4_test_noise(rng,n,scale);
    auto b=device(n);
    test_ok(c.copy(b.data<char>(),v.data(),n*4));
    return b;
  };
  auto rates=qwen4_test_noise(rng,H,2.f);
  for (auto& v:rates) v=-std::abs(v)-.001f;
  auto a=device(H);
  test_ok(c.copy(a.data<char>(),rates.data(),H*4));
  Sim sim{c,ref,lazy,replay,noise(H,1.f),std::move(a),qwen4_test_upload(c,std::vector<uint32_t>{39,1,0,0}),
          qwen4_test_upload(c,std::vector<uint32_t>{39,0,0,0}),qwen4_test_upload(c,std::vector<uint32_t>{39,0,0,0}),
          {},{},device(state_floats),device(rows+guard),nullptr,nullptr,device(rows+guard),
          qwen4_test_device(c,16),device(rows*9+guard)};
  sim.initial=qwen4_test_noise(rng,state_floats,.3f);
  // Gates across every branch of the softplus: near 0, far below (e rounds away) and above 20.
  for (uint32_t t=0;t<24;++t)
    sim.tokens.push_back({noise(x_floats,t%5==4?3.f:.2f),noise(H,t%3==0?40.f:t%3==1?2.f:.001f),noise(H,4.f)});
  const auto state=device(state_floats+guard), log=device(log_floats+guard);
  sim.state=&state;
  sim.log=&log;

  if (alone) {
    sim.start(0);
    for (uint32_t t=0;t<4;++t) sim.decode(t,3,"alone token "+std::to_string(t));
    sim.settle("alone");
    std::printf("alone: %zu checks\n",sim.checks);
    return 0;
  }
  for (uint32_t side=0;side<2;++side)
    for (uint32_t period=1;period<=9;++period) {
      const std::string name="N="+std::to_string(period)+" half "+std::to_string(side);
      sim.start(side);
      const uint32_t tokens=2*period+1>24?24:2*period+1;
      for (uint32_t t=0;t<tokens;++t) sim.decode(t,period,name+" token "+std::to_string(t));
      sim.settle(name);
      sim.zeros(state,state_floats,name+" state");
      sim.zeros(log,log_floats,name+" log");
    }
  // A verify pass takes over while records are owed: it applies them, stores, and computes its own tokens.
  for (uint32_t owed=1;owed<=8;++owed) {
    const std::string name="replay takes over, owed "+std::to_string(owed);
    sim.start(owed&1);
    for (uint32_t t=0;t<owed;++t) sim.decode(t,9,name+" token "+std::to_string(t));
    test_require(sim.owed==owed,"owed");
    const Token& tok=sim.tokens[owed];
    const auto step=qwen4_test_upload(c,std::vector<uint32_t>{39,1,0,0});
    sim.replay_run(tok.x,tok.alpha,tok.beta,step,sim.replay_y);
    sim.same(*sim.state,sim.ref_state,state_floats,name+" state");
    sim.reference(owed);
    sim.same(sim.replay_y,sim.ref_y,rows,name+" y");
  }
  // A step of 0 tokens with records owed changes nothing.
  {
    sim.start(0);
    for (uint32_t t=0;t<3;++t) sim.decode(t,4,"zero step token "+std::to_string(t));
    const auto before=qwen4_test_read(c,*sim.state), records=qwen4_test_read(c,*sim.log), out=qwen4_test_read(c,sim.y);
    for (uint32_t store=0;store<2;++store) {
      sim.word(sim.pending,sim.owed,0,store);
      const Token& tok=sim.tokens[5];
      sim.run(lazy,"gdn_decode",{tok.x,sim.dt,sim.a,sim.y,*sim.state,tok.alpha,tok.beta,sim.zero,*sim.log,sim.pending},2);
      test_require(before==qwen4_test_read(c,*sim.state) && records==qwen4_test_read(c,*sim.log) &&
                   out==qwen4_test_read(c,sim.y),"a step of 0 tokens wrote something");
      ++sim.checks;
    }
  }
  std::printf("plain: %zu checks passed\n",sim.checks);

  // The log, then the state, across a 4 GiB address boundary, at places each 64-bit add of the kernel can cross.
  size_t crossed=0;
  for (const size_t below:{size_t(256),size_t(512),size_t(768),size_t(1024),size_t(1280),size_t(4608),size_t(34816-256),
                           size_t(34816),size_t(34816+256),size_t(34816+768),size_t(2*34816+512),size_t(3*34816+1024),
                           size_t(8*34816+256),size_t(9*34816+768),size_t(17408),size_t(17664)}) {
    const size_t at=below/256*256;
    auto moved=test_value(ZeBoundaryMemory::create(c,(log_floats+guard)*4,at));
    sim.log=&moved->buffer();
    for (uint32_t side=0;side<2;++side) {
      const std::string name="log boundary at "+std::to_string(at)+" half "+std::to_string(side);
      sim.start(side);
      for (uint32_t t=0;t<7;++t) sim.decode(t,5,name+" token "+std::to_string(t));
      sim.settle(name);
    }
    ++crossed;
  }
  sim.log=&log;
  for (const size_t below:{size_t(256),size_t(2048),size_t(65536),size_t(65536+1024),state_floats*2,state_floats*4-256}) {
    auto moved=test_value(ZeBoundaryMemory::create(c,(state_floats+guard)*4,below/256*256));
    sim.state=&moved->buffer();
    const std::string name="state boundary at "+std::to_string(below);
    sim.start(0);
    for (uint32_t t=0;t<4;++t) sim.decode(t,3,name+" token "+std::to_string(t));
    sim.settle(name);
    ++crossed;
  }
  std::printf("across 4 GiB: %zu places passed; %zu checks in all\n",crossed,sim.checks);
}
