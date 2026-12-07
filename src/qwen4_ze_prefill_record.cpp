// One layer of the batched prompt graph, in the order of the one-token graph. Kernels that take
// one token are dispatched once per token (only the last of such a run waits).
#include "qwen4_ze_prefill.hpp"
#include "qwen4_ze_dense.hpp"

namespace zero {
Status Qwen4ZePrefill::record_layer(ZeBatch& batch, uint32_t i) {
  const auto p="blk."+std::to_string(i)+".";
  const uint32_t m=width, hidden=c_.hidden, streams=c_.hc_count, wide=hidden*streams, rank=c_.hc_rank;
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto f=[](float v) { return ZeArg::f32(v); };
  const auto buffer=[&](const char* name)->const ZeBuffer& { return *buffers_.at(name); };
  // `values` floats per token into a buffer of the chunk.
  const auto row=[&](const char* name, uint32_t t, size_t values) { return ZeArg(buffer(name),t*values*4); };
  const auto add=[&](const char* kernel, std::array<uint32_t,3> grid, uint32_t group,
                     std::initializer_list<ZeArg> args, bool wait=true) {
    return batch.add(kernel,kernels_.at(kernel).kernel,grid,{group,1,1},args,wait);
  };
  const auto each=[&](auto&& one)->Status {
    for (uint32_t t=0;t<m;++t) ZERO_CHECK(one(t,t+1==m));
    return {};
  };
  const ZeArg chunk(step_,0);
  const auto pack=[&](const ZeArg& in, const ZeArg& up, const ZeBuffer& out, const ZeArg& step, uint32_t rows,
                      uint32_t k, uint32_t flags) {
    return add("q8_pack",{(rows*(k/32)+127)/128,1,1},128,{in,up,out,step,u(rows),u(k),u(flags)});
  };
  // FP16 activations for the matrix engine: x (flags 1: SiLU(x) * gating), `pairs` pairs of values.
  const auto halves=[&](const ZeArg& in, const ZeArg& gating, const ZeBuffer& out, uint32_t pairs, uint32_t flags) {
    return add("f16_pack",{pairs/16,1,1},16,{in,gating,out,u(flags)});
  };
  // y = W x over the chunk, x already packed in the tiled int8 order.
  const auto xmx=[&](const ZeBuffer& x8, const ZeArg& words, const ZeArg& scales, const ZeArg& y, uint32_t k,
                     uint32_t n)->Status {
    if (k%256 || n%8) return failure("Qwen4: unsupported int8 projection shape");
    return add("q8_xmx",{(m+15)/16,(n+127)/128,1},64,{x8,words,scales,y,chunk,u(m),u(k),u(n)});
  };

  if (i==c_.ple.layer) {
    ZERO_ASSIGN(key,w_.plain(p+"ple_key.weight",GgufType::BF16,wide,hidden));
    ZERO_ASSIGN(value,w_.plain(p+"ple_value.weight",GgufType::BF16,hidden,hidden));
    ZERO_ASSIGN(nk,w_.plain(p+"ple_norm_key.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(nq,w_.plain(p+"ple_norm_query.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(nc,w_.plain(p+"ple_norm_conv.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(conv,w_.widened(p+"ple_conv1d.weight",wide,c_.ple.conv_taps));
    ZERO_ASSIGN(history,w_.state(p+"ple_history",size_t(wide)*(c_.ple.conv_taps-1)*c_.ple.ngram*4));
    // Every token's engram row, projected eight tokens at a time.
    for (uint32_t t=0;t<m;++t)
      ZERO_CHECK(add("ple_decode",{hidden/128,1,1},128,{ZeArg(rows_,t*row_bytes_),row("embedding",t,hidden),u(hidden)}));
    ZERO_CHECK(add("ple_bf16_batch",{(wide+15)/16,m/8,1},128,{buffer("embedding"),*key,buffer("key"),u(m),u(hidden),u(wide)}));
    ZERO_CHECK(add("ple_bf16_batch",{(hidden+15)/16,m/8,1},128,
        {buffer("embedding"),*value,buffer("value"),u(m),u(hidden),u(hidden)}));
    // The convolution carries history, so the tokens go through the rest of the engram one after another.
    for (uint32_t t=0;t<m;++t) {
      const auto normed=[&](const ZeArg& in, const ZeBuffer& weight, const ZeArg& out) {
        return add("hc_norm",{streams,1,1},128,{in,weight,out,u(hidden),f(c_.epsilon)});
      };
      ZERO_CHECK(normed(row("key",t,wide),*nk,row("key_normed",t,wide)));
      ZERO_CHECK(normed(row("residual",t,wide),*nq,row("query",t,wide)));
      ZERO_CHECK(add("ple_gate",{streams,1,1},128,{row("key_normed",t,wide),row("query",t,wide),
          row("value",t,hidden),row("ple_gated",t,wide),u(hidden)}));
      ZERO_CHECK(normed(row("ple_gated",t,wide),*nc,row("ple_normed",t,wide)));
      ZERO_CHECK(add("ple_conv",{wide/128,1,1},128,{row("ple_normed",t,wide),row("ple_gated",t,wide),*conv,*history,
          row("residual",t,wide),u(wide),u(c_.ple.conv_taps),u(c_.ple.ngram)}));
    }
  }

  const uint32_t lows=rank+streams;
  const auto connect=[&](const std::string& prefix, auto&& block)->Status {
    ZERO_ASSIGN(norm,w_.plain(prefix+"_norm.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(down,w_.q8(prefix+"_down_inject.weight",lows,wide));
    ZERO_ASSIGN(up,w_.packed(prefix+"_up.weight",GgufType::Q6_K,wide,rank));
    if (rank!=256) return failure("Qwen4: the Q6_K up matrix must be one block wide");
    ZERO_CHECK(each([&](uint32_t t, bool last) {
      return add("hc_norm",{streams,1,1},128,
          {row("residual",t,wide),*norm,row("normed",t,wide),u(hidden),f(c_.epsilon)},last);
    }));
    // Not a multiple of eight rows, so FP32 rather than the matrix engine.
    ZERO_CHECK(add("dense_exact8",{(lows+7)/8,(m+7)/8,1},128,
        {buffer("normed"),*down.words,*down.scales,buffer("low"),chunk,u(wide),u(lows)}));
    ZERO_CHECK(each([&](uint32_t t, bool last) {
      return add("hc_silu",{(lows+63)/64,1,1},64,{row("low",t,lows),u(rank),u(lows),f(1.f/float(streams))},last);
    }));
    ZERO_CHECK(add("hc_up_q6k_batch",{(wide+127)/128,m/8,1},128,
        {buffer("low"),*up,buffer("gate"),u(m),u(wide),u(lows),u(wide)}));
    ZERO_CHECK(each([&](uint32_t t, bool last) {
      return add("hc_mix",{hidden/128,1,1},128,
          {row("normed",t,wide),row("gate",t,wide),row("mixed",t,hidden),u(hidden),u(streams)},last);
    }));
    ZERO_CHECK(block());
    return each([&](uint32_t t, bool last) {
      return add("hc_combine",{wide/128,1,1},128,{row("residual",t,wide),row("block",t,hidden),
          ZeArg(buffer("low"),(size_t(t)*lows+rank)*4),u(hidden),u(streams)},last);
    });
  };

  const auto delta_net=[&]()->Status {
    const uint32_t state=c_.state_size, vh=c_.value_heads, heads=2*c_.key_heads+vh;
    const uint32_t channels=heads*state, inner=c_.inner;
    ZERO_ASSIGN(qkv,w_.packed(p+"attn_qkv_gate.weight",GgufType::Q5_K,channels+inner,hidden));
    ZERO_ASSIGN(rates,w_.q8(p+"ssm_beta_alpha.weight",2*vh,hidden));
    ZERO_ASSIGN(out,w_.q8(p+"ssm_out.weight",hidden,inner));
    ZERO_ASSIGN(conv,w_.plain(p+"ssm_conv1d.weight",GgufType::F32,channels,c_.conv_taps));
    ZERO_ASSIGN(dt,w_.plain(p+"ssm_dt.bias",GgufType::F32,1,vh));
    ZERO_ASSIGN(a,w_.plain(p+"ssm_a",GgufType::F32,1,vh));
    ZERO_ASSIGN(norm,w_.plain(p+"ssm_norm.weight",GgufType::F32,1,state));
    ZERO_ASSIGN(history,w_.state(p+"history",size_t(channels)*(c_.conv_taps-1)*4));
    ZERO_ASSIGN(memory,w_.state(p+"memory",size_t(vh)*state*state*4));
    // One matrix holds the projection and the gate; the kernels after it want them apart.
    ZERO_ASSIGN(block_bytes,qwen4_ze_block_bytes(GgufType::Q5_K));
    const size_t gate_rows=size_t(channels)*(hidden/256)*block_bytes;
    // The recurrent state amplifies FP16 rounding of these activations, so each goes to the matrix
    // engine as FP16 value plus FP16 rounding error, in two passes.
    if (channels%8 || inner%8) return failure("Qwen4: unsupported batched Q5_K shape");
    ZERO_CHECK(halves(buffer("mixed"),buffer("mixed"),buffer("x16"),m*hidden/2,0));
    ZERO_CHECK(halves(buffer("mixed"),buffer("mixed"),buffer("x16lo"),m*hidden/2,2));
    for (uint32_t part=0;part<2;++part) {
      const auto q5k=[&](const ZeArg& matrix, const ZeBuffer& y, uint32_t n) {
        return add("dense_q5k_f16",{(m+7)/8,(n+127)/128,1},64,
            {buffer(part?"x16lo":"x16"),matrix,y,u(m),u(hidden),u(n),u(part)});
      };
      ZERO_CHECK(q5k(*qkv,buffer("qkv"),channels));
      ZERO_CHECK(q5k(ZeArg(*qkv,gate_rows),buffer("z"),inner));
    }
    ZERO_CHECK(pack(buffer("mixed"),buffer("mixed"),buffer("x8"),chunk,m,hidden,5));
    ZERO_CHECK(xmx(buffer("x8"),*rates.words,*rates.scales,buffer("beta"),hidden,vh));
    ZERO_CHECK(xmx(buffer("x8"),ZeArg(*rates.words,size_t(vh)*hidden),ZeArg(*rates.scales,size_t(vh)*hidden/16),
        buffer("alpha"),hidden,vh));
    ZERO_CHECK(add("conv",{heads,1,1},128,{buffer("qkv"),*conv,buffer("conv"),*history,chunk,u(heads),
        u(2*c_.key_heads),u(0)}));
    ZERO_CHECK(add("gdn",{state/16,vh,1},128,{buffer("conv"),*dt,*a,buffer("delta"),*memory,buffer("alpha"),
        buffer("beta"),buffer("qkv") /* deltas: unused */,chunk,u(vh),u(c_.key_heads),u(0)}));
    ZERO_CHECK(add("gdn_out_sigmoid",{vh,m,1},128,{buffer("delta"),*norm,buffer("z"),buffer("gated"),chunk,u(vh)}));
    ZERO_CHECK(pack(buffer("gated"),buffer("gated"),buffer("wide8"),chunk,m,inner,5));
    return xmx(buffer("wide8"),*out.words,*out.scales,buffer("block"),inner,hidden);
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
    ZERO_CHECK(pack(buffer("mixed"),buffer("mixed"),buffer("x8"),chunk,m,hidden,5));
    ZERO_CHECK(xmx(buffer("x8"),*wq.words,*wq.scales,buffer("qg"),hidden,2*d*heads));
    ZERO_CHECK(xmx(buffer("x8"),*wk.words,*wk.scales,buffer("k"),hidden,d*kv));
    ZERO_CHECK(xmx(buffer("x8"),*wv.words,*wv.scales,buffer("v"),hidden,d*kv));
    ZERO_CHECK(add("attn_prep",{heads+kv,m,1},128,{buffer("qg"),*qn,*kn,buffer("q"),buffer("k"),buffer("v"),*keys,
        *values,chunk,u(heads),u(kv),u(d),u(c_.rope_dims)}));
    // Each token attends to the cache up to its own position.
    ZERO_CHECK(each([&](uint32_t t, bool last) {
      return add("attn_g8",{kv,segments,1},128,{row("q",t,size_t(heads)*d),
          row("partials",t,size_t(heads)*segments*(d+2)),*keys,*values,ZeArg(step_,(t+1)*16),u(kv)},last);
    }));
    ZERO_CHECK(add("attn_merge",{heads,m,1},128,{buffer("partials"),buffer("qg"),buffer("attended"),chunk,u(heads),
        u(d),u(segments)}));
    ZERO_CHECK(pack(buffer("attended"),buffer("attended"),buffer("wide8"),chunk,m,d*heads,5));
    return xmx(buffer("wide8"),*wo.words,*wo.scales,buffer("block"),d*heads,hidden);
  };

  const auto experts=[&]()->Status {
    const uint32_t n=c_.experts, used=c_.experts_used, w=c_.expert_width, shared=c_.shared_width;
    const size_t rows=size_t(n)*w;
    ZERO_ASSIGN(router,w_.plain(p+"ffn_gate_inp.weight",GgufType::F32,n,hidden));
    ZERO_ASSIGN(shared_row,w_.plain(p+"ffn_gate_inp_shexp.weight",GgufType::F32,1,hidden));
    ZERO_ASSIGN(gate,w_.packed(p+"ffn_gate_exps.weight",GgufType::IQ4_XS,rows,hidden));
    ZERO_ASSIGN(up,w_.packed(p+"ffn_up_exps.weight",GgufType::IQ4_XS,rows,hidden));
    ZERO_ASSIGN(down,w_.grouped(p+"ffn_down_exps.weight",size_t(n)*hidden,w));
    ZERO_ASSIGN(sg,w_.q8(p+"ffn_gate_shexp.weight",shared,hidden));
    ZERO_ASSIGN(su,w_.q8(p+"ffn_up_shexp.weight",shared,hidden));
    ZERO_ASSIGN(sd,w_.q8(p+"ffn_down_shexp.weight",hidden,shared));
    ZERO_CHECK(add("moe_router_batch",{(n+15)/16,m/8,1},128,
        {buffer("mixed"),*router,buffer("logits"),u(m),u(hidden),u(n),u(n)}));
    // One row; each token's value 16 floats apart, as moe_sum reads it.
    ZERO_CHECK(add("moe_router_batch",{1,m/8,1},128,
        {buffer("mixed"),*shared_row,buffer("gate_sum"),u(m),u(hidden),u(1),u(16)}));
    ZERO_CHECK(add("moe_top",{m,1,1},16,{buffer("logits"),buffer("routes"),u(n),u(used)}));
    ZERO_CHECK(add("moe_group",{n/16,1,1},16,{buffer("routes"),buffer("counts"),buffer("order"),u(m),u(used),u(m)}));
    ZERO_CHECK(halves(buffer("mixed"),buffer("mixed"),buffer("x16"),m*hidden/2,0));
    const std::array<uint32_t,3> tiles{m/8,(w+127)/128,n};
    ZERO_CHECK(add("moe_iq4xs_f16",tiles,64,{buffer("x16"),*gate,buffer("counts"),buffer("order"),buffer("e_gate"),
        u(hidden),u(w),u(used),u(m)}));
    ZERO_CHECK(add("moe_iq4xs_f16",tiles,64,{buffer("x16"),*up,buffer("counts"),buffer("order"),buffer("e_up"),
        u(hidden),u(w),u(used),u(m)}));
    ZERO_CHECK(halves(buffer("e_gate"),buffer("e_up"),buffer("slot16"),m*used*w/2,1));  // SiLU(gate) * up
    ZERO_CHECK(add("moe_q4k_f16",{m/8,(hidden+127)/128,n},64,{buffer("slot16"),*down,buffer("counts"),buffer("order"),
        buffer("outputs"),u(w),u(hidden),u(m)}));
    ZERO_CHECK(pack(buffer("mixed"),buffer("mixed"),buffer("x8"),chunk,m,hidden,5));
    ZERO_CHECK(xmx(buffer("x8"),*sg.words,*sg.scales,buffer("s_gate"),hidden,shared));
    ZERO_CHECK(xmx(buffer("x8"),*su.words,*su.scales,buffer("s_up"),hidden,shared));
    ZERO_CHECK(pack(buffer("s_gate"),buffer("s_up"),buffer("wide8"),chunk,m,shared,7));  // SiLU(gate) * up
    ZERO_CHECK(xmx(buffer("wide8"),*sd.words,*sd.scales,buffer("shared"),shared,hidden));
    return each([&](uint32_t t, bool last) {
      return add("moe_sum",{(hidden+127)/128,1,1},128,{row("shared",t,hidden),row("gate_sum",t,16),
          row("outputs",t,size_t(used)*hidden),row("routes",t,2*used),row("block",t,hidden),u(hidden),u(used)},last);
    });
  };

  ZERO_CHECK(connect(p+"hc_attn",[&]()->Status { return c_.recurrent[i]?delta_net():attention(); }));
  return connect(p+"hc_ffn",experts);
}
}
