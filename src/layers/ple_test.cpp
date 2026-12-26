// The Level Zero engram input against the CPU reference operations, over enough
// tokens to fill the dilated convolution's history.
#include "reference/ops.hpp"
#include "layers/ple.hpp"
#include "runner/test_support.hpp"

#include <limits>

int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc==2,"usage: qwen4_ze_ple_test KERNEL_DIR");
  auto context=test_value(ZeContext::create());
  test_require(!Qwen4ZePle::create(*context,argv[1],GgufType::F16),"accepted FP16 engram rows");
  std::mt19937 rng(23);
  const Qwen4ZePleShape s{2048,4,4,3,1e-6f};
  const uint32_t wide=s.hidden*s.streams;
  const auto noise=[&](size_t n, float scale) { return qwen4_test_noise(rng,n,scale); };
  const auto upload=[&](const auto& v) { return qwen4_test_upload(*context,v); };
  const auto bf16=[&](size_t n) {
    std::vector<uint16_t> w(n);
    for (auto& v:w) v=uint16_t(std::bit_cast<uint32_t>(qwen4_test_noise(rng,1,0.05f)[0])>>16);
    return w;
  };
  const auto key=bf16(size_t(wide)*s.hidden), value=bf16(size_t(s.hidden)*s.hidden);
  const auto norm_key=noise(wide,1.5f), norm_query=noise(wide,1.5f), norm_conv=noise(wide,1.5f),
      conv=noise(size_t(wide)*s.taps,0.6f);
  const auto key_b=upload(key), value_b=upload(value), nk=upload(norm_key), nq=upload(norm_query),
      nc=upload(norm_conv), conv_b=upload(conv);
  const auto zeros=[&](size_t n) { return upload(std::vector<float>(n)); };
  const auto check=[&](GgufType type) {
    auto ple=test_value(Qwen4ZePle::create(*context,argv[1],type));
    const auto history=zeros(size_t(wide)*(s.taps-1)*s.dilation), residual=zeros(wide), embedding=zeros(s.hidden),
        k=zeros(wide), v=zeros(s.hidden), gated=zeros(wide), normed=zeros(wide);
    const auto rows_b=upload(std::vector<uint8_t>(test_value(gguf_row_bytes(type,s.hidden))));
    {  // Shapes record() refuses: no hidden values, a width past 32 bits, an unusable epsilon.
      auto refused=test_value(ZeBatch::create(*context,16));
      const auto short_rows=upload(std::vector<uint8_t>(rows_b.size()-1));
      test_require(!ple.record(refused,s,residual,short_rows,{key_b,value_b,nk,nq,nc,conv_b},history,
          {embedding,k,v,gated,normed}),"accepted an undersized engram buffer");
      for (const Qwen4ZePleShape& bad:{Qwen4ZePleShape{0,4,4,3,1e-6f},{2048,1u<<21,4,3,1e-6f},{2048,4,4,3,0.f},
           {2048,4,4,3,-1e-6f},{2048,4,4,3,std::numeric_limits<float>::infinity()},
           {2048,4,4,3,std::numeric_limits<float>::quiet_NaN()}})
        test_require(!ple.record(refused,bad,residual,rows_b,{key_b,value_b,nk,nq,nc,conv_b},history,
            {embedding,k,v,gated,normed}),"recorded an unusable engram shape");
      // Every operand, one short at a time.
      const auto one=upload(std::vector<float>(1));
      const auto refuses=[&](const std::string& what, const ZeBuffer& to, const Qwen4ZePle::Weights& w,
          const ZeBuffer& past, const Qwen4ZePle::Scratch& t) {
        test_require(!ple.record(refused,s,to,rows_b,w,past,t),"accepted a short "+what);
      };
      const Qwen4ZePle::Weights weights{key_b,value_b,nk,nq,nc,conv_b};
      const Qwen4ZePle::Scratch scratch{embedding,k,v,gated,normed};
      refuses("residual",one,weights,history,scratch);
      refuses("key matrix",residual,{one,value_b,nk,nq,nc,conv_b},history,scratch);
      refuses("value matrix",residual,{key_b,one,nk,nq,nc,conv_b},history,scratch);
      refuses("key norm",residual,{key_b,value_b,one,nq,nc,conv_b},history,scratch);
      refuses("query norm",residual,{key_b,value_b,nk,one,nc,conv_b},history,scratch);
      refuses("conv norm",residual,{key_b,value_b,nk,nq,one,conv_b},history,scratch);
      refuses("conv",residual,{key_b,value_b,nk,nq,nc,one},history,scratch);
      refuses("history",residual,weights,one,scratch);
      for (const Qwen4ZePle::Scratch& bad:{Qwen4ZePle::Scratch{one,k,v,gated,normed},{embedding,one,v,gated,normed},
           {embedding,k,one,gated,normed},{embedding,k,v,one,normed},{embedding,k,v,gated,one}})
        refuses("scratch buffer",residual,weights,history,bad);
      test_require(refused.size()==0,"a refused call recorded dispatches");
    }
    auto batch=test_value(ZeBatch::create(*context,16));
    test_ok(ple.record(batch,s,residual,rows_b,{key_b,value_b,nk,nq,nc,conv_b},history,
        {embedding,k,v,gated,normed}));
    test_ok(batch.prepare());

    const auto mul=[&](const std::vector<uint16_t>& w, std::span<const float> x, size_t n) {
      std::vector<float> y(n);
      for (size_t r=0;r<n;++r) {
        double sum=0;
        for (size_t i=0;i<x.size();++i) sum+=double(std::bit_cast<float>(uint32_t(w[r*x.size()+i])<<16))*x[i];
        y[r]=float(sum);
      }
      return y;
    };
    std::vector<float> past(size_t(wide)*(s.taps-1)*s.dilation);
    for (int token=0;token<12;++token) {
      std::vector<uint8_t> rows(rows_b.size());
      if (type==GgufType::BF16) {
        const auto words=bf16(s.hidden);
        std::memcpy(rows.data(),words.data(),rows.size());
      } else rows=qwen4_test_blocks(rng,s.hidden/32,34,{0},0.01f);
      auto in=noise(wide,2.f);
      std::memcpy(rows_b.mapped(),rows.data(),rows.size());
      std::memcpy(residual.mapped(),in.data(),in.size()*sizeof(float));
      test_ok(batch.run());

      std::vector<float> emb(s.hidden), g(wide), n(wide), c(wide);
      test_ok(gguf_decode_row(type,rows,emb));
      auto keys=mul(key,emb,wide);
      const auto values=mul(value,emb,s.hidden);
      auto query=in;
      test_ok(qwen4_stream_norm(keys,norm_key,s.streams,s.epsilon));
      test_ok(qwen4_stream_norm(query,norm_query,s.streams,s.epsilon));
      test_ok(qwen4_ple_gate(keys,query,values,g));
      n=g;
      test_ok(qwen4_stream_norm(n,norm_conv,s.streams,s.epsilon));
      test_ok(qwen4_dilated_conv(past,conv,n,s.dilation,c));
      for (size_t i=0;i<wide;++i) in[i]+=g[i]+c[i];
      const std::string at=" at token "+std::to_string(token);
      qwen4_test_close("gated"+at,{gated.data<float>(),wide},g);
      qwen4_test_close("history"+at,{history.data<float>(),past.size()},past);
      qwen4_test_close("residual"+at,{residual.data<float>(),wide},in);
    }
  };
  check(GgufType::Q8_0);
  check(GgufType::BF16);
}
