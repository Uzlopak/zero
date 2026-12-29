// boundary BASE_DIR DIR: conv from DIR with x, y and history each in turn across a 4 GiB line, at every 256-byte split,
// against conv from BASE_DIR in plain buffers. A lost carry or borrow lands in a mapped page 4 GiB away
// (ZeBoundaryMemory): wrong words, no fault. `ze_studio --boundary` splits each buffer once. Build like compare.cpp.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"
#include "ze/boundary.hpp"
#include <array>
#include <cstdio>
#include <cstring>
#include <memory>
using namespace zero;
namespace {
const auto u=[](uint32_t v){return ZeArg::u32(v);};
struct Shape { uint32_t tokens, heads, extra, flags; };
struct Words { std::vector<float> y, history; };

// `split` names the buffer laid across the line (0 x, 1 y, 2 history; 3 none) with `below` of its bytes before it.
Words run(ZeContext& c,const Qwen4ZeKernel& kernel,const Shape& s,int split,size_t below) {
  std::mt19937 rng(5);
  const size_t row=size_t(s.heads)*128, values=row*s.tokens;
  const std::array<std::vector<float>,3> data{qwen4_test_noise(rng,values,1.f),std::vector<float>(values,-7.f),
      qwen4_test_noise(rng,size_t(s.heads)*384,1.f)};
  const auto w=qwen4_test_upload(c,qwen4_test_noise(rng,size_t(s.heads)*512,1.f));
  const auto step=qwen4_test_upload(c,std::vector<uint32_t>{0,s.tokens,897988541,0});
  std::array<ZeBuffer,3> plain;
  std::unique_ptr<ZeBoundaryMemory> across;
  std::array<const ZeBuffer*,3> at{};
  for (int i=0;i<3;++i) {
    if (i==split) {
      across=test_value(ZeBoundaryMemory::create(c,data[i].size()*4,below));
      at[i]=&across->buffer();
    } else {
      plain[i]=test_value(ZeBuffer::create(c,data[i].size()*4,ZeMemory::device));
      at[i]=&plain[i];
    }
    test_ok(c.copy(at[i]->mapped(),data[i].data(),data[i].size()*4));
  }
  auto batch=test_value(ZeBatch::create(c,1));
  test_ok(batch.add("conv",kernel.kernel,{s.heads,1,1},{128,1,1},
      {*at[0],w,*at[1],*at[2],step,u(s.heads),u(s.extra),u(s.flags)},true));
  test_ok(batch.prepare()); test_ok(batch.run(false));
  Words out{std::vector<float>(values),std::vector<float>(data[2].size())};
  test_ok(c.copy(out.y.data(),at[1]->data<char>(),values*4));
  test_ok(c.copy(out.history.data(),at[2]->data<char>(),out.history.size()*4));
  return out;
}
}

int main(int argc,char** argv) {
  if (argc!=3) { std::fprintf(stderr,"boundary BASE_DIR DIR\n"); return 2; }
  auto context=test_value(ZeContext::create()); auto& c=*context;
  const auto base=test_value(Qwen4ZeKernel::load(c,argv[1],"conv")), kernel=test_value(Qwen4ZeKernel::load(c,argv[2],"conv"));
  int runs=0, wrong=0;
  for (const Shape s:{Shape{1,4,2,0},Shape{2,4,2,0},Shape{5,6,4,0},Shape{9,2,1,2},Shape{40,3,0,0},Shape{17,1,1,0}}) {
    const Words want=run(c,base,s,3,0);
    const size_t row=size_t(s.heads)*128*s.tokens*4, history=size_t(s.heads)*384*4;
    for (int split=0;split<3;++split)
      for (size_t below=256;below<(split==2 ? history : row);below+=256) {
        const Words got=run(c,kernel,s,split,below);
        ++runs;
        if (std::memcmp(got.y.data(),want.y.data(),want.y.size()*4) ||
            std::memcmp(got.history.data(),want.history.data(),want.history.size()*4)) {
          if (wrong++<8) std::printf("WRONG tokens %u heads %u buffer %d below %zu\n",s.tokens,s.heads,split,below);
        }
      }
  }
  std::printf("%d runs, %d wrong\n",runs,wrong);
  return wrong ? 1 : 0;
}
