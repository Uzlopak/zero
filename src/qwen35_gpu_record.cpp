// The per-width dispatch graph. Layer order follows the CPU reference.
#include "qwen35_gpu.hpp"
#include "specialization_ids.hpp"

#include <algorithm>

namespace zero {
Status Qwen35Gpu::dense(Graph& g, const Buffer& x, std::initializer_list<Projection> projections) {
  const uint32_t m=g.width, q8=uint32_t(GgufType::Q8_0);
  const uint32_t k=projections.begin()->w.k;
  if (m>1 && !g.exact && options_.int8) {
    // M*(K/32) scale words, then M*K/4 words of int8.
    auto& cached=g.packs[k];
    if (!cached) { ZERO_ASSIGN(buffer,zeros(size_t(m)*(k/32+k/4))); cached=buffer; }
    ZERO_CHECK(g.batch->add(projections.begin()->name+" pack","qwen35_q8_pack",{m,k,1,1,1},
        {(m*(k/32)+127)/128,1,1},{{0,x},{3,*cached,true},{10,*g.step}}));
    for (const auto& p:projections) {
      if (p.w.k!=k || k%32 || p.w.n%8) return failure("unsupported int8 projection shape: "+p.name);
      ZERO_CHECK(g.batch->add(p.name,"qwen35_q8_xmx",{m,k,p.w.n,1,1},{(m+15)/16,(p.w.n+63)/64,1},
          {{0,*cached},{1,*p.w.payload},{2,*p.w.scales},{3,*p.y,true},{10,*g.step}}));
    }
    return {};
  }
  const bool xmx=m>1 && !g.exact && options_.xmx && ctx_->xmx_bfloat16_supported() && ctx_->xmx_anv_accumulator_layout();
  const Buffer* pack=nullptr;
  if (xmx) {
    // M uint row flags, then three M*K/2 uint BF16 residual planes.
    auto& cached=g.packs[k];
    if (!cached) { ZERO_ASSIGN(buffer,zeros(m+3ull*m*k/2)); cached=buffer; }
    pack=cached;
    ZERO_CHECK(g.batch->add(projections.begin()->name+" pack","dense_input_pack",{m,k,1,1,q8},{m,1,1},
        {{0,x},{10,*g.step},{15,*pack,true}}));
  }
  for (const auto& p:projections) {
    const PipelineSpec spec{m,p.w.k,p.w.n,1,q8};
    if (p.w.k!=k) return failure("projections with one input need one width");
    if (m==1) {
      ZERO_CHECK(g.batch->add(p.name,"dense_proj",spec,{(p.w.n+7)/8,1,1},
          {{0,x},{1,*p.w.payload},{2,*p.w.scales},{3,*p.y,true}}));
    } else if (!xmx) {
      ZERO_CHECK(g.batch->add(p.name,"dense_prefill_simd",spec,{(p.w.n+7)/8,(m+3)/4,1},
          {{0,x},{1,*p.w.payload},{2,*p.w.scales},{3,*p.y,true},{10,*g.step}}));
    } else {
      ZERO_CHECK(g.batch->add(p.name,"dense_prefill_xmx",spec,
          {(p.w.n+INKLING_DENSE_XMX_ROWS-1)/INKLING_DENSE_XMX_ROWS,
           (m+INKLING_DENSE_XMX_TOKENS-1)/INKLING_DENSE_XMX_TOKENS,1},
          {{1,*p.w.payload},{2,*p.w.scales},{3,*p.y,true},{10,*g.step},{15,*pack}}));
      // Rows the BF16 split cannot represent exactly keep FP32 arithmetic.
      ZERO_CHECK(g.batch->add(p.name+" fallback","dense_prefill_fallback",spec,{(p.w.n+7)/8,(m+3)/4,1},
          {{0,x},{1,*p.w.payload},{2,*p.w.scales},{3,*p.y,true},{10,*g.step},{15,*pack}}));
    }
  }
  return {};
}

Status Qwen35Gpu::record_norm(Graph& g, const std::string& name, const Buffer* delta, const Buffer& out,
    bool last_row) {
  ZERO_ASSIGN(weight,floats(name,c_.hidden));
  const uint32_t flags=(delta?1u:2u)|(last_row?4u:0u);
  return g.batch->add(name,"qwen35_norm",{g.width,c_.hidden,1,1,flags},{last_row?1u:g.width,1,1},
      {{0,delta?*delta:*g.stream},{1,*weight},{3,out,true},{4,*g.stream,delta!=nullptr},{10,*g.step}});
}

Status Qwen35Gpu::record_delta_net(Graph& g, const std::string& p, const Buffer& x, const Buffer& mixed_out) {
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
  ZERO_CHECK(dense(g,x,{{p+"qkv",wqkv,qkv},{p+"z",wz,z},{p+"alpha",walpha,alpha},{p+"beta",wbeta,beta}}));
  const uint32_t flags=g.deferred?3u:1u;
  ZERO_ASSIGN(deltas,zeros(g.deferred?size_t(m)*c_.inner:1));
  ZERO_CHECK(g.batch->add(p+"conv","qwen35_conv",{m,width,heads,2*c_.key_heads,flags},{heads,1,1},
      {{0,*qkv},{1,*kernel},{3,*mixed,true},{4,*history,true},{10,*g.step}}));
  ZERO_CHECK(g.batch->add(p+"gdn","qwen35_gdn",{m,width,vh,c_.key_heads,flags},{width/8,vh,1},
      {{0,*mixed},{1,*dt},{2,*a},{3,*o,true},{4,*memory,true},{5,*alpha},{6,*beta},{7,*deltas,true},{10,*g.step}}));
  if (g.deferred) {
    ZERO_CHECK(g.commit->add(p+"conv commit","qwen35_conv_commit",{m,width,heads,1,1},{(channels+127)/128,1,1},
        {{0,*qkv},{4,*history,true},{10,*g.commit_step}}));
    ZERO_CHECK(g.commit->add(p+"gdn commit","qwen35_gdn_commit",{m,width,vh,c_.key_heads,1},{width/8,vh,1},
        {{0,*mixed},{1,*dt},{2,*a},{4,*memory,true},{5,*alpha},{7,*deltas},{10,*g.commit_step}}));
  }
  ZERO_CHECK(g.batch->add(p+"gdn_out","qwen35_gdn_out",{m,width,vh,1,1},{vh,m,1},
      {{0,*o},{1,*norm},{2,*z},{3,*gated,true},{10,*g.step}}));
  return dense(g,*gated,{{p+"ssm_out",wout,&mixed_out}});
}

Status Qwen35Gpu::record_attention(Graph& g, const std::string& p, const Buffer& x, const Buffer& mixed_out) {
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
  ZERO_CHECK(g.batch->add(p+"prep","qwen35_attn_prep",{m,d,heads,kv,c_.rope_dims},{heads+kv,m,1},
      {{0,*qg},{1,*q_norm},{2,*k_norm},{3,*q,true},{4,*k},{5,*v},{6,*keys,true},{7,*values,true},{10,*g.step}}));
  ZERO_CHECK(g.batch->add(p+"attention","qwen35_attn",{m,d,heads,kv,1},{heads,m,1},
      {{0,*q},{1,*qg},{3,*out,true},{6,*keys},{7,*values},{10,*g.step}}));
  return dense(g,*out,{{p+"o",wo,&mixed_out}});
}

Status Qwen35Gpu::record_feed_forward(Graph& g, const std::string& p, const Buffer& x, const Buffer& mixed_out) {
  const uint32_t m=g.width;
  ZERO_ASSIGN(wgate,matrix(p+"ffn_gate.weight",c_.hidden,c_.intermediate));
  ZERO_ASSIGN(wup,matrix(p+"ffn_up.weight",c_.hidden,c_.intermediate));
  ZERO_ASSIGN(wdown,matrix(p+"ffn_down.weight",c_.intermediate,c_.hidden));
  ZERO_ASSIGN(gate,zeros(size_t(m)*c_.intermediate));
  ZERO_ASSIGN(up,zeros(size_t(m)*c_.intermediate));
  ZERO_ASSIGN(act,zeros(size_t(m)*c_.intermediate));
  ZERO_CHECK(dense(g,x,{{p+"gate",wgate,gate},{p+"up",wup,up}}));
  ZERO_CHECK(g.batch->add(p+"swiglu","qwen35_swiglu",{m,1,c_.intermediate,1,1},{(m*c_.intermediate+127)/128,1,1},
      {{0,*gate},{1,*up},{3,*act,true},{10,*g.step}}));
  return dense(g,*act,{{p+"down",wdown,&mixed_out}});
}

Status Qwen35Gpu::record(Graph& g, uint32_t width) {
  g.width=width;
  ZERO_ASSIGN(batch,KernelBatch::create(*ctx_,48*c_.blocks+32));
  g.batch=std::make_unique<KernelBatch>(std::move(batch));
  ZERO_ASSIGN(step,zeros(4)); g.step=step;
  ZERO_ASSIGN(stream,zeros(size_t(width)*c_.hidden)); g.stream=stream;
  ZERO_ASSIGN(x,zeros(size_t(width)*c_.hidden));
  ZERO_ASSIGN(mixed,zeros(size_t(width)*c_.hidden));
  // A deferred graph checks drafts, so it needs logits for every row.
  const uint32_t rows=g.deferred?width:1;
  ZERO_ASSIGN(logits,zeros(size_t(rows)*c_.vocab)); g.logits=logits;
  if (g.deferred) {
    ZERO_ASSIGN(commit,KernelBatch::create(*ctx_,2*c_.blocks));
    g.commit=std::make_unique<KernelBatch>(std::move(commit));
    ZERO_ASSIGN(count,zeros(4)); g.commit_step=count;
  }
  ZERO_CHECK(record_embedding(g));
  // Each norm adds the previous sublayer's output into the residual stream.
  const Buffer* delta=nullptr;
  for (uint32_t i=0;i<c_.blocks;++i) {
    const auto p="blk."+std::to_string(i)+".";
    ZERO_CHECK(g.batch->set_scope({p+(c_.recurrent[i]?"GatedDeltaNet":"attention"),int32_t(i),-1,int32_t(2*i)}));
    ZERO_CHECK(record_norm(g,p+"attn_norm.weight",delta,*x));
    ZERO_CHECK(c_.recurrent[i]?record_delta_net(g,p,*x,*mixed):record_attention(g,p,*x,*mixed));
    ZERO_CHECK(record_norm(g,p+"post_attention_norm.weight",mixed,*x));
    ZERO_CHECK(g.batch->set_scope({p+"FFN",int32_t(i),-1,int32_t(2*i+1)}));
    ZERO_CHECK(record_feed_forward(g,p,*x,*mixed));
    delta=mixed;
  }
  ZERO_CHECK(g.batch->set_scope({"output norm + LM head"}));
  ZERO_ASSIGN(head,matrix("output.weight",c_.hidden,c_.vocab));
  const auto lm_head=[&](const Buffer& in)->Status {
    return g.batch->add("lm_head","dense_proj",{1,head.k,head.n,1,uint32_t(GgufType::Q8_0)},{(head.n+7)/8,1,1},
        {{0,in},{1,*head.payload},{2,*head.scales},{3,*logits,true}});
  };
  if (g.every_row) {
    // Drafting needs each row's hidden state; the norm also closes the stream.
    ZERO_ASSIGN(hidden,zeros(size_t(width)*c_.hidden)); g.hidden=hidden;
    ZERO_CHECK(record_norm(g,"output_norm.weight",delta,*hidden));
    if (g.deferred) {
      ZERO_CHECK(dense(g,*hidden,{{"lm_head",head,logits}}));
    } else {
      ZERO_CHECK(record_norm(g,"output_norm.weight",nullptr,*x,true));
      ZERO_CHECK(lm_head(*x));
    }
  } else {
    // Only the last live token needs logits.
    ZERO_CHECK(record_norm(g,"output_norm.weight",delta,*x,true));
    ZERO_CHECK(lm_head(*x));
    g.hidden=x;
  }
  if (options_.select && !g.deferred) ZERO_CHECK(record_selection(g));
  ZERO_CHECK(repack_->flush());
  if (g.commit) ZERO_CHECK(g.commit->prepare(0,true));
  return g.batch->prepare(0,true);
}

// The token embedding, dequantized on the GPU into the residual stream.
Status Qwen35Gpu::record_embedding(Graph& g) {
  ZERO_ASSIGN(table,matrix("token_embd.weight",c_.hidden,c_.vocab));
  // A four-word header, then the row IDs in groups of four.
  ZERO_ASSIGN(ids,zeros(4+(g.width+3)/4*4)); g.ids=ids;
  ZERO_ASSIGN(unused,zeros(4));
  // Format 1 of embedding_norm writes the raw rows.
  return g.batch->add("token embedding","embedding_norm",{g.width,table.k,table.n,1,1},{g.width,1,1},
      {{0,*ids},{1,*table.payload},{2,*table.scales},{3,*g.stream,true},{4,*unused},{5,*unused},{11,*unused}});
}

// Greedy partials and merge, then the temperature/top-p sampler over row 0.
Status Qwen35Gpu::record_selection(Graph& g) {
  const uint32_t visible=options_.visible?std::min(options_.visible,c_.vocab):c_.vocab;
  const uint32_t tiles=(visible+INKLING_GREEDY_CHUNK-1)/INKLING_GREEDY_CHUNK;
  ZERO_ASSIGN(partials,zeros(size_t(tiles)*2)); g.partials=partials;
  ZERO_ASSIGN(draw,zeros(sizeof(SampleParams)/4)); g.draw=draw;
  ZERO_ASSIGN(token,zeros(1)); g.token=token;
  ZERO_ASSIGN(one,zeros(4));
  ZERO_ASSIGN(sampler,GpuSampler::create(*ctx_,visible));
  g.sampler.emplace(std::move(sampler));
  ZERO_CHECK(g.batch->add("argmax partials","inkling_greedy",{1,c_.vocab,visible,1,0},{tiles,1,1},
      {{0,*g.logits},{1,*partials,true},{10,*one}}));
  ZERO_CHECK(g.batch->add("argmax merge","inkling_greedy",{1,c_.vocab,visible,1,1},{1,1,1},
      {{1,*partials},{2,g.sampler->argmax(),true},{10,*one}}));
  return g.sampler->record(*g.batch,*g.logits,*draw,*token);
}

// The block after the trunk predicts the next token from a token and the
// trunk's previous hidden row, with its own attention cache.
Status Qwen35Gpu::record_draft(Graph& g, uint32_t width, bool head) {
  g.width=width;
  ZERO_ASSIGN(batch,KernelBatch::create(*ctx_,64));
  g.batch=std::make_unique<KernelBatch>(std::move(batch));
  const auto p="blk."+std::to_string(c_.blocks)+".";
  ZERO_ASSIGN(step,zeros(4)); g.step=step;
  ZERO_ASSIGN(joined,zeros(size_t(width)*2*c_.hidden)); g.joined=joined;
  ZERO_ASSIGN(stream,zeros(size_t(width)*c_.hidden)); g.stream=stream;
  ZERO_ASSIGN(x,zeros(size_t(width)*c_.hidden));
  ZERO_ASSIGN(mixed,zeros(size_t(width)*c_.hidden));
  ZERO_ASSIGN(hidden,zeros(size_t(width)*c_.hidden)); g.hidden=hidden;
  ZERO_ASSIGN(project,matrix(p+"nextn.eh_proj.weight",2*c_.hidden,c_.hidden));
  ZERO_CHECK(g.batch->set_scope({"draft block"}));
  ZERO_CHECK(dense(g,*joined,{{p+"eh_proj",project,stream}}));
  ZERO_CHECK(record_norm(g,p+"attn_norm.weight",nullptr,*x));
  ZERO_CHECK(record_attention(g,p,*x,*mixed));
  ZERO_CHECK(record_norm(g,p+"post_attention_norm.weight",mixed,*x));
  ZERO_CHECK(record_feed_forward(g,p,*x,*mixed));
  ZERO_CHECK(record_norm(g,p+"nextn.shared_head_norm.weight",mixed,*hidden));
  if (head) {
    if (width!=1) return failure("the draft head takes one row");
    ZERO_ASSIGN(output,matrix("output.weight",c_.hidden,c_.vocab));
    ZERO_ASSIGN(logits,zeros(c_.vocab)); g.logits=logits;
    ZERO_CHECK(g.batch->add("draft lm_head","dense_proj",{1,output.k,output.n,1,uint32_t(GgufType::Q8_0)},
        {(output.n+7)/8,1,1},{{0,*hidden},{1,*output.payload},{2,*output.scales},{3,*logits,true}}));
  }
  ZERO_CHECK(repack_->flush());
  return g.batch->prepare(0,true);
}
}
