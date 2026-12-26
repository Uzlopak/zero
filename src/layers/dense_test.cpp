// Each kernel against the CPU decoders on random blocks.
#include "format/gguf_decode.hpp"
#include "layers/dense.hpp"
#include "core/test_support.hpp"
#include "ze/module.hpp"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <random>
#include <string>
#include <vector>

namespace {
using namespace zero;
// What the layout functions refuse before any byte moves.
void refuses_bad_buffers() {
  // Row counts whose byte size wraps to zero: 2^60 * 144 and 2^61 * 136 are multiples of 2^64.
  test_require(!qwen4_ze_interleave_q4k({},size_t(1)<<60,256,{}),"Q4_K interleave took a wrapping row count");
  test_require(!qwen4_ze_interleave_q5k({},size_t(1)<<60,256,{}),"Q5_K interleave took a wrapping row count");
  {
    constexpr size_t rows=16,blocks=3;
    std::vector<uint8_t> raw(rows*blocks*176),mixed(raw.size());
    for (size_t i=0;i<raw.size();++i) raw[i]=uint8_t(i*37+i/251);
    test_ok(qwen4_ze_interleave_q5k(raw,rows,blocks*256,mixed));
    for (size_t r=0;r<rows;++r) for (size_t b=0;b<blocks;++b) for (size_t i=0;i<176;++i) {
      const size_t lane=r%8, at=(r/8*blocks+b)*1408+
          (i<16?16*lane+i:i<48?128+32*lane+i-16:384+(i-48)/32*256+32*lane+(i-48)%32);
      test_require(mixed[at]==raw[(r*blocks+b)*176+i],"Q5_K interleave put a byte in the wrong place");
    }
    test_require(!qwen4_ze_interleave_q5k(raw,rows-4,blocks*256,mixed) &&
                 !qwen4_ze_interleave_q5k(raw,rows,blocks*256+32,mixed) &&
                 !qwen4_ze_interleave_q5k(raw,rows,blocks*256,raw),"Q5_K interleave took an unusable shape");
  }
  test_require(!qwen4_ze_interleave_iq4xs({},size_t(1)<<61,256,{}),"IQ4_XS interleave took a wrapping row count");
  {
    std::vector<uint8_t> raw(16*2*136),mixed(raw.size());
    const size_t twelve=12*2*136;
    test_require(!qwen4_ze_interleave_iq4xs(raw,8,512,mixed) && !qwen4_ze_interleave_iq4xs(raw,16,512+32,mixed) &&
                 !qwen4_ze_interleave_iq4xs(std::span(raw).first(twelve),12,512,std::span(mixed).first(twelve)),
                 "IQ4_XS interleave took an unusable shape");
  }
  std::vector<uint8_t> q4(8*144+1), iq(8*136+1), q6(210+212);
  const std::span<uint8_t> a(q4), b(iq), c(q6);
  for (const size_t shift:{size_t(0),size_t(1)}) {
    test_require(!qwen4_ze_interleave_q4k(a.first(8*144),8,256,a.subspan(shift,8*144)),"Q4_K interleave in place");
    test_require(!qwen4_ze_interleave_iq4xs(b.first(8*136),8,256,b.subspan(shift,8*136)),"IQ4_XS interleave in place");
  }
  test_require(!qwen4_ze_pack(GgufType::Q6_K,c.first(210),c.first(212)),"packed in place");
  test_require(!qwen4_ze_pack(GgufType::Q6_K,{},{}),"packed an empty tensor");
  test_require(!qwen4_ze_iq4xs_slice(b.first(1088),8,256,1,a.first(1088)),"misaligned IQ4_XS slice");
  test_require(!qwen4_ze_iq4xs_slice(b.first(1088),8,256,1088,a.first(1088)),"IQ4_XS slice past end");
  test_require(!qwen4_ze_iq4xs_slice(b.first(1088),8,256,0,a.first(1087)),"short IQ4_XS slice");
}

// The layouts written out from their description in dense.hpp, independently of the packers.
void interleaves() {
  std::mt19937 rng(11);
  constexpr size_t rows=88, blocks=3;  // Two full IQ4_XS strips and a partial strip.
  for (const bool q4:{true,false}) {
    const size_t in=q4?144:136, group=q4?1152:1088;
    std::vector<uint8_t> raw(rows*blocks*in), want(raw.size()), got(raw.size());
    for (auto& byte:raw) byte=uint8_t(rng());
    const auto move=[&](size_t to, size_t from, size_t bytes) {
      for (size_t i=0;i<bytes;++i) want[to+i]=raw[from+i];
    };
    for (size_t row=0;row<rows;++row)
      for (size_t b=0;b<blocks;++b) {
        const size_t lane=row%8, from=(row*blocks+b)*in;
        const size_t first=q4?row/8*8:row/32*32;
        const size_t groups=q4?1:std::min(size_t(32),rows-first)/8;
        const size_t base=(first/8*blocks+b*groups)*group, subgroup=(row-first)/8;
        const size_t at=base+subgroup*64;
        move(at+2*lane,from,2);
        move(at+16+2*lane,from+2,2);
        if (q4) {
          for (size_t w=0;w<3;++w) move(at+32+32*w+4*lane,from+4+4*w,4);
          for (size_t w=0;w<32;++w) move(at+128+32*w+4*lane,from+16+4*w,4);
        } else {
          move(at+32+4*lane,from+4,4);
          for (size_t pair=0;pair<64;++pair) {
            const size_t panel=(pair/16)*groups+subgroup;
            const size_t dst=base+64*groups+256*panel+32*(pair%16/2)+4*lane+2*(pair%2);
            const auto a=raw[from+8+2*pair], z=raw[from+9+2*pair];
            want[dst]=(a&15)|(z<<4);
            want[dst+1]=(a>>4)|(z&240);
          }
        }
      }
    test_ok(q4?qwen4_ze_interleave_q4k(raw,rows,blocks*256,got):qwen4_ze_interleave_iq4xs(raw,rows,blocks*256,got));
    test_require(got==want,q4?"Q4_K interleave layout":"IQ4_XS interleave layout");
    if (!q4) {
      std::fill(got.begin(),got.end(),0);
      for (size_t i=0;i<got.size();i+=1088)
        test_ok(qwen4_ze_iq4xs_slice(raw,rows,blocks*256,i,std::span(got).subspan(i,1088)));
      test_require(got==want,"IQ4_XS staging slices differ from the whole tensor");
    }
  }
}
}

int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc==2,"usage: qwen4_ze_dense_test KERNEL_DIR");
  refuses_bad_buffers();
  interleaves();
  auto context=test_value(ZeContext::create());
  {  // A kernel that is not one of the four dense formats, though it takes the same arguments.
    auto module=test_value(ZeModule::load(*context,std::string(argv[1])+"/dense_bf16_decode.bin"));
    auto other=test_value(module.kernel("dense_bf16_decode"));
    auto buffer=test_value(ZeBuffer::create(*context,1024));
    auto batch=test_value(ZeBatch::create(*context,1));
    test_require(!qwen4_ze_dense(batch,other,buffer,buffer,buffer,256,1),"ran another kernel as a dense one");
  }
  std::mt19937 rng(7);
  for (const auto type:{GgufType::IQ4_XS,GgufType::Q4_K,GgufType::Q5_K,GgufType::Q6_K}) {
    const std::string name=test_value(qwen4_ze_kernel(type));
    auto module=test_value(ZeModule::load(*context,std::string(argv[1])+"/"+name+".bin"));
    auto kernel=test_value(module.kernel(name));
    test_require(kernel.info().spill_bytes==0,name+" spills");
    for (const auto& [k,n]:{std::pair{256u,1u},{512u,19u},{2048u,64u}}) {
      const size_t raw_row=test_value(gguf_row_bytes(type,k)), blocks=k/256, block=raw_row/blocks;
      std::vector<uint8_t> raw(raw_row*(n+1));
      for (auto& byte:raw) byte=uint8_t(rng());
      // The FP16 block scales must be small finite numbers.
      for (size_t at=0;at<raw.size();at+=block) {
        const _Float16 d=_Float16(0.001f*float(1+rng()%7)), minimum=_Float16(0.002f);
        if (type==GgufType::Q6_K) std::memcpy(raw.data()+at+208,&d,2);
        else std::memcpy(raw.data()+at,&d,2);
        if (type==GgufType::Q4_K || type==GgufType::Q5_K) std::memcpy(raw.data()+at+2,&minimum,2);
      }
      const size_t packed_row=blocks*test_value(qwen4_ze_block_bytes(type));
      auto weights=test_value(ZeBuffer::create(*context,packed_row*(n+1)));
      test_ok(qwen4_ze_pack(type,raw,{weights.data<uint8_t>(),weights.size()}));
      auto x=test_value(ZeBuffer::create(*context,k*4));
      auto y=test_value(ZeBuffer::create(*context,(n+8)*4));
      for (uint32_t i=0;i<k;++i) x.data<float>()[i]=float(int(rng()%2001)-1000)/1000.f;
      for (uint32_t i=0;i<n+8;++i) y.data<float>()[i]=-777.f;
      auto batch=test_value(ZeBatch::create(*context,1));
      // Start one row in, as an expert's slice of a tensor does.
      test_ok(qwen4_ze_dense(batch,kernel,x,ZeArg(weights,packed_row),y,k,n));
      test_ok(batch.prepare());
      test_ok(batch.run());
      std::vector<float> row(k);
      for (uint32_t r=0;r<n;++r) {
        test_ok(gguf_decode_row(type,std::span(raw).subspan((r+1)*raw_row,raw_row),row));
        double sum=0, magnitude=0;
        for (uint32_t i=0;i<k;++i) { sum+=double(row[i])*x.data<float>()[i]; magnitude+=std::abs(double(row[i])*x.data<float>()[i]); }
        test_require(std::abs(sum-y.data<float>()[r])<=2e-6*magnitude+1e-6,
            name+" k="+std::to_string(k)+" row "+std::to_string(r)+": "+std::to_string(y.data<float>()[r])+" != "+std::to_string(sum));
      }
      for (uint32_t i=n;i<n+8;++i) test_require(y.data<float>()[i]==-777.f,name+" wrote past its rows");
    }
  }
}
