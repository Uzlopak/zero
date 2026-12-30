// Layout variants must reproduce the retained native gate/mix kernel bit for bit.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <charconv>

using namespace zero;
int main(int argc, char** argv) {
  test_require(argc==5 || argc==6,"usage: hc_layout_test BASE_DIR CANDIDATE_DIR TOKENS CHANNELS [KERNEL]");
  const auto number=[](const char* text) {
    uint32_t value{};
    const auto end=text+std::strlen(text);
    const auto parsed=std::from_chars(text,end,value);
    test_require(parsed.ec==std::errc{} && parsed.ptr==end && value,"invalid layout size");
    return value;
  };
  const uint32_t tokens=number(argv[3]),channels=number(argv[4]);
  test_require(tokens<=32 && (channels==16 || channels==32 || channels==64 || channels==128),"unsupported layout");
  auto context=test_value(ZeContext::create());
  auto baseline=test_value(Qwen4ZeKernel::load(*context,argv[1],"hc_up_mix_8"));
  auto candidate=test_value(Qwen4ZeKernel::load(*context,argv[2],argc==6?argv[5]:"hc_up_mix_8"));
  test_require(candidate.kernel.info().spill_bytes==0,"candidate spills");
  test_require(candidate.kernel.info().private_bytes==0,"candidate uses private scratch");
  test_require(candidate.kernel.info().subgroup_size==8 || candidate.kernel.info().subgroup_size==16,
      "unexpected logical subgroup size");
  const bool paired=tokens==32 && channels==64;
  const bool registers=channels==128 || paired;
  if (registers)
    test_require(candidate.kernel.info().local_bytes==0 && candidate.kernel.info().registers==(paired?256u:128u) &&
                 candidate.kernel.info().subgroup_size==8,"register mix requires SIMD8, the expected GRF count and no SLM");
  constexpr uint32_t capacity=1032,width=2048,streams=4,rank=256,wide=width*streams;
  std::mt19937 rng(83);
  const auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(*context,bytes,ZeMemory::device)); };
  const auto upload=[&]<class T>(const std::vector<T>& values) {
    auto buffer=device(values.size()*sizeof(T));
    test_ok(context->copy(buffer.mapped(),values.data(),buffer.size()));
    return buffer;
  };
  auto residual=upload(qwen4_test_noise(rng,size_t(capacity)*wide,2.f));
  auto weight=upload(qwen4_test_noise(rng,wide,1.5f));
  auto up=upload(qwen4_test_blocks(rng,wide,212,{208},0.001f));
  auto norm_values=qwen4_test_noise(rng,size_t(capacity)*streams,0.2f);
  for(auto& value:norm_values)value=0.1f+std::abs(value);
  auto norms=upload(norm_values);
  std::vector<uint32_t> sentinel(size_t(capacity)*width,0x7fc000cdu);
  auto want=device(sentinel.size()*4),got=device(want.size());
  auto expected=test_value(ZeBuffer::create(*context,want.size()));
  auto observed=test_value(ZeBuffer::create(*context,want.size()));
  const auto u=[](uint32_t value) { return ZeArg::u32(value); };
  for(const uint32_t stride:{rank,rank+streams}) {
    auto inputs=qwen4_test_noise(rng,size_t(capacity)*stride,0.25f);
    // Exercise zero gates, large divisors and sigmoid saturation on both
    // sides of the register tile boundary, alongside ordinary activations.
    for (uint32_t j=0;j<rank;++j) {
      inputs[15*stride+j]=0.f;
      inputs[31*stride+j]*=20.f;
      inputs[32*stride+j]*=1000.f;
    }
    auto x=upload(inputs);
    // The 32-token kernel reads value j of eight tokens side by side.
    auto rows=inputs;
    if (paired)
      for (uint32_t t=0;t<capacity;++t)
        for (uint32_t j=0;j<stride;++j)
          rows[size_t(t/8)*8*stride+j*8+t%8]=inputs[size_t(t)*stride+j];
    auto tiles=upload(rows);
    for(const uint32_t m:{1u,3u,4u,7u,8u,9u,15u,16u,17u,23u,24u,25u,31u,32u,33u,
                          47u,48u,49u,63u,64u,65u,129u,200u,512u,1024u,1u}) {
      test_ok(context->copy(want.mapped(),sentinel.data(),want.size()));
      test_ok(context->copy(got.mapped(),sentinel.data(),got.size()));
      auto batch=test_value(ZeBatch::create(*context,2));
      test_ok(batch.add("retained mix",baseline.kernel,{(m+7)/8,width/32,1},{128,1,1},
          {x,up,residual,weight,norms,want,u(m),u(width),u(stride)}));
      const uint32_t threads=registers?channels:4*channels;
      const std::array<uint32_t,3> grid{(m+tokens-1)/tokens,width/channels,1};
      // hc_up_mix_32 takes its FP16 plane, `packed` and the live count too; unpacked it writes `mixed` alone.
      auto count=test_value(ZeBuffer::create(*context,16));
      const uint32_t header[4]{0,m,0,0};
      std::memcpy(count.mapped(),header,sizeof header);
      if (candidate.kernel.info().argument_count==12)
        test_ok(batch.add("candidate mix",candidate.kernel,grid,{threads,1,1},
            {tiles,up,residual,weight,norms,got,got,u(m),u(width),u(stride),u(0),ZeArg(count,4)}));
      else
        test_ok(batch.add("candidate mix",candidate.kernel,grid,{threads,1,1},
            {tiles,up,residual,weight,norms,got,u(m),u(width),u(stride)}));
      test_ok(batch.prepare());test_ok(batch.run());
      test_ok(context->copy(expected.mapped(),want.mapped(),want.size()));
      test_ok(context->copy(observed.mapped(),got.mapped(),got.size()));
      if(std::memcmp(expected.mapped(),observed.mapped(),want.size())) {
        size_t at=0;
        while(at<sentinel.size() && expected.data<uint32_t>()[at]==observed.data<uint32_t>()[at])++at;
        test_require(false,"mix differs for m="+std::to_string(m)+", stride="+std::to_string(stride)+
            ", word="+std::to_string(at));
      }
      for(size_t i=0;i<size_t(m)*width;++i)
        test_require(std::isfinite(observed.data<float>()[i]),"non-finite mixed output");
    }
  }
}
