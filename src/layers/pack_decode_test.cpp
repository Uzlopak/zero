// pack_decode against q16_pack and f16_pack on one row: row 0 of the INT16 tiles, its scale and every FP16 word; the rest untouched.
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

#include <algorithm>
#include <bit>
#include <chrono>
#include <cstdio>
#include <cstring>
#include <limits>
#include <string>
#include <vector>
using namespace zero;
namespace {
constexpr uint32_t K=2048, blocks=K/32, guard=64, M=8;  // M: the rows the engine lays the tiles out for at one token
constexpr size_t tiles_words=M*size_t(blocks)+size_t(blocks)*128, x16_words=K/2;

ZeBuffer device(ZeContext& c,const std::vector<uint32_t>& values) {
  auto b=test_value(ZeBuffer::create(c,values.size()*4,ZeMemory::device));
  test_ok(c.copy(b.data<char>(),values.data(),values.size()*4));
  return b;
}
std::vector<uint32_t> read(ZeContext& c,const ZeBuffer& b,size_t words) {
  std::vector<uint32_t> out(words);
  test_ok(c.copy(out.data(),b.data<char>(),words*4));
  return out;
}
std::vector<uint32_t> input(std::mt19937& rng,int special) {
  std::vector<uint32_t> bits(size_t(K)*M+guard);
  for (size_t i=0;i<bits.size();++i) {
    float v=float(int(rng()%200001)-100000)/100000.f;
    if (special==1) {
      v*=std::ldexp(1.f,int(rng()%60)-30);
      const size_t block=i/32;
      if (block%11==3) v=0.f;
      if (block%13==5) v=-0.f;
      if (block%17==7) v=std::ldexp(v,-120);
      if (block%19==2 && i%7==0) v=3e38f*(v<0?-1.f:1.f);
      if (block%23==4 && i%32==9) v=std::numeric_limits<float>::infinity();
      if (block%29==6 && i%32==17) v=-std::numeric_limits<float>::infinity();
      if (block%31==8 && i%5==1) v=std::numeric_limits<float>::quiet_NaN();
    }
    if (special==2) v=0.f;
    bits[i]=std::bit_cast<uint32_t>(v);
    if (special==1 && i/32==40) bits[i]=0x7fc00000u+uint32_t(i%32);  // NaN payloads: which one is the maximum
    if (special==1 && i/32==41 && i%32!=3) bits[i]=0xffc00100u+uint32_t(i%32);
  }
  return bits;
}
void same(const char* what,const std::vector<uint32_t>& old_bits,const std::vector<uint32_t>& new_bits,int special) {
  size_t count=0;
  for (size_t i=0;i<old_bits.size();++i)
    if (old_bits[i]!=new_bits[i]) {
      if (count<8) std::printf("DIFF %s case %d at word %zu: old %08x new %08x\n",what,special,i,old_bits[i],new_bits[i]);
      ++count;
    }
  if (count) { std::printf("%zu words of %s differ\n",count,what); std::exit(1); }
}
}
int main(int argc,char** argv) {
  test_require(argc==2,"usage: pack_decode_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  auto& c=*context;
  const auto q16=test_value(Qwen4ZeKernel::load(c,argv[1],"q16_pack"));
  const auto f16=test_value(Qwen4ZeKernel::load(c,argv[1],"f16_pack"));
  const auto fused=test_value(Qwen4ZeKernel::load(c,argv[1],"pack_decode"));
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto step=qwen4_test_upload(c,std::vector<uint32_t>{5,1,0,0});
  struct Out { ZeBuffer tiles, x16, low; };
  const auto outputs=[&](std::mt19937& rng) {
    std::vector<uint32_t> a(tiles_words+guard), b(x16_words+guard);
    for (auto& v:a) v=rng();
    for (auto& v:b) v=rng();
    return std::pair{a,b};
  };
  const auto record=[&](ZeBatch& old_batch,ZeBatch& new_batch,const ZeBuffer& x,Out& o,Out& f) {
    test_ok(old_batch.add("q16_pack",q16.kernel,{4,1,1},{128,1,1},{x,x,o.tiles,step,u(M),u(K),u(5)},false));
    test_ok(old_batch.add("f16_pack",f16.kernel,{8,1,1},{128,1,1},{x,x,o.x16,o.low,u(0)}));
    test_ok(new_batch.add("pack_decode",fused.kernel,{blocks/16,1,1},{128,1,1},{x,f.tiles,f.x16,u(blocks),u(M)}));
  };
  for (int special=0;special<3;++special)
    for (int seed=0;seed<(special==2?1:4);++seed) {
      std::mt19937 rng(100*special+seed);
      const auto x=device(c,input(rng,special));
      const auto [tiles,x16]=outputs(rng);
      Out o{device(c,tiles),device(c,x16),device(c,x16)}, f{device(c,tiles),device(c,x16),device(c,x16)};
      auto old_batch=test_value(ZeBatch::create(c,2)), new_batch=test_value(ZeBatch::create(c,1));
      record(old_batch,new_batch,x,o,f);
      test_ok(old_batch.prepare());
      test_ok(new_batch.prepare());
      test_ok(old_batch.run());
      test_ok(new_batch.run());
      // q16_pack also packs row 1, which q8_xmx_row never reads: pack_decode must leave those words as they were.
      auto want=read(c,o.tiles,tiles_words+guard);
      for (size_t block=0;block<blocks;++block) {
        want[block*M+1]=tiles[block*M+1];
        for (size_t at=M*size_t(blocks)+block*128+8;at<M*size_t(blocks)+block*128+16;++at) {
          want[at]=tiles[at];
          want[at+64]=tiles[at+64];
        }
      }
      same("tiles",want,read(c,f.tiles,tiles_words+guard),special);
      same("x16",read(c,o.x16,x16_words+guard),read(c,f.x16,x16_words+guard),special);
    }
  std::printf("row 0 of the tiles and x16 bit identical in 9 cases, the rest untouched\n");
  std::fflush(stdout);
}
