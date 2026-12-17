// Compare the entire tiled HC producer/consumer path with the retained native path.
#include "format/q8_codec.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <array>
#include <bit>

using namespace zero;
int main(int argc,char** argv) {
  test_require(argc==2,"usage: hc_tiled_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto load=[&](const char* name) {
    auto loaded=test_value(Qwen4ZeKernel::load(*context,argv[1],name));
    test_require(!loaded.kernel.info().spill_bytes && !loaded.kernel.info().private_bytes,
        std::string(name)+" uses scratch");
    return loaded;
  };
  const auto norm=load("hc_norm_f16"),tiled_norm=load("hc_norm_f16_tile32");
  const auto dense=load("dense_q8_f16"),tiled_dense=load("dense_q8_f16_tile32");
  test_require(tiled_dense.kernel.info().subgroup_size==8 && tiled_dense.kernel.info().registers==256 &&
      tiled_dense.kernel.info().local_bytes==24576,"HC down needs SIMD8, 256 GRFs and 24 KiB for the partial sums");
  const auto combine=load("hc_combine_norm"),tiled_combine=load("hc_combine_norm_tile32");
  test_require(tiled_combine.kernel.info().subgroup_size==8 && tiled_combine.kernel.info().registers==128 &&
      tiled_combine.kernel.info().local_bytes==32,"HC combine needs SIMD8, 128 GRFs and eight FP32 partials");
  constexpr uint32_t capacity=136,width=2048,streams=4,wide=width*streams,n=260,rank=256;
  constexpr uint32_t sentinel=0x7fc0cd00u;
  std::mt19937 rng(193);
  const auto device=[&](size_t bytes) { return test_value(ZeBuffer::create(*context,bytes,ZeMemory::device)); };
  const auto upload=[&]<class T>(const std::vector<T>& values) {
    auto buffer=device(values.size()*sizeof(T));
    test_ok(context->copy(buffer.mapped(),values.data(),buffer.size()));
    return buffer;
  };
  const auto read=[&](const ZeBuffer& buffer) {
    auto shared=test_value(ZeBuffer::create(*context,buffer.size()));
    test_ok(context->copy(shared.mapped(),buffer.mapped(),buffer.size()));
    std::vector<uint32_t> bits(buffer.size()/4);
    std::memcpy(bits.data(),shared.mapped(),buffer.size());
    return bits;
  };
  const auto filled=[&](size_t words) { return upload(std::vector<uint32_t>(words,sentinel)); };
  const auto residual_values=qwen4_test_noise(rng,size_t(capacity)*wide,2.f);
  const auto weight=upload(qwen4_test_noise(rng,wide,1.5f));
  const auto block=upload(qwen4_test_noise(rng,size_t(capacity)*width,0.2f));
  const auto raw=qwen4_test_blocks(rng,size_t(n)*wide/32,34,{0},0.001f);
  const auto packed=test_value(pack_q8_rows(raw));
  const auto weights=upload(packed.payload),scales=upload(packed.scales);
  const auto u=[](uint32_t value){ return ZeArg::u32(value); };
  const auto f=[](float value){ return ZeArg::f32(value); };
  for (const uint32_t m:{1u,7u,8u,9u,13u,15u,16u,17u,23u,24u,25u,31u,32u,33u,127u,128u,129u}) {
    auto old_residual=upload(residual_values),new_residual=upload(residual_values);
    auto old_words=filled(size_t(capacity)*wide/2),new_words=filled(size_t(capacity)*wide/2);
    auto old_errors=filled(size_t(capacity)*wide/2),new_errors=filled(size_t(capacity)*wide/2);
    auto old_norms=filled(size_t(capacity)*streams),new_norms=filled(size_t(capacity)*streams);
    auto old_low=filled(size_t(capacity)*n),new_low=filled(size_t(capacity)*n);
    const auto same=[&](const char* what,const ZeBuffer& a,const ZeBuffer& b) {
      test_require(read(a)==read(b),std::string(what)+" differs, m="+std::to_string(m));
    };
    const auto layout=[&](const char* what,const ZeBuffer& old,const ZeBuffer& tiled) {
      const auto plain=read(old),got=read(tiled);
      std::vector<uint32_t> want(plain.size(),sentinel);
      for (uint32_t token=0;token<m;++token)
        for (uint32_t pair=0;pair<wide/2;++pair) {
          const size_t at=size_t(token/8)*(wide*4)+(pair/16)*128+
              (token%8)*16+pair%16;
          want[at]=plain[size_t(token)*(wide/2)+pair];
        }
      test_require(got==want,std::string(what)+" layout or guard differs, m="+std::to_string(m));
    };
    auto first=test_value(ZeBatch::create(*context,4));
    for (const bool tiled:{false,true}) {
      test_ok(first.add("norm",tiled?tiled_norm.kernel:norm.kernel,{m*streams,1,1},{128,1,1},
          {tiled?new_residual:old_residual,weight,tiled?new_words:old_words,tiled?new_errors:old_errors,
           tiled?new_norms:old_norms,u(width),f(1e-6f),u(streams),u(2)}));
      const auto grid=tiled ? std::array{(n+23)/24,(m+31)/32,1u} : std::array{(n+15)/16,(m+7)/8,1u};
      test_ok(first.add("down",tiled?tiled_dense.kernel:dense.kernel,grid,{64,1,1},
          {tiled?new_words:old_words,tiled?new_errors:old_errors,weights,scales,tiled?new_low:old_low,
           u(m),u(wide),u(n),u(rank),f(1.f/streams)}));
    }
    test_ok(first.prepare());test_ok(first.run());
    layout("norm words",old_words,new_words);layout("norm errors",old_errors,new_errors);
    same("norm scales",old_norms,new_norms);same("down output",old_low,new_low);
    const auto output=read(new_low);
    for(size_t at=0;at<size_t(m)*n;++at)
      test_require(std::isfinite(std::bit_cast<float>(output[at])),"non-finite dense output");
    auto untouched=filled(size_t(capacity)*wide/2);
    auto without_errors=test_value(ZeBatch::create(*context,1));
    test_ok(without_errors.add("norm without errors",tiled_norm.kernel,{m*streams,1,1},{128,1,1},
        {new_residual,weight,new_words,untouched,new_norms,u(width),f(1e-6f),u(streams),u(0)}));
    test_ok(without_errors.prepare());test_ok(without_errors.run());
    layout("norm words without errors",old_words,new_words);
    for(const uint32_t value:read(untouched))test_require(value==sentinel,"errors written without flag 2");
    if (m==13) {
      // Exercise both saturation limits, a rescaled reciprocal and a unit gate.
      constexpr std::array<float,streams> inject{-120.f,-60.f,0.f,120.f};
      for (auto* values:{&old_low,&new_low})
        test_ok(context->copy(static_cast<float*>(values->mapped())+rank,inject.data(),sizeof(inject)));
    }
    auto second=test_value(ZeBatch::create(*context,2));
    for (const bool tiled:{false,true})
      test_ok(second.add("combine",tiled?tiled_combine.kernel:combine.kernel,{m*streams,1,1},{tiled?64u:128u,1,1},
          {tiled?new_residual:old_residual,block,ZeArg(tiled?new_low:old_low,size_t(rank)*4),weight,
           tiled?new_words:old_words,tiled?new_errors:old_errors,tiled?new_norms:old_norms,
           u(width),u(streams),u(n),f(1e-6f)}));
    test_ok(second.prepare());test_ok(second.run());
    same("combined residual",old_residual,new_residual);same("combined scales",old_norms,new_norms);
    layout("combined words",old_words,new_words);layout("combined errors",old_errors,new_errors);
  }
}
