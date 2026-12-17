// One layer, and the head, of the verify trunk: the one-token graph's dispatches with each module's m-token
// kernel where one exists (bit-identical per token) and the one-token kernel once per token where none does.
// Only verification needs to replay a partially accepted delta-net sequence.
#include "speculation/verify.hpp"
#include "runner/hc_prefill.hpp"
#include "layers/moe.hpp"
#include "layers/attn.hpp"
#include "cli/model_sampler.hpp"

namespace zero {
Status Qwen4ZeVerify::record_layer(ZeBatch& batch, uint32_t i) {
  batch.set_section("layer "+std::to_string(i));
  const auto p="blk."+std::to_string(i)+".";
  const uint32_t m=width, hidden=c_.hidden, streams=c_.hc_count, wide=hidden*streams, rank=c_.hc_rank;
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto f=[](float v) { return ZeArg::f32(v); };
  const auto buffer=[&](const char* name)->const ZeBuffer& { return *buffers_.at(name); };
  const auto add=[&](const char* kernel, std::array<uint32_t,3> grid, std::initializer_list<ZeArg> args,
                     bool wait=true) {
    return batch.add(kernel,kernels_.at(kernel).kernel,grid,{128,1,1},args,wait);
  };
  const ZeArg run(step_,0);
  // Smaller kernels operate on disjoint panels within the same graph. Strides count 32-bit words.
  const uint32_t panel=std::min(m,max_width), tile=std::min(m,prefix_panel);
  const auto row=[](const ZeBuffer& b,uint32_t first,size_t stride) { return ZeArg(b,first*stride*4); };
  const auto q8=[&](const char* name, const ZeBuffer& x, const ZeArg& words, const ZeArg& scales, const ZeBuffer& y,
                    uint32_t k, uint32_t n, bool wait=true)->Status {
    if (m>=prefix_panel && n%16==0 && k%256==0 && n<65536 && k<65536) {
      for (uint32_t t=0;t<m;t+=tile)
        ZERO_CHECK(batch.add(name,kernels_.at("dense_proj_q8_m16").kernel,{n/16,1,1},{128,1,1},
            {row(x,t,k),words,scales,row(y,t,n),u(k),u(n)},wait && t+tile==m));
      return {};
    }
    for (uint32_t t=0;t<m;t+=panel)
      ZERO_CHECK(batch.add(name,kernels_.at("dense_proj_q8_m").kernel,{m>4?(n+7)/8:(n+15)/16,1,1},{128,1,1},
          {row(x,t,k),words,scales,row(y,t,n),u(k),u(n),u(panel)},wait && t+panel==m));
    return {};
  };
  const auto bf16=[&](const ZeBuffer& x,const ZeBuffer& weights,const ZeBuffer& y,uint32_t n,bool wait=true)->Status {
    for (uint32_t t=0;t<m;t+=tile)
      ZERO_CHECK(add("ple_bf16_m",{(n+31)/32,1,1},
          {row(x,t,hidden),weights,row(y,t,n),u(hidden),u(n),u(tile)},wait && t+tile==m));
    return {};
  };
  const auto normed=[&](const ZeArg& in, const ZeBuffer& weight, const ZeArg& out) {
    return add("hc_norm",{streams*m,1,1},{in,weight,out,u(hidden),f(c_.epsilon),u(streams)});
  };

  if (i==c_.ple.layer) {
    ZERO_ASSIGN(key,w_.plain(p+"ple_key.weight",GgufType::BF16,wide,hidden));
    ZERO_ASSIGN(value,w_.plain(p+"ple_value.weight",GgufType::BF16,hidden,hidden));
    ZERO_ASSIGN(nk,w_.plain(p+"ple_norm_key.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(nq,w_.plain(p+"ple_norm_query.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(nc,w_.plain(p+"ple_norm_conv.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(conv,w_.widened(p+"ple_conv1d.weight",wide,c_.ple.conv_taps));
    ZERO_CHECK(add(ple_decoder_,{hidden/128,m,1},{rows_,buffer("embedding"),u(hidden)}));
    ZERO_CHECK(bf16(buffer("embedding"),*key,buffer("key"),wide,false));
    ZERO_CHECK(bf16(buffer("embedding"),*value,buffer("value"),hidden));
    ZERO_CHECK(normed(buffer("key"),*nk,buffer("key_normed")));
    ZERO_CHECK(normed(buffer("residual"),*nq,buffer("query")));
    ZERO_CHECK(add("ple_gate",{streams,m,1},
        {buffer("key_normed"),buffer("query"),buffer("value"),buffer("ple_gated"),u(hidden),u(streams)}));
    ZERO_CHECK(normed(buffer("ple_gated"),*nc,buffer("ple_normed")));
    // The history is read, not written; the commit appends the accepted tokens' normed inputs.
    if(!segments_.empty())ZERO_CHECK(joint_ple(batch,p,*conv));
    else {
    ZERO_ASSIGN(history,w_.state(p+"ple_history",size_t(wide)*(c_.ple.conv_taps-1)*c_.ple.ngram*4));
    ZERO_CHECK(add("ple_conv_m",{wide/128,1,1},{buffer("ple_normed"),buffer("ple_gated"),*conv,*history,
        buffer("residual"),u(wide),u(c_.ple.conv_taps),u(c_.ple.ngram),u(m)}));
    ZERO_CHECK(commit_->add("ple_accept",kernels_.at("ple_accept").kernel,{wide/128,1,1},{128,1,1},
        {buffer("ple_normed"),*history,commit_step_,u(wide),u(c_.ple.conv_taps),u(c_.ple.ngram)},false));
    }
  }

  const uint32_t lows=rank+streams;
  const HcPrefill hc{batch,kernels_,buffers_,m,c_.epsilon,c_.layers,c_.ple.layer};
  const auto connect=[&](const std::string& prefix,bool prepared,const std::string& next,auto&& block)->Status {
    ZERO_ASSIGN(norm,w_.plain(prefix+"_norm.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(down,w_.q8(prefix+"_down_inject.weight",lows,wide));
    ZERO_ASSIGN(up,w_.packed(prefix+"_up.weight",GgufType::Q6_K,wide,rank));
    if (rank!=256 || hidden%32) return failure("Qwen4: unsupported hyper-connection shape");
    // The full tile shares each residual across eight Q8 rows and each Q6_K gate pair across all tokens.
    const uint32_t tokens=exact_hc()?m:panel;
    if (exact_hc()) ZERO_CHECK(hc.down(*norm,down,prepared));
    else for (uint32_t t=0;t<m;t+=tokens)
      ZERO_CHECK(add("hc_down_q8_m",{(lows+1)/2,1,1},{row(buffer("residual"),t,wide),*norm,*down.words,*down.scales,
          row(buffer("low"),t,lows),row(buffer("norms"),t,streams),u(hidden),u(lows),u(rank),f(1.f/float(streams)),
          f(c_.epsilon),u(tokens)},t+tokens==m));
    // Each SIMD8 subgroup projects four columns in the 32-token kernel and two otherwise.
    const uint32_t columns=tokens==prefix_width?16u:8u;
    for (uint32_t t=0;t<m;t+=tokens)
      ZERO_CHECK(add("hc_up_q6k_m",{hidden/columns,1,1},{row(buffer("low"),t,lows),*up,row(buffer("residual"),t,wide),
          *norm,row(buffer("norms"),t,streams),row(buffer("mixed"),t,hidden),u(hidden),u(lows),u(tokens)},t+tokens==m));
    if(prefix.ends_with("hc_attn")) {
      if(!segments_.empty())ZERO_CHECK(joint_taps(batch,i));
      else if(taps_)ZERO_CHECK(taps_->record(batch,i,buffer("mixed"),step_,m));
    }
    ZERO_CHECK(block());
    if (exact_hc()) return hc.combine(w_,next);
    return add("hc_combine",{hidden/128,m*streams,1},{buffer("residual"),buffer("block"),ZeArg(buffer("low"),size_t(rank)*4),
        u(hidden),u(streams),u(lows)});
  };

  const auto delta_net=[&]()->Status {
    const uint32_t state=c_.state_size, vh=c_.value_heads, kh=c_.key_heads, heads=2*kh+vh;
    const uint32_t channels=heads*state, inner=c_.inner;
    ZERO_ASSIGN(qkv,w_.packed(p+"attn_qkv_gate.weight",GgufType::Q5_K,channels+inner,hidden));
    ZERO_ASSIGN(rates,w_.q8(p+"ssm_beta_alpha.weight",2*vh,hidden));
    ZERO_ASSIGN(out,w_.q8(p+"ssm_out.weight",hidden,inner));
    ZERO_ASSIGN(conv,w_.plain(p+"ssm_conv1d.weight",GgufType::F32,channels,c_.conv_taps));
    ZERO_ASSIGN(dt,w_.plain(p+"ssm_dt.bias",GgufType::F32,1,vh));
    ZERO_ASSIGN(a,w_.plain(p+"ssm_a",GgufType::F32,1,vh));
    ZERO_ASSIGN(norm,w_.plain(p+"ssm_norm.weight",GgufType::F32,1,state));
    // Only deferred updates need to retain the recurrence inputs across layers.
    const bool direct=kernels_.contains("gdn_prefill");
    const auto work=[&](const char* key,size_t count)->Result<const ZeBuffer*> {
      if (direct) return buffers_.at(key);
      return scratch(p+key,count);
    };
    ZERO_ASSIGN(input,work("qkv",size_t(m)*channels));
    ZERO_ASSIGN(mixed,work("conv",size_t(m)*channels));
    ZERO_ASSIGN(alpha,work("alpha",size_t(m)*vh));
    // The beta and alpha halves apart, and the projection and its gate into separate buffers, as the kernels
    // after them want.
    ZERO_CHECK(q8("gdn_beta",buffer("mixed"),*rates.words,*rates.scales,buffer("beta"),hidden,vh,false));
    ZERO_CHECK(q8("gdn_alpha",buffer("mixed"),ZeArg(*rates.words,size_t(vh)*hidden),
        ZeArg(*rates.scales,size_t(vh)*hidden/16),*alpha,hidden,vh,false));
    for (uint32_t t=0;t<m;t+=tile)
      ZERO_CHECK(add("dense_q5k_m",{(channels+inner+15)/16,1,1},{row(buffer("mixed"),t,hidden),*qkv,
          row(*input,t,channels),row(buffer("z"),t,inner),u(hidden),u(channels+inner),u(channels),u(tile)},t+tile==m));
    if (!segments_.empty()) {
      ZERO_ASSIGN(deltas,scratch(p+"deltas",size_t(m)*vh*state));
      ZERO_CHECK(joint_gdn(batch,p,*input,*mixed,*alpha,*deltas,*conv,*dt,*a));
    } else {
      ZERO_ASSIGN(history,w_.state(p+"history",size_t(channels)*(c_.conv_taps-1)*4));
      ZERO_ASSIGN(memory,w_.state(p+"memory",size_t(vh)*state*state*4));
      ZERO_CHECK(add("conv",{heads,1,1},{*input,*conv,*mixed,*history,run,u(heads),u(2*kh),u(direct?0:2)}));
      if (direct) {
        ZERO_CHECK(add("gdn_prefill",{state/128,vh,1},
            {*mixed,*dt,*a,buffer("delta"),*memory,*alpha,buffer("beta"),run}));
      } else {
        ZERO_ASSIGN(deltas,scratch(p+"deltas",size_t(m)*vh*state));
        ZERO_CHECK(add("gdn",{state/16,vh,1},{*mixed,*dt,*a,buffer("delta"),*memory,*alpha,buffer("beta"),*deltas,run,
            u(vh),u(kh),u(2)}));
        ZERO_CHECK(commit_->add("conv_commit",kernels_.at("conv_commit").kernel,{(channels+127)/128,1,1},{128,1,1},
            {*input,*history,commit_step_,u(channels)},false));
        ZERO_CHECK(commit_->add("gdn_accept",kernels_.at("gdn_accept").kernel,{state/16,vh,1},{128,1,1},
            {*mixed,*dt,*a,*memory,*alpha,*deltas,commit_step_,u(vh),u(kh)},false));
      }
    }
    ZERO_CHECK(add("gdn_out_sigmoid",{(vh+15)/16,m,1},{buffer("delta"),*norm,buffer("z"),buffer("gated"),run,u(vh)}));
    return q8("gdn_proj",buffer("gated"),*out.words,*out.scales,buffer("block"),inner,hidden);
  };

  const auto attention=[&]()->Status {
    const uint32_t d=c_.head_dim, heads=c_.heads, kv=c_.kv_heads, segments=qwen4_attn_segments;
    ZERO_ASSIGN(wq,w_.q8(p+"attn_q.weight",2*d*heads,hidden));
    ZERO_ASSIGN(wk,w_.q8(p+"attn_k.weight",d*kv,hidden));
    ZERO_ASSIGN(wv,w_.q8(p+"attn_v.weight",d*kv,hidden));
    ZERO_ASSIGN(wo,w_.q8(p+"attn_output.weight",hidden,d*heads));
    ZERO_ASSIGN(qn,w_.plain(p+"attn_q_norm.weight",GgufType::F32,1,d));
    ZERO_ASSIGN(kn,w_.plain(p+"attn_k_norm.weight",GgufType::F32,1,d));
    ZERO_ASSIGN(keys,w_.cache(p+"keys"));
    ZERO_ASSIGN(values,w_.cache(p+"values"));
    // The indexer as decode records it (Qwen4ZeAttn): its projections with ple_bf16_m (ple_bf16 per token), its keys, the
    // sparse path behind sparse_gate_ and attn_g8 behind dense_gate_.
    const uint32_t iw=qwen4_qsa_width, iq=qwen4_qsa_heads*iw, blocks=c_.indexer_top_k/c_.pool;
    ZERO_ASSIGN(index_q,w_.plain(p+"indexer.q_proj.weight",GgufType::BF16,iq,hidden));
    ZERO_ASSIGN(index_k,w_.plain(p+"indexer.k_proj.weight",GgufType::BF16,iw,hidden));
    ZERO_ASSIGN(index_qn,w_.plain(p+"indexer.q_norm.weight",GgufType::F32,1,iw));
    ZERO_ASSIGN(index_kn,w_.plain(p+"indexer.k_norm.weight",GgufType::F32,1,iw));
    ZERO_ASSIGN(raw,w_.cache(p+"index_keys"));
    ZERO_ASSIGN(pooled,w_.cache(p+"index_pooled"));
    ZERO_CHECK(q8("attn_qg",buffer("mixed"),*wq.words,*wq.scales,buffer("qg"),hidden,2*d*heads,false));
    ZERO_CHECK(q8("attn_k",buffer("mixed"),*wk.words,*wk.scales,buffer("k"),hidden,d*kv,false));
    ZERO_CHECK(q8("attn_v",buffer("mixed"),*wv.words,*wv.scales,buffer("v"),hidden,d*kv,false));
    ZERO_CHECK(bf16(buffer("mixed"),*index_k,buffer("index_k"),iw,false));
    batch.set_gate(&*sparse_gate_);
    ZERO_CHECK(bf16(buffer("mixed"),*index_q,buffer("index_q"),iq));
    batch.set_gate(nullptr);
    if(!segments_.empty())ZERO_CHECK(joint_attn(batch,p,*qn,*kn,*index_qn,*index_kn));
    else {
    ZERO_CHECK(add("attn_prep",{heads+kv,m,1},{buffer("qg"),*qn,*kn,buffer("q"),buffer("k"),buffer("v"),*keys,*values,
        run,u(heads),u(kv),u(d),u(c_.rope_dims)},false));
    ZERO_CHECK(add("qsa_keys",{m,1,1},{buffer("index_q"),buffer("index_k"),*raw,*pooled,*index_qn,*index_kn,run,
        u(c_.rope_dims),u(blocks)}));
    // Each token attends to the cache up to its own position, or to the cells it selected; grid z is the token,
    // whose step entry follows the run's.
    const uint32_t cells=qwen4_qsa_row(blocks);
    batch.set_gate(&*sparse_gate_);
    ZERO_CHECK(add("qsa_score",{qwen4_qsa_groups(stride_),1,m},{buffer("index_q"),*pooled,buffer("scores"),
        ZeArg(step_,16),u(blocks),u(stride_)}));
    ZERO_CHECK(add("qsa_select",{m,1,1},{buffer("scores"),buffer("cells"),ZeArg(step_,16),u(blocks),u(stride_),
        u(cells)}));
    ZERO_CHECK(add("attn_qsa",{kv,m,segments},{buffer("q"),buffer("partials"),*keys,*values,buffer("cells"),u(cells),
        u(kv)}));
    batch.set_gate(&*dense_gate_);
    ZERO_CHECK(add("attn_g8",{kv,m,segments},{buffer("q"),buffer("partials"),*keys,*values,ZeArg(step_,16),u(kv)}));
    batch.set_gate(nullptr);
    }
    ZERO_CHECK(add("attn_merge",{heads,m,1},{buffer("partials"),buffer("qg"),buffer("attended"),run,u(heads),u(d),
        u(segments)}));
    return q8("attn_out",buffer("attended"),*wo.words,*wo.scales,buffer("block"),d*heads,hidden);
  };

  const auto experts=[&]()->Status {
    const auto& routes=w_.expert_buffer(i,buffer("routes"));
    const uint32_t n=c_.experts, used=c_.experts_used, width_=c_.expert_width, shared=c_.shared_width;
    ZERO_ASSIGN(router,w_.router(p+"ffn_gate_inp.weight",n,hidden));
    ZERO_ASSIGN(shared_row,w_.router(p+"ffn_gate_inp_shexp.weight",1,hidden));
    ZERO_ASSIGN(router_rows,qwen4_router_rows(*router,n,hidden));
    ZERO_ASSIGN(shared_rows,qwen4_router_rows(*shared_row,1,hidden));
    ZERO_ASSIGN(planes,w_.expert_planes(c_,i,false));
    const auto [gate,up,down]=planes;
    ZERO_ASSIGN(sg,w_.q8(p+"ffn_gate_shexp.weight",shared,hidden));
    ZERO_ASSIGN(su,w_.q8(p+"ffn_up_shexp.weight",shared,hidden));
    ZERO_ASSIGN(sd,w_.q8(p+"ffn_down_shexp.weight",hidden,shared));
    if (used>16 || n>256 || width_%128 || hidden%128) return failure("Qwen4: unsupported mixture-of-experts shape");
    constexpr uint32_t high=0x80000000u;
    if (kernels_.contains("moe_router_decode") && hidden==2048 && router_rows==(high|256u) && shared_rows==(high|1u)) {
      ZERO_CHECK(add("moe_router_decode",{17,m,1},{buffer("mixed"),*router,*shared_row,buffer("logits"),buffer("gate_sum")},false));
    } else for (uint32_t t=0;t<m;t+=panel) {
      ZERO_CHECK(add("moe_router_m",{(n+15)/16,1,1},{row(buffer("mixed"),t,hidden),*router,row(buffer("logits"),t,n),
          u(panel),u(hidden),u(router_rows),u(n)},false));
      ZERO_CHECK(batch.add("shared_router_m",kernels_.at("moe_router_m").kernel,{1,1,1},{128,1,1},
          {row(buffer("mixed"),t,hidden),*shared_row,row(buffer("gate_sum"),t,16),u(panel),u(hidden),u(shared_rows),u(16)},false));
    }
    ZERO_CHECK(q8("shared_gate",buffer("mixed"),*sg.words,*sg.scales,buffer("s_gate"),hidden,shared,false));
    ZERO_CHECK(q8("shared_up",buffer("mixed"),*su.words,*su.scales,buffer("s_up"),hidden,shared));
    ZERO_CHECK(batch.add("moe_top",kernels_.at("moe_top").kernel,{m,1,1},{16,1,1},
        {buffer("logits"),routes,u(n),u(used)},false));
    // ZERO_ZE_ROUTES=1: each layer's routes kept in the log (a measurement of the experts a step reads).
    if (route_log_) ZERO_CHECK(add("route_log",{(m*2*used+127)/128,1,1},{routes,*route_log_,u(m*2*used),u(i*m*2*used)},false));
    // swiglu takes four values per work-item.
    if (shared%4) return failure("Qwen4: the shared expert width must be a multiple of 4");
    ZERO_CHECK(add("swiglu",{(m*shared/4+127)/128,1,1},{buffer("s_gate"),buffer("s_up"),buffer("s_act"),run,u(shared)}));
    if (auto* cache=w_.experts()) ZERO_CHECK(cache->record(batch,i,routes,m));
    // Both projections elect the first matching slot per expert. Above 16 matches in a
    // 32-token tile they elect one per half, bounding the number of live FP32 sums.
    const uint32_t iq_rows=wide_experts()?32:128;
    if (exact_experts())
      ZERO_CHECK(batch.add(m==prefix_width?"moe_iq4xs_m32":"moe_iq4xs_m16",kernels_.at("moe_iq4xs_m").kernel,{width_/iq_rows,m*used,1},{iq_rows,1,1},
          {buffer("mixed"),*gate,*up,routes,buffer("e_act")},false));
    else for (uint32_t t=0;t<m;t+=panel)
      ZERO_CHECK(batch.add("moe_iq4xs_m",kernels_.at("moe_iq4xs_m").kernel,{width_/iq_rows,panel*used,1},{iq_rows,1,1},
          {row(buffer("mixed"),t,hidden),*gate,*up,row(routes,t,2*used),row(buffer("e_act"),t,used*width_),
           u(hidden),u(width_),u(used),u(panel)},false));
    ZERO_CHECK(q8("shared_down",buffer("s_act"),*sd.words,*sd.scales,buffer("shared"),shared,hidden));
    if (exact_experts())
      ZERO_CHECK(batch.add(m==prefix_width?"moe_q4k_m32":"moe_q4k_m16",kernels_.at("moe_q4k_m").kernel,{hidden/128,m*used,1},{128,1,1},
          {buffer("e_act"),*down,routes,buffer("outputs")}));
    else for (uint32_t t=0;t<m;t+=panel)
      ZERO_CHECK(add("moe_q4k_m",{(hidden+127)/128,panel*used,1},{row(buffer("e_act"),t,used*width_),*down,
          row(routes,t,2*used),row(buffer("outputs"),t,used*hidden),u(width_),u(hidden),u(width_),u(used),u(panel)},t+panel==m));
    return add("moe_sum",{(hidden+127)/128,m,1},{buffer("shared"),buffer("gate_sum"),buffer("outputs"),routes,
        buffer("block"),u(hidden),u(used)});
  };

  ZERO_CHECK(connect(p+"hc_attn",hc.prepared(i),p+"hc_ffn",[&]()->Status { return c_.recurrent[i]?delta_net():attention(); }));
  return connect(p+"hc_ffn",true,hc.next_attention(i),experts);
}

Status Qwen4ZeVerify::record_head(ZeBatch& batch) {
  batch.set_section("head");
  const uint32_t m=width, hidden=c_.hidden, streams=c_.hc_count, wide=hidden*streams, rank=c_.hc_rank;
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto f=[](float v) { return ZeArg::f32(v); };
  const auto buffer=[&](const char* name)->const ZeBuffer& { return *buffers_.at(name); };
  const auto add=[&](const char* kernel, std::array<uint32_t,3> grid, std::initializer_list<ZeArg> args,
                     bool wait=true) {
    return batch.add(kernel,kernels_.at(kernel).kernel,grid,{128,1,1},args,wait);
  };
  ZERO_ASSIGN(norm,w_.plain("output_hc_norm.weight",GgufType::F32,1,wide));
  ZERO_ASSIGN(down,w_.q8("output_hc_down.weight",rank,wide));
  ZERO_ASSIGN(up,w_.q8("output_hc_up.weight",wide,rank));
  ZERO_ASSIGN(output,w_.packed("output.weight",GgufType::Q6_K,c_.vocab,hidden));
  // The head mixer as one-token decoding runs it (no inject rows, a Q8_0 up matrix and a separate mix).
  ZERO_CHECK(add("hc_norm",{streams*m,1,1},{buffer("residual"),*norm,buffer("normed"),u(hidden),f(c_.epsilon),
      u(streams)},false));
  ZERO_CHECK(add("hc_down_q8_m",{(rank+1)/2,1,1},{buffer("residual"),*norm,*down.words,*down.scales,buffer("low"),
      buffer("norms"),u(hidden),u(rank),u(rank),f(1.f/float(streams)),f(c_.epsilon),u(m)}));
  ZERO_CHECK(batch.add("hc_up",kernels_.at("dense_proj_q8_m").kernel,{m>4?(wide+7)/8:(wide+15)/16,1,1},{128,1,1},
      {buffer("low"),*up.words,*up.scales,buffer("gate"),u(rank),u(wide),u(m)}));
  ZERO_CHECK(add("hc_mix",{m*hidden/128,1,1},{buffer("normed"),buffer("gate"),buffer("mixed"),u(hidden),u(streams)}));
  ZERO_CHECK(batch.add("output",kernels_.at("dense_q6k_m").kernel,{(c_.vocab+15)/16,1,1},{128,1,1},
      {buffer("mixed"),*output,buffer("vocab_logits"),u(hidden),u(c_.vocab),u(m)}));
  // Grid Y selects a row: dependent passes stay separate, independent rows share a dispatch.
  const uint32_t tiles=(c_.vocab+1023)/1024;
  for (uint32_t pass=0;pass<2;++pass)
    ZERO_CHECK(add("greedy",{pass?1:tiles,m,1},
        {buffer("vocab_logits"),buffer("vocab_partials"),picks_,u(c_.vocab),u(pass),u(tiles)}));
  // With draws (the gate open), each row samples after its greedy choice with the passes one-token decoding
  // uses for nucleus sampling: the row's logits, its state after the choice, its partials, its draw and its
  // token. The rows run each pass side by side.
  const uint32_t chunks=(c_.vocab+kSampleChunk-1)/kSampleChunk;
  const auto pass=[&](uint32_t mode, uint32_t groups)->Status {
    return add("sample",{groups,m,1},{buffer("vocab_logits"),picks_,buffer("sample_partials"),params_,
        sampled_,u(c_.vocab),u(mode)});
  };
  batch.set_gate(&*sample_gate_);
  ZERO_CHECK(pass(0,1));
  for (int narrowing=0;narrowing<6;++narrowing) { ZERO_CHECK(pass(1,chunks)); ZERO_CHECK(pass(2,1)); }
  ZERO_CHECK(pass(3,chunks)); ZERO_CHECK(pass(4,1)); ZERO_CHECK(pass(5,1));
  batch.set_gate(nullptr);
  return {};
}
}
