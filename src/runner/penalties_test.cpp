#include "runner/penalties.hpp"
#include "runner/test_support.hpp"
#include <algorithm>
#include <bit>
#include <limits>

using namespace zero;
namespace {
float reference(float x, uint32_t id, std::span<const uint32_t> history, PenaltyParams p) {
  if(p.repeat_last_n>=0) history=history.last(std::min(history.size(),size_t(p.repeat_last_n)));
  const auto count=std::ranges::count(history,id);
  if (!count || !std::isfinite(x)) return x;
  const float scaled=x>0?x/p.repeat_penalty:x*p.repeat_penalty;
  volatile float frequency=float(count)*p.frequency_penalty;
  const float score=(scaled-p.presence_penalty)-frequency;
  return std::isfinite(score)?score:INFINITY;
}
}
int main(int argc,char** argv) {
  test_require(argc==2,"usage: penalties_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  constexpr uint32_t vocab=1031, rows=3;
  auto gpu=test_value(Qwen4Penalties::create(*context,argv[1],vocab,8192,rows));
  const auto& info=gpu->info();
  test_require(!info.spill_bytes && !info.private_bytes && info.subgroup_size==8 && info.registers==128,
               "penalty kernel resource regression");
  auto logits=test_value(ZeBuffer::create(*context,rows*vocab*4,ZeMemory::device));
  auto partials=test_value(ZeBuffer::create(*context,rows*2*8,ZeMemory::device));
  auto picks=test_value(ZeBuffer::create(*context,rows*64));
  std::optional<ZeBatch> batch;
  std::vector<uint32_t> history{0,1,0,2,3,1024};
  std::vector<float> raw(vocab*rows,-10),got(raw.size()),saved(raw.size());
  for(uint32_t r=0;r<rows;++r) {
    auto* row=raw.data()+r*vocab;
    row[0]=4;row[1]=-2;row[2]=0;row[3]=1.5f;row[1024]=-INFINITY;
  }
  auto check=[&](PenaltyParams p) {
    test_ok(context->copy(logits.mapped(),raw.data(),logits.size()));
    test_ok(gpu->update(history,rows,p));
    test_ok(gpu->prepare(batch,logits,partials,picks,rows));
    test_ok(batch->run());
    test_ok(context->copy(got.data(),logits.mapped(),logits.size()));
    test_ok(context->copy(saved.data(),gpu->original().mapped(),logits.size()));
    test_require(!std::memcmp(saved.data(),raw.data(),logits.size()),"preserve raw logits");
    for(uint32_t row=0;row<rows;++row) {
      auto prefix=std::span(history).first(history.size()-rows+row+1);
      uint32_t best=0;
      bool invalid=false;
      for(uint32_t id=0;id<vocab;++id) {
        const auto i=row*vocab+id;
        const float want=reference(raw[i],id,prefix,p);
        test_require(std::bit_cast<uint32_t>(want)==std::bit_cast<uint32_t>(got[i]),
            "penalty mismatch at "+std::to_string(i)+" got "+std::to_string(got[i])+" want "+std::to_string(want));
        invalid|=std::isnan(want)||want==INFINITY;
        if(want>got[row*vocab+best]) best=id;
      }
      test_require(picks.data<int32_t>()[row*16]==(invalid?-1:int32_t(best)),"wrong adjusted greedy choice");
    }
  };
  check({2,3,0.5f,0.25f});
  test_require(got[0]==1.25f && got[1]==-4.75f && picks.data<int32_t>()[0]==3,"worked example");
  check({2,4,0.5f,0.25f});
  test_require(got[0]==1.f,"count twice, scale once");
  history.resize(5200,0);history.back()=vocab-1;
  check({1.1f,-1,0.12f,0.07f});
  // A rejected draft can be replaced at the same position in an already bound batch.
  gpu->rewind(history.size()-1);
  history.back()=3;
  check({2,1,0,0});
  test_require(got[2*vocab+3]==0.75f && got[2*vocab+vocab-1]==-10.f,"stale draft after suffix rewrite");
  gpu->rewind(2);
  history={0,1,1,1,0};
  check({0.7f,INT32_MAX,-1.2f,-0.1f});
  gpu->rewind(0);
  history={1,0,2};
  check({1,1,-2,2});
  raw[1]=-std::numeric_limits<float>::max();
  raw[vocab]=std::numeric_limits<float>::quiet_NaN();
  check({2,-1,0,0});
  test_require(!gpu->update(history,rows+1,{2,1,0,0}),"missing history");

  // A joint graph can interleave independently configured segments and a
  // neutral row. The second projection starts at a non-aligned byte offset.
  auto peer=test_value(Qwen4Penalties::create(*context,argv[1],vocab,16,1));
  std::optional<ZeBatch> left,right;
  auto segment=[&](Qwen4Penalties& owner,std::optional<ZeBatch>& slot,uint32_t row,
                   const std::vector<uint32_t>& ids,PenaltyParams p) {
    auto x=test_value(ZeBuffer::view(logits,row*vocab*4,vocab*4));
    auto scratch=test_value(ZeBuffer::view(partials,row*16,16));
    auto winner=test_value(ZeBuffer::view(picks,row*64,64));
    test_ok(owner.update(ids,1,p));
    test_ok(owner.prepare(slot,x,scratch,winner,1));
    test_ok(slot->run());
  };
  gpu->rewind(0);
  std::fill(raw.begin(),raw.end(),-1.f);
  test_ok(context->copy(logits.mapped(),raw.data(),logits.size()));
  segment(*gpu,left,0,{0,1},{1,1,-1,0});
  segment(*peer,right,1,{2,2,1},{1,-1,0,-0.5f});
  test_ok(context->copy(got.data(),logits.mapped(),logits.size()));
  test_require(picks.data<int32_t>()[0]==1 && picks.data<int32_t>()[16]==2 &&
      got[0]==-1 && got[1]==0 && got[vocab+2]==0 && got[vocab+1]==-0.5f &&
      std::equal(got.begin()+2*vocab,got.end(),raw.begin()+2*vocab),"cross-sequence penalty leak");
}
