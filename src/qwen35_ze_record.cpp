// The per-width dispatch graph of the Level Zero runner. Layer order follows the Vulkan graph and the CPU reference.
#include "qwen35_ze.hpp"
#include "qwen35_step.hpp"
#include "specialization_ids.hpp"

#include <algorithm>

namespace zero {
Status Qwen35Ze::open(Graph& g, uint32_t width, uint32_t capacity) {
  g.width=width;
  ZERO_ASSIGN(batch,ZeBatch::create(*ctx_,capacity?capacity:48*c_.blocks+32+(draft_.length?256:0)));
  g.owned.emplace(std::move(batch));
  g.batch=&*g.owned;
  ZERO_ASSIGN(step,host(4)); g.step=step;
  // The draft check keeps the four-word header of the id list: its join and decide kernels address ids after it.
  ZERO_ASSIGN(ids,host(g.deferred?4+(width+3)/4*4:width)); g.ids=ids;
  return {};
}

// Single tokens run the Q8_0 matvec; batches pack the input to int8 once and share it across projections.
Status Qwen35Ze::dense(Graph& g, const ZeBuffer& x, std::initializer_list<Projection> projections, const ZeBuffer* up) {
  const uint32_t m=g.width, k=projections.begin()->w.k;
  for (const auto& p:projections) if (p.w.k!=k) return failure("projections with one input need one width");
  if (m==1) {
    if (up) return failure("SwiGLU folding needs the batched path");
    // The projections read one input and write separate outputs: only the last waits.
    size_t left=projections.size();
    for (const auto& p:projections)
      ZERO_CHECK(g.batch->add(p.name,k_.dense,{(p.w.n+15)/16,1,1},{128,1,1},
          {x,*p.w.payload,*p.w.scales,*p.y,ZeArg::u32(k),ZeArg::u32(p.w.n)},--left==0));
    return {};
  }
  if (g.split) {
    // BF16 split: dense_pack writes the row flags and three BF16 planes of the input once; dense_xmx projects every unflagged row on the
    // matrix engine and dense_fallback recomputes flagged rows in FP32 (the Vulkan --exact prompt path, bit for bit).
    if (up) return failure("SwiGLU folding needs the int8 path");
    auto& planes=g.packs[k];
    if (!planes) { ZERO_ASSIGN(buffer,zeros(size_t(m)+3*size_t(m)*(k/2))); planes=buffer; }
    ZERO_CHECK(g.batch->add(projections.begin()->name+" pack",k_.dense_pack,{m,1,1},{128,1,1},
        {x,*planes,*g.step,ZeArg::u32(m),ZeArg::u32(k)}));
    for (const auto& p:projections) {
      if (k%16 || p.w.n%8) return failure("unsupported projection shape: "+p.name);
      ZERO_CHECK(g.batch->add(p.name,k_.dense_xmx,{(m+15)/16,(p.w.n+127)/128,1},{64,1,1},
          {*planes,*p.w.payload,*p.w.scales,*p.y,*g.step,ZeArg::u32(m),ZeArg::u32(k),ZeArg::u32(p.w.n)}));
      ZERO_CHECK(g.batch->add(p.name+" fallback",k_.dense_fallback,{(p.w.n+7)/8,1,1},{128,1,1},
          {x,*p.w.payload,*p.w.scales,*p.y,*g.step,*planes,ZeArg::u32(k),ZeArg::u32(p.w.n)}));
    }
    return {};
  }
  if (g.exact) {
    // FP32 projections, four tokens per group: the draft check computes every row as a decode step would.
    for (const auto& p:projections) {
      if (up) return failure("SwiGLU folding needs the int8 path");
      // Up to four tokens per group keeps the arithmetic of the 4-token kernel cheap; wider checks read each weight once per eight.
      ZERO_CHECK(g.batch->add(p.name,m<=4?k_.dense_exact:k_.dense_exact8,{(p.w.n+7)/8,m<=4?(m+3)/4:(m+7)/8,1},{128,1,1},
          {x,*p.w.payload,*p.w.scales,*p.y,*g.step,ZeArg::u32(k),ZeArg::u32(p.w.n)}));
    }
    return {};
  }
  // M*(K/32) scale words, [block][token], then M*K/4 words of int8.
  auto& cached=g.packs[k];
  if (!cached) { ZERO_ASSIGN(buffer,zeros(size_t(m)*(k/32+k/4))); cached=buffer; }
  ZERO_CHECK(g.batch->add(projections.begin()->name+" pack",k_.q8_pack,{(m*(k/32)+127)/128,1,1},{128,1,1},
      {x,up?*up:x,*cached,*g.step,ZeArg::u32(m),ZeArg::u32(k),ZeArg::u32((up?3u:1u)|4u)}));  // bit 4: the tiled order q8_xmx reads
  size_t left=projections.size();
  for (const auto& p:projections) {
    if (k%256 || p.w.n%8 || m%8) return failure("unsupported int8 projection shape: "+p.name);
    ZERO_CHECK(g.batch->add(p.name,k_.q8_xmx,{(m+15)/16,(p.w.n+127)/128,1},{64,1,1},
        {*cached,*p.w.payload,*p.w.scales,*p.y,*g.step,ZeArg::u32(m),ZeArg::u32(k),ZeArg::u32(p.w.n)},--left==0));
  }
  return {};
}

// flags: 1 adds `delta` into the stream first, 2 starts from the stream; 4 handles the last live row only.
Status Qwen35Ze::record_norm(Graph& g, const std::string& name, const ZeBuffer* delta, const ZeBuffer& out, bool last_row) {
  ZERO_ASSIGN(weight,floats(name,c_.hidden));
  const uint32_t flags=(delta?1u:2u)|(last_row?4u:0u);
  return g.batch->add(name,k_.norm,{last_row?1u:g.width,1,1},{128,1,1},
      {delta?*delta:*g.stream,*weight,out,*g.stream,*g.step,ZeArg::u32(c_.hidden),ZeArg::u32(flags)});
}

Status Qwen35Ze::record_delta_net(Graph& g, const std::string& p, const ZeBuffer& x, const ZeBuffer& mixed_out) {
  const uint32_t m=g.width, width=c_.state_size, vh=c_.value_heads, keys=c_.key_heads*width;
  const uint32_t channels=2*keys+c_.inner, heads=channels/width;
  ZERO_ASSIGN(wqkv,matrix(p+"attn_qkv.weight",c_.hidden,channels));
  ZERO_ASSIGN(wz,matrix(p+"attn_gate.weight",c_.hidden,c_.inner));
  ZERO_ASSIGN(walpha,matrix(p+"ssm_alpha.weight",c_.hidden,vh));
  ZERO_ASSIGN(wbeta,matrix(p+"ssm_beta.weight",c_.hidden,vh));
  ZERO_ASSIGN(wout,matrix(p+"ssm_out.weight",c_.inner,c_.hidden));
  ZERO_ASSIGN(kernel,floats(p+"ssm_conv1d.weight",size_t(channels)*c_.conv_taps));
  ZERO_ASSIGN(dt,floats(p+"ssm_dt.bias",vh));
  ZERO_ASSIGN(a,floats(p+"ssm_a",vh));
  ZERO_ASSIGN(norm,floats(p+"ssm_norm.weight",width));
  ZERO_ASSIGN(history,state(p+"history",size_t(channels)*(c_.conv_taps-1)));
  ZERO_ASSIGN(memory,state(p+"state",size_t(vh)*width*width));
  ZERO_ASSIGN(qkv,zeros(size_t(m)*channels));
  ZERO_ASSIGN(z,zeros(size_t(m)*c_.inner));
  ZERO_ASSIGN(alpha,zeros(size_t(m)*vh));
  ZERO_ASSIGN(beta,zeros(size_t(m)*vh));
  ZERO_ASSIGN(mixed,zeros(size_t(m)*channels));
  ZERO_ASSIGN(o,zeros(size_t(m)*c_.inner));
  ZERO_ASSIGN(gated,zeros(size_t(m)*c_.inner));
  const uint32_t flags=g.deferred?3u:1u;
  ZERO_ASSIGN(deltas,zeros(g.deferred?size_t(m)*c_.inner:1));  // only the draft check keeps per-token deltas
  ZERO_CHECK(dense(g,x,{{p+"qkv",wqkv,qkv},{p+"z",wz,z},{p+"alpha",walpha,alpha},{p+"beta",wbeta,beta}}));
  ZERO_CHECK(g.batch->add(p+"conv",k_.conv,{heads,1,1},{128,1,1},
      {*qkv,*kernel,*mixed,*history,*g.step,ZeArg::u32(heads),ZeArg::u32(2*c_.key_heads),ZeArg::u32(flags)}));
  ZERO_CHECK(g.batch->add(p+"gdn",k_.gdn,{width/16,vh,1},{128,1,1},
      {*mixed,*dt,*a,*o,*memory,*alpha,*beta,*deltas,*g.step,ZeArg::u32(vh),ZeArg::u32(c_.key_heads),ZeArg::u32(flags)}));
  if (g.deferred) {
    // After the check, the accepted rows (the commit step) advance the convolution history and the state.
    g.commits.push_back([=,this](ZeBatch& batch, const ZeBuffer& commit)->Status {
      ZERO_CHECK(batch.add(p+"conv commit",k_.conv_commit,{(channels+127)/128,1,1},{128,1,1},
          {*qkv,*history,commit,ZeArg::u32(channels)}));
      return batch.add(p+"gdn commit",k_.gdn_commit,{width/8,vh,1},{128,1,1},
          {*mixed,*dt,*a,*memory,*alpha,*deltas,commit,ZeArg::u32(vh),ZeArg::u32(c_.key_heads)});
    });
  }
  ZERO_CHECK(g.batch->add(p+"gdn_out",k_.gdn_out,{vh,m,1},{128,1,1},{*o,*norm,*z,*gated,*g.step,ZeArg::u32(vh)}));
  return dense(g,*gated,{{p+"ssm_out",wout,&mixed_out}});
}

Status Qwen35Ze::record_attention(Graph& g, const std::string& p, const ZeBuffer& x, const ZeBuffer& mixed_out) {
  const uint32_t m=g.width, d=c_.head_dim, heads=c_.heads, kv=c_.kv_heads;
  ZERO_ASSIGN(wq,matrix(p+"attn_q.weight",c_.hidden,2*d*heads));
  ZERO_ASSIGN(wk,matrix(p+"attn_k.weight",c_.hidden,d*kv));
  ZERO_ASSIGN(wv,matrix(p+"attn_v.weight",c_.hidden,d*kv));
  ZERO_ASSIGN(wo,matrix(p+"attn_output.weight",d*heads,c_.hidden));
  ZERO_ASSIGN(q_norm,floats(p+"attn_q_norm.weight",d));
  ZERO_ASSIGN(k_norm,floats(p+"attn_k_norm.weight",d));
  ZERO_ASSIGN(keys,state(p+"keys",size_t(positions_)*kv*d));
  ZERO_ASSIGN(values,state(p+"values",size_t(positions_)*kv*d));
  ZERO_ASSIGN(qg,zeros(size_t(m)*2*d*heads));
  ZERO_ASSIGN(k,zeros(size_t(m)*d*kv));
  ZERO_ASSIGN(v,zeros(size_t(m)*d*kv));
  ZERO_ASSIGN(q,zeros(size_t(m)*d*heads));
  ZERO_ASSIGN(out,zeros(size_t(m)*d*heads));
  ZERO_CHECK(dense(g,x,{{p+"qg",wq,qg},{p+"k",wk,k},{p+"v",wv,v}}));
  ZERO_CHECK(g.batch->add(p+"prep",k_.attn_prep,{heads+kv,m,1},{128,1,1},
      {*qg,*q_norm,*k_norm,*q,*k,*v,*keys,*values,*g.step,ZeArg::u32(heads),ZeArg::u32(kv),ZeArg::u32(d),ZeArg::u32(c_.rope_dims)}));
  // Narrow graphs split the keys so a single token still fills the device; with one segment,
  // four tokens share each key and value read (the same arithmetic per token).
  const uint32_t segments=std::clamp(128u/(kv*m),1u,32u), per_group=segments==1?4u:1u;
  ZERO_ASSIGN(parts,zeros(size_t(m)*heads*segments*(d+2)));
  ZERO_CHECK(g.batch->add(p+"attention",per_group==4?k_.attn4:k_.attn1,{(m+per_group-1)/per_group,kv,segments},{per_group==4?256u:128u,1,1},
      {*q,*parts,*keys,*values,*g.step,ZeArg::u32(heads),ZeArg::u32(kv)}));
  ZERO_CHECK(g.batch->add(p+"attention merge",k_.attn_merge,{heads,m,1},{128,1,1},
      {*parts,*qg,*out,*g.step,ZeArg::u32(heads),ZeArg::u32(d),ZeArg::u32(segments)}));
  return dense(g,*out,{{p+"o",wo,&mixed_out}});
}

Status Qwen35Ze::record_feed_forward(Graph& g, const std::string& p, const ZeBuffer& x, const ZeBuffer& mixed_out) {
  const uint32_t m=g.width;
  ZERO_ASSIGN(wgate,matrix(p+"ffn_gate.weight",c_.hidden,c_.intermediate));
  ZERO_ASSIGN(wup,matrix(p+"ffn_up.weight",c_.hidden,c_.intermediate));
  ZERO_ASSIGN(wdown,matrix(p+"ffn_down.weight",c_.intermediate,c_.hidden));
  ZERO_ASSIGN(gate,zeros(size_t(m)*c_.intermediate));
  ZERO_ASSIGN(up,zeros(size_t(m)*c_.intermediate));
  ZERO_CHECK(dense(g,x,{{p+"gate",wgate,gate},{p+"up",wup,up}}));
  // Batches fold SiLU(gate) * up into the int8 pack of the down projection's input.
  if (m>1 && !g.exact && !g.split) return dense(g,*gate,{{p+"down",wdown,&mixed_out}},up);
  ZERO_ASSIGN(act,zeros(size_t(m)*c_.intermediate));
  // swiglu takes four values per work-item.
  if (c_.intermediate%4) return failure("Qwen3.5: the intermediate width must be a multiple of 4");
  ZERO_CHECK(g.batch->add(p+"swiglu",k_.swiglu,{(m*c_.intermediate/4+127)/128,1,1},{128,1,1},
      {*gate,*up,*act,*g.step,ZeArg::u32(c_.intermediate)}));
  return dense(g,*act,{{p+"down",wdown,&mixed_out}});
}

// Output norm over the last live row, the vocabulary projection and greedy selection. Prompt chunks gate them.
Status Qwen35Ze::record_head(Graph& g, const ZeBuffer* delta) {
  ZERO_ASSIGN(head,matrix(c_.output_weight,c_.hidden,c_.vocab));
  ZERO_ASSIGN(x,zeros(size_t(g.width)*c_.hidden));
  if (g.every_row) {
    // Drafting needs each row's hidden state; this norm also closes the stream.
    ZERO_ASSIGN(hidden,zeros(size_t(g.width)*c_.hidden)); g.hidden=hidden;
    ZERO_CHECK(record_norm(g,"output_norm.weight",delta,*hidden));
    delta=nullptr;
    if (g.deferred) {  // the draft check needs logits for every row
      ZERO_ASSIGN(rows,zeros(size_t(g.width)*c_.vocab)); g.logits=rows;
      return dense(g,*hidden,{{"lm_head",head,rows}});
    }
  } else {
    g.hidden=x;
  }
  ZERO_ASSIGN(logits,zeros(c_.vocab)); g.logits=logits;
  const uint32_t tiles=(c_.vocab+1023)/1024, chunks=(c_.vocab+INKLING_SAMPLE_CHUNK-1)/INKLING_SAMPLE_CHUNK;
  ZERO_ASSIGN(partials,zeros(size_t(tiles)*2)); g.partials=partials;
  ZERO_ASSIGN(state,host(16)); g.state=state;
  ZERO_ASSIGN(params,host(sizeof(SampleParams)/4)); g.params=params;
  ZERO_ASSIGN(token,host(1)); g.token=token;
  ZERO_ASSIGN(sample_partials,zeros(size_t(chunks)*INKLING_SAMPLE_BINS)); g.sample_partials=sample_partials;
  if (g.width>1) { ZERO_ASSIGN(gate,ZeGate::create(*ctx_)); g.head_gate.emplace(std::move(gate)); g.batch->set_gate(&*g.head_gate); }
  ZERO_CHECK(record_norm(g,"output_norm.weight",delta,*x,true));
  ZERO_CHECK(g.batch->add("lm_head",k_.dense,{(head.n+15)/16,1,1},{128,1,1},
      {*x,*head.payload,*head.scales,*logits,ZeArg::u32(head.k),ZeArg::u32(head.n)}));
  ZERO_CHECK(g.batch->add("argmax partials",k_.greedy,{tiles,1,1},{128,1,1},
      {*logits,*partials,*state,ZeArg::u32(c_.vocab),ZeArg::u32(0),ZeArg::u32(tiles)}));
  ZERO_CHECK(g.batch->add("argmax merge",k_.greedy,{1,1,1},{128,1,1},
      {*logits,*partials,*state,ZeArg::u32(c_.vocab),ZeArg::u32(1),ZeArg::u32(tiles)}));
  // Temperature and top-p sampling over the same logits, skipped while the temperature is zero.
  ZERO_ASSIGN(sample_gate,ZeGate::create(*ctx_)); g.sample_gate.emplace(std::move(sample_gate));
  g.batch->set_gate(&*g.sample_gate);
  const auto pass=[&](uint32_t mode,uint32_t groups)->Status {
    return g.batch->add("sample",k_.sample,{groups,1,1},{128,1,1},
        {*logits,*state,*sample_partials,*params,*token,ZeArg::u32(c_.vocab),ZeArg::u32(mode)});
  };
  ZERO_CHECK(pass(0,1));
  for (int narrowing=0;narrowing<6;++narrowing) { ZERO_CHECK(pass(1,chunks)); ZERO_CHECK(pass(2,1)); }
  ZERO_CHECK(pass(3,chunks)); ZERO_CHECK(pass(4,1)); ZERO_CHECK(pass(5,1));
  g.batch->set_gate(nullptr);
  return {};
}

Status Qwen35Ze::record(Graph& g) {
  ZERO_ASSIGN(stream,zeros(size_t(g.width)*c_.hidden)); g.stream=stream;
  ZERO_ASSIGN(x,zeros(size_t(g.width)*c_.hidden));
  ZERO_ASSIGN(mixed,zeros(size_t(g.width)*c_.hidden));
  ZERO_ASSIGN(table,matrix("token_embd.weight",c_.hidden,c_.vocab));
  ZERO_CHECK(g.batch->add("token embedding",k_.embedding,{g.width,1,1},{128,1,1},
      {ZeArg(*g.ids,g.deferred?16:0),*table.payload,*table.scales,*stream,ZeArg::u32(g.width),ZeArg::u32(c_.hidden),ZeArg::u32(c_.vocab)}));
  const ZeBuffer* delta=nullptr;
  // Each norm adds the previous sublayer's output into the residual stream.
  for (uint32_t i=0;i<c_.blocks;++i) {
    const auto p="blk."+std::to_string(i)+".";
    ZERO_CHECK(record_norm(g,p+"attn_norm.weight",delta,*x));
    ZERO_CHECK(c_.recurrent[i]?record_delta_net(g,p,*x,*mixed):record_attention(g,p,*x,*mixed));
    ZERO_CHECK(record_norm(g,p+"post_attention_norm.weight",mixed,*x));
    ZERO_CHECK(record_feed_forward(g,p,*x,*mixed));
    delta=mixed;
  }
  return record_head(g,delta);
}
}
