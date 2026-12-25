// dit_norm_pack, dit_swiglu/_q8 and dit_proj_q4k/_q5k/_q8 in a row against the CPU: LayerNorm, gate and up, then a projection.
#include "core/test_support.hpp"
#include "qwen-image/dit_tiles.hpp"
#include "reference/qwen-image/ops.hpp"
#include "runner/kernel.hpp"
#include "runner/test_support.hpp"
#include "ze/batch.hpp"

int main(int argc, char** argv) {
  using namespace zero;
  using namespace zero::qwen_image;
  test_require(argc==2,"usage: qwen_image_dit_proj_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto load=[&](const char* name) { return test_value(Qwen4ZeKernel::load(*context,argv[1],name)); };
  const auto norm=load("dit_norm_pack"), swiglu=load("dit_swiglu"), q4k=load("dit_proj_q4k"), q5k=load("dit_proj_q5k");
  const auto swiglu_q8=load("dit_swiglu_q8"), q8=load("dit_proj_q8");
  std::mt19937 rng(3);
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  struct Case { uint32_t m, hidden, ffn, n; GgufType type; };
  for (const Case c:{Case{1,256,256,128,GgufType::Q4_K},Case{77,512,768,192*2,GgufType::Q4_K},
                     Case{130,256,512,1152,GgufType::Q5_K},Case{530,256,256,256,GgufType::Q5_K},
                     Case{1,256,256,128,GgufType::Q8_0},Case{77,512,768,192*2,GgufType::Q8_0},Case{530,256,512,1152,GgufType::Q8_0}}) {
    const bool bytes=c.type==GgufType::Q8_0;
    const auto random=[&](GgufType type, size_t weights) {
      return bytes?qwen4_test_blocks(rng,weights/32,34,{0},1e-3f)
                  :qwen4_test_blocks(rng,weights/256,type==GgufType::Q5_K?176:144,{0,2},1e-3f);
    };
    const GgufType up_type=bytes?GgufType::Q8_0:GgufType::Q4_K;
    const auto up_raw=random(up_type,size_t(2*c.ffn)*c.hidden), raw=random(c.type,size_t(c.n)*c.ffn);
    const Matrix gate_up{up_type,up_raw,2*c.ffn,c.hidden}, w{c.type,raw,c.n,c.ffn};
    const auto start=qwen4_test_noise(rng,size_t(c.m)*c.hidden,2.0f), added=qwen4_test_noise(rng,start.size(),1.0f);
    const auto factors=qwen4_test_noise(rng,2*c.hidden,1.0f);
    std::vector<float> stream=start, normed(start.size());
    for (size_t t=0;t<c.m;++t) {
      double mean=0, square=0;
      float* row=stream.data()+t*c.hidden;
      for (size_t i=0;i<c.hidden;++i) mean+=(row[i]+=added[t*c.hidden+i]*factors[i])/double(c.hidden);
      for (size_t i=0;i<c.hidden;++i) square+=(row[i]-mean)*(row[i]-mean)/c.hidden;
      for (size_t i=0;i<c.hidden;++i)
        normed[t*c.hidden+i]=float((row[i]-mean)/std::sqrt(square+1e-6)*factors[c.hidden+i]);
    }
    const auto wide=test_value(linear(gate_up,normed));
    std::vector<float> gated(size_t(c.m)*c.ffn);
    for (size_t t=0;t<c.m;++t)
      for (size_t i=0;i<c.ffn;++i) {
        const float gate=wide[t*2*c.ffn+i];
        gated[t*c.ffn+i]=gate/(1+std::exp(-gate))*wide[t*2*c.ffn+c.ffn+i];
      }
    const auto want=test_value(linear(w,gated));

    const Matrix* parts[]={&w};
    const auto up_tiled=test_value(tile_gate_up(gate_up)), tiled=test_value(tile_weight(parts));
    // Into the caller's memory: the same words, every one written, and memory that is too short is rejected.
    std::vector<uint32_t> into(tiled_words(w),7u);
    test_require(test_value(tile_weight(parts,std::span(into))).word_count==into.size() && into==tiled.words,"tiles in place");
    test_require(!tile_weight(parts,std::span(into).first(into.size()-1)),"a weight that does not fit is rejected");
    into.assign(tiled_words(gate_up),7u);
    test_require(test_value(tile_gate_up(gate_up,std::span(into))).word_count==into.size() && into==up_tiled.words,"gate and up in place");
    const size_t m16=(size_t(c.m)+15)/16*16;
    const auto x=qwen4_test_upload(*context,start), more=qwen4_test_upload(*context,added), p=qwen4_test_upload(*context,factors);
    const auto up_words=qwen4_test_upload(*context,up_tiled.words), weights=qwen4_test_upload(*context,tiled.words);
    const auto words=test_value(ZeBuffer::create(*context,m16*c.hidden/32*72)), mlp=test_value(ZeBuffer::create(*context,m16*c.ffn/32*72));
    const auto y=qwen4_test_upload(*context,std::vector<float>(size_t(c.m+1)*c.n,7.0f));
    auto batch=test_value(ZeBatch::create(*context,3));
    test_ok(batch.add("norm",norm.kernel,{c.m,1,1},{8,1,1},{x,more,p,words,u(c.m),u(c.hidden),u(0),u(c.hidden)}));
    const uint32_t groups=std::min(8u,(c.m+63)/64), eights=(c.m+511)/512;
    test_ok(batch.add("swiglu",(bytes?swiglu_q8:swiglu).kernel,{groups,(c.ffn+511)/512,eights},{512,1,1},{words,up_words,mlp,u(c.m),u(c.hidden),u(2*c.ffn)}));
    test_ok(batch.add("project",(bytes?q8:c.type==GgufType::Q5_K?q5k:q4k).kernel,{groups,(c.n+1023)/1024,eights},{512,1,1},{mlp,weights,y,u(c.m),u(c.ffn),u(c.n)}));
    test_ok(batch.prepare());
    test_ok(batch.run());
    const std::string name=std::to_string(c.m)+"x"+std::to_string(c.hidden)+"x"+std::to_string(c.ffn)+"x"+std::to_string(c.n);
    qwen4_test_close("stream "+name,std::span(x.data<float>(),stream.size()),stream);
    qwen4_test_close("projection "+name,std::span(y.data<float>(),want.size()),want);
    for (size_t i=want.size();i<size_t(c.m+1)*c.n;++i) test_require(y.data<float>()[i]==7.0f,"wrote past the last token");
  }
}
