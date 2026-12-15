// Token-grid selection must preserve every scalar row's state, partials and draw.
#include "cli/model_sampler.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <array>
#include <bit>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: qwen4_verify_selection_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto greedy=test_value(Qwen4ZeKernel::load(*context,argv[1],"greedy"));
  auto sample=test_value(Qwen4ZeKernel::load(*context,argv[1],"sample"));
  for(const auto* kernel:{&greedy.kernel,&sample.kernel})
    test_require(kernel->info().subgroup_size==8 && kernel->info().registers==128 &&
        !kernel->info().spill_bytes && !kernel->info().private_bytes,"selection resource regression");
  constexpr uint32_t guard=0x5ac0de00u, pad=16;
  enum Field { partials,state,masses,result,fields };
  const auto u=[](uint32_t x){return ZeArg::u32(x);};
  const auto upload=[&](const auto& values) {
    auto b=test_value(ZeBuffer::create(*context,values.size()*sizeof(values[0]),ZeMemory::device));
    test_ok(context->copy(b.mapped(),values.data(),b.size()));
    return b;
  };
  const auto read=[&](const ZeBuffer& b) {
    auto host=test_value(ZeBuffer::create(*context,b.size()));
    test_ok(context->copy(host.mapped(),b.mapped(),b.size()));
    std::vector<uint32_t> v(b.size()/4);
    std::memcpy(v.data(),host.mapped(),b.size());
    return v;
  };
  std::mt19937 rng(291);
  for(const uint32_t vocab:{1u,37u,1025u,4097u,65017u,248320u})
  for(const uint32_t rows:{1u,2u,3u,4u,8u}) {
    const uint32_t tiles=(vocab-1)/1024+1, chunks=(vocab-1)/kSampleChunk+1;
    auto scores=qwen4_test_noise(rng,size_t(rows)*vocab,12.f);
    std::vector<SampleParams> params;
    for(uint32_t t=0;t<rows;++t) {
      auto row=std::span(scores).subspan(size_t(t)*vocab,vocab);
      if(t==1) std::fill(row.begin(),row.end(),-INFINITY);
      if(t==2) row[vocab/2]=NAN;
      if(t==3) row[vocab/2]=INFINITY;
      if(t==4) std::fill(row.begin(),row.end(),-0.f);
      if(t==5) {row.front()=20.f;row.back()=20.f;}
      if(t==6) for(size_t i=0;i<row.size();i+=17) row[i]=-INFINITY;
      params.push_back(test_value(sample_params(t%3==0?0.001:t%3==1?0.7:100.,
          t%3==0?1.:t%3==1?0.9:0.05,t%3==0?0.:t%3==1?0.5:0x1.fffffffffffffp-1)));
    }
    auto logits=upload(scores), draws=upload(params);
    const std::array<size_t,fields> stride{tiles*2,16,chunks*kSampleBins,4};
    std::array<ZeBuffer,fields> scalar,grid;
    for(auto* arm:{&scalar,&grid})
      for(uint32_t f=0;f<fields;++f)
        (*arm)[f]=upload(std::vector<uint32_t>(rows*stride[f]+2*pad,guard));
    const auto at=[&](const auto& arm,Field f,uint32_t t=0) {return ZeArg(arm[f],(pad+t*stride[f])*4);};
    auto scalar_gate=test_value(ZeGate::create(*context,false,16*rows));
    auto grid_gate=test_value(ZeGate::create(*context));
    auto individual=test_value(ZeBatch::create(*context,18*rows));
    auto together=test_value(ZeBatch::create(*context,18));
    for(uint32_t pass=0;pass<2;++pass) {
      for(uint32_t t=0;t<rows;++t)
        test_ok(individual.add("greedy",greedy.kernel,{pass?1:tiles,1,1},{128,1,1},
            {ZeArg(logits,size_t(t)*vocab*4),at(scalar,partials,t),at(scalar,state,t),u(vocab),u(pass),u(tiles)},t+1==rows));
      test_ok(together.add("greedy",greedy.kernel,{pass?1:tiles,rows,1},{128,1,1},
          {logits,at(grid,partials),at(grid,state),u(vocab),u(pass),u(tiles)}));
    }
    individual.set_gate(&scalar_gate);together.set_gate(&grid_gate);
    const auto pass=[&](uint32_t mode,uint32_t groups) {
      for(uint32_t t=0;t<rows;++t)
        test_ok(individual.add("sample",sample.kernel,{groups,1,1},{128,1,1},
            {ZeArg(logits,size_t(t)*vocab*4),at(scalar,state,t),at(scalar,masses,t),ZeArg(draws,t*16),
             at(scalar,result,t),u(vocab),u(mode)},t+1==rows));
      test_ok(together.add("sample",sample.kernel,{groups,rows,1},{128,1,1},
          {logits,at(grid,state),at(grid,masses),draws,at(grid,result),u(vocab),u(mode)}));
    };
    pass(0,1);
    for(uint32_t r=0;r<6;++r){pass(1,chunks);pass(2,1);}
    pass(3,chunks);pass(4,1);pass(5,1);
    test_require(together.size()==18 && individual.size()==18*rows,"unexpected selection dispatch count");
    test_ok(individual.prepare());test_ok(together.prepare());
    // Replay the same recorded indirect launches, closing and reopening the sampling gate.
    for(const bool sampling:{true,false,true}) {
      for(auto* arm:{&scalar,&grid})for(uint32_t f=0;f<fields;++f) {
        std::vector<uint32_t> initial((*arm)[f].size()/4,guard);
        test_ok(context->copy((*arm)[f].mapped(),initial.data(),(*arm)[f].size()));
      }
      if(sampling){test_ok(scalar_gate.open());test_ok(grid_gate.open());}else{test_ok(scalar_gate.close());test_ok(grid_gate.close());}
      test_ok(individual.run());test_ok(together.run());
      for(uint32_t f=0;f<fields;++f) {
        const auto want=read(scalar[f]), got=read(grid[f]);
        const auto mismatch=std::mismatch(want.begin(),want.end(),got.begin()).first-want.begin();
        test_require(want==got,"token-grid selection differs: vocab="+std::to_string(vocab)+
            " rows="+std::to_string(rows)+" field="+std::to_string(f)+" word="+std::to_string(mismatch)+
            (mismatch<ptrdiff_t(want.size())?" want="+std::to_string(want[size_t(mismatch)])+
             " got="+std::to_string(got[size_t(mismatch)]):""));
        for(uint32_t g=0;g<pad;++g)
          test_require(got[g]==guard && got[got.size()-1-g]==guard,"selection crossed buffer guard");
        if(f==state || f==result)
          for(uint32_t t=0;t<rows;++t)for(size_t i=f==state?(sampling?9:1):sampling?1:0;i<stride[f];++i)
            test_require(got[pad+t*stride[f]+i]==guard,"selection crossed row guard");
      }
      const auto choices=read(grid[state]);
      for(uint32_t t=0;t<rows;++t) {
        int32_t best=-1;float peak=-INFINITY;bool poisoned=false;
        for(uint32_t i=0;i<vocab;++i) {
          const float x=scores[size_t(t)*vocab+i];
          if(std::isnan(x) || x==INFINITY) poisoned=true;
          if(x>peak){peak=x;best=int32_t(i);}
        }
        test_require(int32_t(choices[pad+t*16])==(poisoned?-1:best),"greedy disagrees with CPU oracle");
      }
    }
  }
}
