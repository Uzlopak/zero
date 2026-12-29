// One layer of the verify trunk: the one-token graph's dispatches with each module's m-token kernel where one
// exists (bit-identical per token) and the one-token kernel once per token where none does. The mixers are in
// verify_record_mix.cpp and verify_record_experts.cpp, the head in verify_head.cpp.
#include "speculation/verify.hpp"
#include "layers/hc.hpp"

namespace zero {
Status Qwen4ZeVerify::dispatch(ZeBatch& batch,const char* kernel,std::array<uint32_t,3> grid,
    std::initializer_list<ZeArg> args,bool wait) {
  return batch.add(kernel,kernels_.at(kernel).kernel,grid,{128,1,1},args,wait);
}

Status Qwen4ZeVerify::project(ZeBatch& batch,const char* name,const ZeArg& x,const ZeArg& words,const ZeArg& scales,
    const ZeArg& y,uint32_t k,uint32_t n,bool wait) {
  return batch.add(name,kernels_.at("dense_proj_q8_m8").kernel,{(n+7)/8,1,1},{128,1,1},
      {x,words,scales,y,ZeArg::u32(k),ZeArg::u32(n),ZeArg::u32(width)},wait);
}

Status Qwen4ZeVerify::record_layer(ZeBatch& batch, uint32_t i) {
  batch.set_section("layer "+std::to_string(i));
  const auto p="blk."+std::to_string(i)+".";
  const uint32_t m=width, hidden=c_.hidden, streams=c_.hc_count, wide=hidden*streams, rank=c_.hc_rank;
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto f=[](float v) { return ZeArg::f32(v); };
  const auto add=[&](const char* kernel, std::array<uint32_t,3> grid, std::initializer_list<ZeArg> args,
                     bool wait=true) { return dispatch(batch,kernel,grid,args,wait); };

  if (i==c_.ple.layer) {
    ZERO_ASSIGN(key,w_.plain(p+"ple_key.weight",GgufType::BF16,wide,hidden));
    ZERO_ASSIGN(value,w_.plain(p+"ple_value.weight",GgufType::BF16,hidden,hidden));
    ZERO_ASSIGN(nk,w_.plain(p+"ple_norm_key.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(nq,w_.plain(p+"ple_norm_query.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(nc,w_.plain(p+"ple_norm_conv.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(conv,w_.widened(p+"ple_conv1d.weight",wide,c_.ple.conv_taps));
    ZERO_CHECK(add(ple_decoder_,{hidden/128,m,1},{rows_,buffer("embedding"),u(hidden)}));
    // The engram projections of every row at once: each weight row is read once, each token's sum as dense_bf16_decode takes it.
    ZERO_CHECK(add("dense_bf16_verify",{(wide+31)/32,1,1},{buffer("embedding"),*key,buffer("key"),u(hidden),u(wide),u(m)},false));
    ZERO_CHECK(add("dense_bf16_verify",{(hidden+31)/32,1,1},{buffer("embedding"),*value,buffer("value"),u(hidden),u(hidden),u(m)}));
    ZERO_CHECK(batch.add("ple_gate",kernels_.at("ple_gate").kernel,{streams,m,1},{64,1,1},
        {buffer("key"),buffer("residual"),buffer("value"),buffer("ple_gated"),buffer("ple_normed"),*nk,*nq,*nc,u(hidden),
         f(c_.epsilon),u(streams)}));
    // The history is read, not written; the commit appends the accepted tokens' normed inputs.
    if(!segments_.empty())ZERO_CHECK(joint_ple(batch,p,*conv));
    else {
    ZERO_ASSIGN(history,w_.state(p+"ple_history",size_t(wide)*(c_.ple.conv_taps-1)*c_.ple.ngram*4));
    ZERO_CHECK(add("ple_conv_batch",{wide/256,m,1},{buffer("ple_normed"),buffer("ple_gated"),*conv,*history,
        buffer("residual"),u(wide),u(c_.ple.conv_taps),u(c_.ple.ngram),u(m)}));
    ZERO_CHECK(commit_->add("ple_accept",kernels_.at("ple_accept").kernel,{wide/128,1,1},{128,1,1},
        {buffer("ple_normed"),*history,commit_step_,u(wide),u(c_.ple.conv_taps),u(c_.ple.ngram)},false));
    }
  }

  const uint32_t lows=rank+streams;
  const auto connect=[&](const std::string& prefix, auto&& block, auto&& finish)->Status {
    ZERO_ASSIGN(norm,w_.plain(prefix+"_norm.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(down,w_.q8(prefix+"_down_inject.weight",lows,wide));
    ZERO_ASSIGN(up,w_.packed(prefix+"_up.weight",GgufType::Q6_K,wide,rank));
    if (rank!=256 || hidden%32) return failure("Qwen4: unsupported hyper-connection shape");
    ZERO_CHECK(add("hc_down_verify",{qwen4_ze_hc_down_groups(lows,16),1,1},{buffer("residual"),*norm,*down.words,
        *down.scales,buffer("low"),buffer("norms"),u(hidden),u(lows),u(rank),f(1.f/float(streams)),f(c_.epsilon),u(m)}));
    // Four SIMD8 subgroups per stream each project two columns of the same gate tile.
    ZERO_CHECK(add("hc_up_q6k_m8",{hidden/8,1,1},{buffer("low"),*up,buffer("residual"),*norm,buffer("norms"),
        buffer("mixed"),u(hidden),u(lows),u(m)}));
    if(prefix.ends_with("hc_attn")) {
      if(!segments_.empty())ZERO_CHECK(joint_taps(batch,i));
      else if(taps_)ZERO_CHECK(taps_->record(batch,i,buffer("mixed"),step_,m));
    }
    ZERO_CHECK(block());
    return finish();
  };
  const auto combine=[&]()->Status {
    return add("hc_combine",{hidden/128,m*streams,1},{buffer("residual"),buffer("block"),ZeArg(buffer("low"),size_t(rank)*4),
        u(hidden),u(streams),u(lows)});
  };

  ZERO_CHECK(connect(p+"hc_attn",[&]()->Status {
    return c_.recurrent[i]?record_delta_net(batch,i):record_attention(batch,i);
  },combine));
  return connect(p+"hc_ffn",[&]()->Status { return record_experts(batch,i); },[&]()->Status {
    const auto& routes=w_.expert_buffer(i,buffer("routes"));
    // For Qwen4's shape one launch sums the experts and adds the streams, with the bits of the two.
    if (hidden==2048 && streams==4 && c_.experts_used==8)
      return add("moe_combine_decode",{hidden/128,m,1},{buffer("shared"),buffer("gate_sum"),buffer("outputs"),routes,
          buffer("block"),ZeArg(buffer("low"),size_t(rank)*4),buffer("residual"),u(lows)});
    ZERO_CHECK(add("moe_sum",{(hidden+127)/128,m,1},{buffer("shared"),buffer("gate_sum"),buffer("outputs"),routes,
        buffer("block"),u(hidden),u(c_.experts_used)}));
    return combine();
  });
}
}
