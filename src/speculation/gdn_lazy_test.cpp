// Lazy state writes of one-token decoding (gdn_pending.hpp) against plain gdn, which writes the state after every
// token: outputs of every token, the state after settle(), a verify pass that takes over records still owed, and a
// replaced state after discard(). All bit for bit.
#include "core/test_support.hpp"
#include "runner/test_support.hpp"
#include "runner/weights.hpp"
#include "speculation/gdn_pending.hpp"
#include "ze/batch.hpp"

#include <cstring>
#include <filesystem>
#include <fstream>

using namespace zero;
namespace {
constexpr uint32_t keys=16, heads=32, width=128, layers=3, most=8;
constexpr size_t channels=size_t(2*keys+heads)*width, inner=size_t(heads)*width, state_floats=inner*width;

// A GGUF without tensors: the weight store only allocates the logs here.
std::string empty_gguf() {
  std::string out="GGUF";
  const uint32_t version=3;
  const uint64_t none=0;
  out.append(reinterpret_cast<const char*>(&version),4);
  out.append(reinterpret_cast<const char*>(&none),8);
  out.append(reinterpret_cast<const char*>(&none),8);
  out.resize((out.size()+31)/32*32,'\0');
  const auto path=(std::filesystem::temp_directory_path()/"zero_gdn_lazy_test.gguf").string();
  std::ofstream(path,std::ios::binary).write(out.data(),std::streamsize(out.size()));
  return path;
}

struct Layer {
  ZeBuffer dt,a,state,reference;
};
}

int main(int argc,char** argv) {
  test_require(argc==2,"usage: gdn_lazy_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const auto gdn=test_value(Qwen4ZeKernel::load(c,argv[1],"gdn"));
  const auto decode=test_value(Qwen4ZeKernel::load(c,argv[1],"gdn_decode"));
  const auto path=empty_gguf();
  auto file=test_value(GgufFile::open(path));
  std::filesystem::remove(path);
  auto weights=test_value(Qwen4ZeWeights::create(c,file,1u<<20));
  Qwen4Config config;
  config.key_heads=keys;
  config.value_heads=heads;
  config.state_size=width;
  config.layers=layers;
  auto pending=test_value(GdnPending::create(c,argv[1],*weights,config));

  std::mt19937 rng(5);
  const auto upload=[&](const auto& data) { return qwen4_test_upload(c,data); };
  const auto fill=[&](ZeBuffer& to,const std::vector<float>& from) { std::memcpy(to.mapped(),from.data(),from.size()*4); };
  std::vector<Layer> made;
  for (uint32_t l=0;l<layers;++l) {
    auto rates=qwen4_test_noise(rng,heads,2.f);
    for (auto& v:rates) v=-std::abs(v)-0.001f;
    const auto initial=qwen4_test_noise(rng,state_floats,0.3f);
    made.push_back({upload(qwen4_test_noise(rng,heads,1.f)),upload(rates),upload(initial),upload(initial)});
  }

  // One token's inputs, rewritten for every token; `pass` holds the up to `most` tokens of a verify pass.
  auto x=upload(std::vector<float>(channels)), alpha=upload(std::vector<float>(heads)), beta=upload(std::vector<float>(heads));
  auto step=upload(std::vector<uint32_t>{39,1,0,0});
  auto pass_x=upload(std::vector<float>(channels*most)), pass_alpha=upload(std::vector<float>(heads*most));
  auto pass_beta=upload(std::vector<float>(heads*most));
  auto pass_step=upload(std::vector<uint32_t>{39,1,0,0});
  auto y=upload(std::vector<float>(inner*layers)), want=upload(std::vector<float>(inner*layers));
  auto pass_y=upload(std::vector<float>(inner*most*layers)), pass_want=upload(std::vector<float>(inner*most*layers));

  auto one=test_value(ZeBatch::create(c,layers)), plain=test_value(ZeBatch::create(c,layers));
  auto verify=test_value(ZeBatch::create(c,layers)), verify_plain=test_value(ZeBatch::create(c,layers));
  const auto u=ZeArg::u32;
  for (uint32_t l=0;l<layers;++l) {
    Layer& s=made[l];
    const auto prefix="blk."+std::to_string(l)+".";
    const auto lazy=test_value(pending->lazy(prefix,{&s.dt,&s.a,&s.state}));
    test_ok(one.add("gdn_decode",decode.kernel,{width/64,heads,1},{128,1,1},
        {x,s.dt,s.a,ZeArg(y,l*inner*4),s.state,alpha,beta,step,lazy.log,lazy.pending}));
    test_ok(plain.add("gdn",gdn.kernel,{width/64,heads,1},{128,1,1},
        {x,s.dt,s.a,ZeArg(want,l*inner*4),s.reference,alpha,beta,step,u(heads),u(keys)}));
    test_ok(pending->record(verify,prefix,{&s.dt,&s.a,&s.state},
        {pass_x,ZeArg(pass_y,l*most*inner*4),pass_alpha,pass_beta,pass_step}));
    test_ok(verify_plain.add("gdn",gdn.kernel,{width/64,heads,1},{128,1,1},
        {pass_x,s.dt,s.a,ZeArg(pass_want,l*most*inner*4),s.reference,pass_alpha,pass_beta,pass_step,u(heads),u(keys)}));
  }
  for (auto* batch:{&one,&plain,&verify,&verify_plain}) test_ok(batch->prepare());

  uint32_t position=39;
  const auto same=[&](const void* got,const void* expected,size_t bytes,const std::string& what) {
    test_require(!std::memcmp(got,expected,bytes),what+" differs at position "+std::to_string(position));
  };
  const auto same_states=[&](const std::string& what) {
    for (uint32_t l=0;l<layers;++l)
      same(made[l].state.mapped(),made[l].reference.mapped(),state_floats*4,what+" state of layer "+std::to_string(l));
  };
  bool owed_seen=false;
  const auto token=[&](const std::string& what) {
    fill(x,qwen4_test_noise(rng,channels,0.2f));
    fill(alpha,qwen4_test_noise(rng,heads,position%3?2.f:40.f));
    fill(beta,qwen4_test_noise(rng,heads,4.f));
    step.data<uint32_t>()[0]=position;
    pending->before_decode(position);
    test_ok(one.run());
    pending->decoded();
    owed_seen=owed_seen || pending->owed();
    test_ok(plain.run());
    same(y.mapped(),want.mapped(),y.size(),what+" y");
    ++position;
  };

  // Every phase of the period in every layer, then the state on request.
  for (uint32_t t=0;t<3*GdnPending::period+1;++t) token("decode");
  test_require(owed_seen,"nothing was ever owed: the state was written every token");
  token("decode");
  test_ok(pending->settle());
  test_require(!pending->owed(),"settle() left records");
  same_states("settled");

  // A verify pass takes over, at every number of records left behind by decoding, and decoding goes on after it.
  for (uint32_t before=1;before<=GdnPending::period+1;++before) {
    for (uint32_t t=0;t<before;++t) token("before a pass");
    const uint32_t tokens=1+before%most, kept=1+(before*3)%tokens;
    fill(pass_x,qwen4_test_noise(rng,channels*most,0.2f));
    fill(pass_alpha,qwen4_test_noise(rng,heads*most,2.f));
    fill(pass_beta,qwen4_test_noise(rng,heads*most,4.f));
    pass_step.data<uint32_t>()[1]=tokens;
    // The reference wrote every token. Its outputs cover all tokens of the pass, its state the accepted ones alone.
    std::vector<std::vector<uint8_t>> saved;
    for (auto& s:made) {
      const auto* from=s.reference.data<uint8_t>();
      saved.emplace_back(from,from+s.reference.size());
    }
    test_ok(verify.run());
    pending->passed();
    test_ok(verify_plain.run());
    for (uint32_t l=0;l<layers;++l)
      same(pass_y.data<float>()+size_t(l)*most*inner,pass_want.data<float>()+size_t(l)*most*inner,size_t(tokens)*inner*4,
           "verify y of layer "+std::to_string(l));
    for (uint32_t l=0;l<layers;++l) std::memcpy(made[l].reference.mapped(),saved[l].data(),saved[l].size());
    pass_step.data<uint32_t>()[1]=kept;
    test_ok(verify_plain.run());
    pending->accept(kept);
    position+=kept;
    for (uint32_t t=0;t<GdnPending::period;++t) token("after a pass");
    test_ok(pending->settle());
    same_states("after a pass");
  }

  // A state that is replaced takes no record of the old one with it.
  for (uint32_t t=0;t<2;++t) token("before a replacement");
  for (auto& s:made) {
    const auto restored=qwen4_test_noise(rng,state_floats,0.3f);
    fill(s.state,restored);
    fill(s.reference,restored);
  }
  pending->discard();
  test_require(!pending->owed(),"discard() left records");
  for (uint32_t t=0;t<GdnPending::period+1;++t) token("after a replacement");
  test_ok(pending->settle());
  same_states("replaced");
}
