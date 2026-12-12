// dflash2_attn_ze against a plain softmax-attention oracle written from the definition: 16 query heads over 2 KV heads
// of 128 dims, a block of 8 rows at positions pos .. pos+7, context positions in a ring, a sliding window, and the
// block's own keys causal or not.
#include "qwen4/ze/qwen4_ze_kernel.hpp"
#include "qwen4/ze/qwen4_ze_test_support.hpp"
#include "ze/ze_batch.hpp"

using namespace zero;
namespace {
constexpr uint32_t rows=8, heads=16, kv_heads=2, dim=128, kv=kv_heads*dim, q_width=heads*dim;

std::vector<float> oracle(const std::vector<float>& q, const std::vector<float>& bk, const std::vector<float>& bv,
                          const std::vector<float>& ck, const std::vector<float>& cv, uint32_t pos, uint32_t window,
                          uint32_t ring, bool causal) {
  std::vector<float> out(size_t(rows)*q_width,0.f);
  for (uint32_t r=0;r<rows;++r) {
    const uint32_t p=pos+r, first=p+1>window?p+1-window:0;
    for (uint32_t h=0;h<heads;++h) {
      const uint32_t g=h/(heads/kv_heads);
      std::vector<double> score;
      std::vector<const float*> value;
      const auto add=[&](uint32_t key_position, const float* key, const float* v) {
        if (key_position<first) return;
        double dot=0;
        for (uint32_t d=0;d<dim;++d) dot+=double(q[size_t(r)*q_width+h*dim+d])*key[g*dim+d];
        score.push_back(dot/std::sqrt(double(dim)));
        value.push_back(v+g*dim);
      };
      for (uint32_t c=0;c<pos;++c) add(c,&ck[size_t(c%ring)*kv],&cv[size_t(c%ring)*kv]);
      for (uint32_t m=0;m<rows;++m) if (!causal || m<=r) add(pos+m,&bk[size_t(m)*kv],&bv[size_t(m)*kv]);
      double top=-1e300, sum=0;
      for (double s:score) top=std::max(top,s);
      for (double& s:score) { s=std::exp(s-top); sum+=s; }
      for (size_t i=0;i<score.size();++i)
        for (uint32_t d=0;d<dim;++d) out[size_t(r)*q_width+h*dim+d]+=float(score[i]/sum*value[i][d]);
    }
  }
  return out;
}
}

int main(int argc, char** argv) {
  test_require(argc==2,"usage: dflash2_ze_attn_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  const auto kernel=test_value(Qwen4ZeKernel::load(*context,argv[1],"dflash2_attn_ze"));
  std::mt19937 rng(44);
  struct Case { uint32_t pos, window, ring; };
  // A wrapped ring with a window inside it, a prompt shorter than the window, and the released window.
  for (const Case c:{Case{300,64,128},Case{20,2048,2048},Case{2500,2048,2048},Case{0,2048,2048}}) {
    for (const bool causal:{true,false}) {
      const auto q=qwen4_test_noise(rng,size_t(rows)*q_width,1.f), bk=qwen4_test_noise(rng,size_t(rows)*kv,1.f);
      const auto bv=qwen4_test_noise(rng,size_t(rows)*kv,1.f);
      auto ck=qwen4_test_noise(rng,size_t(c.ring)*kv,1.f), cv=qwen4_test_noise(rng,size_t(c.ring)*kv,1.f);
      const auto q_b=qwen4_test_upload(*context,q), bk_b=qwen4_test_upload(*context,bk), bv_b=qwen4_test_upload(*context,bv);
      const auto ck_b=qwen4_test_upload(*context,ck), cv_b=qwen4_test_upload(*context,cv);
      auto out=test_value(ZeBuffer::create(*context,size_t(rows)*q_width*4));
      auto position=test_value(ZeBuffer::create(*context,16));
      position.data<uint32_t>()[0]=c.pos;
      const auto u=[](uint32_t v) { return ZeArg::u32(v); };
      auto batch=test_value(ZeBatch::create(*context,1));
      test_ok(batch.add("dflash2_attn_ze",kernel.kernel,{heads,rows,1},{128,1,1},
          {q_b,bk_b,bv_b,ck_b,cv_b,out,position,u(heads),u(kv_heads),u(c.window),u(c.ring),u(causal?1:0),u(rows)}));
      test_ok(batch.prepare());
      test_ok(batch.run());
      const auto want=oracle(q,bk,bv,ck,cv,c.pos,c.window,c.ring,causal);
      qwen4_test_close("pos "+std::to_string(c.pos)+" window "+std::to_string(c.window)+(causal?" causal":" open"),
                       {out.data<float>(),want.size()},want);
    }
  }
}
