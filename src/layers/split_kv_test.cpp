#include "layers/split_kv.hpp"
#include "core/test_support.hpp"
#include <algorithm>
#include <array>
#include <cstring>

namespace {
using namespace zero;
constexpr uint32_t heads=2, length=150, runs=8, queries=2;
constexpr size_t stride=heads*144, partial=queries*heads*8*runs*258*sizeof(float);
using Bytes=std::vector<uint8_t>;
void write(ZeContext& ctx,const ZeBuffer& buf,std::span<const uint8_t> bytes) {
  test_require(bytes.size()<=buf.size(),"test input exceeds buffer");
  if (!bytes.empty()) test_ok(ctx.copy(buf.mapped(),bytes.data(),bytes.size()));
}
Bytes read(ZeContext& ctx,const ZeBuffer& buf) {
  Bytes out(buf.size());
  test_ok(ctx.copy(out.data(),buf.mapped(),out.size()));
  return out;
}
std::weak_ptr<const Nvfp4Rows> exercise(const std::shared_ptr<ZeContext>& ctx,const std::shared_ptr<const void>& group,
                                       const Nvfp4Attention& kernels,uint32_t boundary) {
  auto allocate=[&](uint32_t n) {return test_value(Nvfp4Rows::create(ctx,group,heads,n));};
  const std::shared_ptr<const Nvfp4Rows> full=allocate(length);
  auto source=allocate(boundary+1);
  test_require(source->bytes()==2*(boundary+1)*stride,"charge pinned slack");
  Bytes keys(full->keys().size()),values(keys.size());
  for (size_t i=0;i<keys.size();++i) {
    keys[i]=uint8_t(i*13+i/stride*17)%90;
    values[i]=uint8_t(i*37+i/stride*19)%88;
  }
  const size_t split=size_t(boundary)*stride;
  Bytes guard(source->keys().size(),0x7f);
  write(*ctx,source->keys(),guard);
  write(*ctx,source->values(),guard);
  write(*ctx,source->keys(),std::span(keys).first(split));
  write(*ctx,source->values(),std::span(values).first(split));
  const auto original_k=read(*ctx,source->keys()),original_v=read(*ctx,source->values());
  std::shared_ptr<const Nvfp4Rows> prefix=std::move(source);
  std::weak_ptr<const Nvfp4Rows> life=prefix;
  auto q=test_value(ZeBuffer::create(*ctx,queries*heads*8*256*sizeof(float)));
  for (size_t i=0;i<q.size()/4;++i) q.data<float>()[i]=float(int(i%113)-56)/127.f;
  auto step=test_value(ZeBuffer::create(*ctx,queries*16));
  constexpr uint32_t width=length+1;
  auto cells=test_value(ZeBuffer::create(*ctx,queries*width*4));
  for (uint32_t t=0;t<queries;++t) {
    const auto n=length-queries+t+1;
    step.data<uint32_t>()[4*t]=n-1;
    auto* row=cells.data<uint32_t>()+t*width;
    for (uint32_t j=0;j<n;++j) if (t==1 || j%3==0 || j+5>=n) row[++row[0]]=j;
  }
  std::array<ZeBuffer,4> expected,actual;
  auto batch=test_value(ZeBatch::create(*ctx,4));
  for (uint32_t branch=0;branch<2;++branch) {
    auto tail=allocate(length-boundary+1);
    Bytes padding(tail->keys().size(),0x7f);
    write(*ctx,tail->keys(),padding);
    write(*ctx,tail->values(),padding);
    if (branch) for (size_t j=split;j<keys.size();++j) {keys[j]^=5;values[j]^=3;}
    write(*ctx,tail->keys(),std::span(keys).subspan(split));
    write(*ctx,tail->values(),std::span(values).subspan(split));
    write(*ctx,full->keys(),keys);
    write(*ctx,full->values(),values);
    auto fork=test_value(SplitKv::attach(prefix,boundary,std::move(tail)));
    auto control=test_value(ZeBatch::create(*ctx,2));
    for (uint32_t s=0;s<2;++s) {
      auto i=2*branch+s;
      expected[i]=test_value(ZeBuffer::create(*ctx,partial));
      actual[i]=test_value(ZeBuffer::create(*ctx,partial));
      const auto& index=s?cells:step;
      test_require(!kernels.record(batch,fork,q,actual[i],index,s?width:0,queries,runs,length+2),
                   "reject overlong private span");
      test_require(!kernels.record(batch,fork,q,actual[i],index,s?width:0,queries,UINT32_MAX,length),
                   "reject overflowing output");
      test_ok(kernels.record(control,full,q,expected[i],index,s?width:0,queries,runs));
      test_ok(kernels.record(batch,fork,q,actual[i],index,s?width:0,queries,runs,length));
    }
    test_ok(control.prepare());
    test_ok(control.run());
  }
  { // A batch keeps the full rows it reads alive too.
    std::shared_ptr<const Nvfp4Rows> rows=allocate(length);
    const std::weak_ptr<const Nvfp4Rows> kept=rows;
    {
      auto held=test_value(ZeBatch::create(*ctx,1));
      test_require(!kernels.record(held,nullptr,q,expected[0],step,0,queries,runs),"refuse missing rows");
      test_ok(kernels.record(held,std::move(rows),q,expected[0],step,0,queries,runs));
      test_require(!kept.expired(),"recorded graph must pin the rows it reads");
    }
    test_require(kept.expired(),"released batch must drop its pins");
  }
  prefix.reset();
  test_require(!life.expired(),"recorded graph must pin shared rows after eviction");
  test_ok(batch.prepare());
  test_ok(batch.run());
  if (boundary<length)
    test_require(std::memcmp(actual[0].mapped(),actual[2].mapped(),partial)!=0,"private tails must diverge");
  for (size_t i=0;i<actual.size();++i)
    test_require(!std::memcmp(expected[i].mapped(),actual[i].mapped(),partial),
                 "attention partials differ at boundary "+std::to_string(boundary)+" arm "+std::to_string(i));
  auto pinned=life.lock();
  test_require(pinned && original_k==read(*ctx,pinned->keys()) && original_v==read(*ctx,pinned->values()),
               "a branch modified the prefix");
  pinned.reset();
  // Abandon an in-flight replay. Batch teardown must drain before releasing either span.
  test_ok(batch.start());
  return life;
}
}
int main(int argc,char** argv) {
  test_require(argc==2,"expected kernel directory");
  std::shared_ptr<ZeContext> ctx=test_value(ZeContext::create());
  auto group=std::make_shared<int>(0);
  auto kernels=test_value(Nvfp4Attention::create(*ctx,argv[1]));
  test_require(!Nvfp4Attention::create(*ctx,argv[1],256),"reject mislabeled 256-GRF trial");
  test_require(!Nvfp4Rows::create(ctx,group,UINT32_MAX,2),"reject overflowing stride");
  std::shared_ptr<const Nvfp4Rows> prefix=test_value(Nvfp4Rows::create(ctx,group,heads,4));
  test_require(!SplitKv::attach(prefix,5,test_value(Nvfp4Rows::create(ctx,group,heads,1))),"short prefix");
  test_require(!SplitKv::attach(prefix,4,test_value(Nvfp4Rows::create(ctx,std::make_shared<int>(),heads,1))),
               "foreign slot group");
  auto temporary=std::make_shared<int>();
  std::weak_ptr<int> group_life=temporary;
  auto abandoned=test_value(Nvfp4Rows::create(ctx,temporary,heads,4));
  auto sibling=test_value(Nvfp4Rows::create(ctx,temporary,heads,1));
  temporary.reset();
  test_require(group_life.expired(),"pinned rows must not retain the group's cached command lists");
  test_require(!SplitKv::attach(std::move(abandoned),4,std::move(sibling)),"expired group");
  for (uint32_t p:std::array<uint32_t,16>{0,1,3,4,5,7,8,9,63,64,65,127,128,129,length-1,length})
    test_require(exercise(ctx,group,kernels,p).expired(),"released batch must drop its pins");
}
