// The chunk recorder pairs the next ID with the preceding trunk residual and MTP position.
#include "speculation/mtp_prefill.hpp"
#include "runner/kernel.hpp"
#include "core/test_support.hpp"

#include <cstring>
#include <iostream>

int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc==2,"usage: mtp_prefill_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto copy=test_value(Qwen4ZeKernel::load(*context,argv[1],"tap_copy"));
  constexpr uint32_t width=32, row=128, capacity=64;
  auto source=test_value(ZeBuffer::create(*context,width*row*4,ZeMemory::device));
  auto output=test_value(ZeBuffer::create(*context,capacity*row*4));
  std::vector<float> values(width*row);
  for(size_t i=0;i<values.size();++i) values[i]=float(i+1);
  test_ok(context->copy(source.mapped(),values.data(),source.size()));
  std::vector<const uint32_t*> ids, steps;
  std::vector<uint32_t> counts;
  const Qwen4ZeMtpPrefill::Recorder record=[&](ZeBatch& batch,const ZeBuffer& id,const ZeBuffer& step,
                                               const ZeBuffer& residual,uint32_t count) {
    ids.push_back(id.data<uint32_t>());
    steps.push_back(step.data<uint32_t>());
    counts.push_back(count);
    return batch.add("copy",copy.kernel,{1,count,1},{128,1,1},
        {residual,output,step,ZeArg::u32(row),ZeArg::u32(capacity),ZeArg::u32(1),ZeArg::u32(0)});
  };
  test_require(!Qwen4ZeMtpPrefill::create(*context,source,1,row,capacity,record),"one token has no interior");
  test_require(!Qwen4ZeMtpPrefill::create(*context,source,width+1,row,capacity,record),"source bounds");
  test_require(!Qwen4ZeMtpPrefill::create(*context,source,width,row,capacity,record,0,0,32),"tile bounds");
  for(uint32_t tile:{8u,16u}) {
  ids.clear();steps.clear();counts.clear();
  auto graph=test_value(Qwen4ZeMtpPrefill::create(*context,source,width,row,capacity,record,0,0,tile));
  test_require(counts==(tile==8?std::vector<uint32_t>{8,8,8,7}:std::vector<uint32_t>{16,15}),
      "every pair through the final ID belongs to the cache submission");
  std::vector<uint32_t> tokens(width);
  for(uint32_t t=0;t<width;++t) tokens[t]=t+100;
  test_require(!graph->run(std::span(tokens).first(width-1),0),"fixed chunk width");
  test_require(!graph->run(tokens,capacity-width+1),"position bounds");
  for(const uint32_t start:{0u,3u,capacity-width}) {
    std::memset(output.mapped(),0,output.size());
    test_ok(graph->run(tokens,start));
    for(size_t group=0;group<ids.size();++group)
      for(uint32_t t=0;t<counts[group];++t) {
        const size_t at=group*tile+t;
        test_require(ids[group][t]==tokens[at+1] && *steps[group]==start+group*tile &&
            steps[group][1]==counts[group],"ID/residual position pairing");
        test_require(std::memcmp(output.data<float>()+size_t(start+at)*row,values.data()+at*row,row*4)==0,
            "residual copied to the wrong MTP position");
      }
    test_require(output.data<float>()[size_t(start+width-1)*row]==0,
        "the final trunk residual waits for the next input");
  }
  }
  std::cout << "MTP prefill recording tests passed\n";
}
