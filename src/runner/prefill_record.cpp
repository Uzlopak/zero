// One layer of the batched prompt graph. The engram computes its pointwise stages over the chunk,
// then its causal convolution reads the prior history and the chunk's inputs before committing history.
#include "runner/prefill.hpp"
#include "layers/moe.hpp"
#include "layers/dense.hpp"

namespace zero {
Status Qwen4ZePrefill::record_layer(ZeBatch& batch, uint32_t i, uint32_t layers) {
  batch.set_section("layer "+std::to_string(i));
  const auto p="blk."+std::to_string(i)+".";
  const uint32_t m=width, hidden=c_.hidden, streams=c_.hc_count, wide=hidden*streams, rank=c_.hc_rank;
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto f=[](float v) { return ZeArg::f32(v); };
  const auto buffer=[&](const char* name)->const ZeBuffer& { return *buffers_.at(name); };
  const auto add=[&](const char* kernel, std::array<uint32_t,3> grid, uint32_t group,
                     std::initializer_list<ZeArg> args, bool wait=true) {
    return batch.add(kernel,kernels_.at(kernel).kernel,grid,{group,1,1},args,wait);
  };
  const ZeArg chunk(step_,0);
  const auto& input=buffer(precise_prefill_?"wide16":"x8");
  const auto& projected=buffer(precise_prefill_?"wide16":"wide8");
  const auto pack=[&](const ZeArg& in, const ZeArg& up, const ZeBuffer& out, const ZeArg& step, uint32_t rows,
                      uint32_t k, uint32_t flags) {
    if (precise_prefill_)
      return add("q16_pack",{rows*k/512,1,1},128,{in,up,out,step,u(rows),u(k),u(flags)});
    return add("q8_pack",{(rows*(k/32)+127)/128,1,1},128,{in,up,out,step,u(rows),u(k),u(flags)});
  };
  // y = W x over the chunk, x already packed in the selected tile order.
  const auto xmx=[&](const ZeBuffer& x8, const ZeArg& words, const ZeArg& scales, const ZeArg& y, uint32_t k,
                     uint32_t n, bool wait=true)->Status {
    if (k%256 || n%8) return failure("Qwen4: unsupported Q8_0 projection shape");
    return add(precise_prefill_?"q8_xmx_a16":"q8_xmx",{(m+15)/16,(n+127)/128,1},64,{x8,words,scales,y,chunk,u(m),u(k),u(n)},wait);
  };

  // BF16 y = W x over the chunk; sixteen tokens per group where the chunk allows, with the same sums.
  // Its slices stay in order, so each keeps its activations cached; `wait` is for the last.
  const auto project=[&](const ZeArg& x, const ZeBuffer& weight, const ZeBuffer& y, uint32_t n, bool wait=true)->Status {
    const uint32_t full=m/16*16;
    // A slice's activations (FP32) and one row tile of the weights stay cached while the slice runs.
    for (uint32_t at=0;at<full;at+=512u) {
      const uint32_t slice=std::min<uint32_t>(full-at,512u);
      ZERO_CHECK(add("ple_bf16_wide",{slice/16,(n+15)/16,1},128,{ZeArg(*x.buffer(),x.offset()+size_t(at)*hidden*4),weight,
          ZeArg(y,size_t(at)*n*4),u(slice),u(hidden),u(n)},wait || at+slice<m));
    }
    if (full<m) return add("ple_bf16_batch",{(n+15)/16,1,1},128,
        {ZeArg(*x.buffer(),x.offset()+size_t(full)*hidden*4),weight,ZeArg(y,size_t(full)*n*4),u(8),u(hidden),u(n)},wait);
    return {};
  };

  if (i==c_.ple.layer) {
    ZERO_ASSIGN(key,w_.plain(p+"ple_key.weight",GgufType::BF16,wide,hidden));
    ZERO_ASSIGN(value,w_.plain(p+"ple_value.weight",GgufType::BF16,hidden,hidden));
    ZERO_ASSIGN(nk,w_.plain(p+"ple_norm_key.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(nq,w_.plain(p+"ple_norm_query.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(nc,w_.plain(p+"ple_norm_conv.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(conv,w_.widened(p+"ple_conv1d.weight",wide,c_.ple.conv_taps));
    ZERO_ASSIGN(history,w_.state(p+"ple_history",size_t(wide)*(c_.ple.conv_taps-1)*c_.ple.ngram*4));
    // The selected engram rows are contiguous across tokens, matching the token grid.
    ZERO_CHECK(add(ple_decoder_,{hidden/128,m,1},128,{rows_,buffer("embedding"),u(hidden)}));
    ZERO_CHECK(project(buffer("embedding"),*key,buffer("key"),wide,false));
    ZERO_CHECK(project(buffer("embedding"),*value,buffer("value"),hidden));
    const auto normed=[&](const ZeBuffer& in, const ZeBuffer& weight, const ZeBuffer& out, bool wait=true) {
      return add("hc_norm",{streams*m,1,1},128,{in,weight,out,u(hidden),f(c_.epsilon),u(streams)},wait);
    };
    ZERO_CHECK(normed(buffer("key"),*nk,buffer("key_normed"),false));
    ZERO_CHECK(normed(buffer("residual"),*nq,buffer("query")));
    ZERO_CHECK(add("ple_gate",{streams,m,1},128,
        {buffer("key_normed"),buffer("query"),buffer("value"),buffer("ple_gated"),u(hidden),u(streams)}));
    ZERO_CHECK(normed(buffer("ple_gated"),*nc,buffer("ple_normed")));
    // Both kernels keep the sequential convolution's operation order and history contents.
    ZERO_CHECK(add("ple_conv_m",{wide/128,1,1},128,{buffer("ple_normed"),buffer("ple_gated"),*conv,*history,
        buffer("residual"),u(wide),u(c_.ple.conv_taps),u(c_.ple.ngram),u(m)}));
    ZERO_CHECK(add("ple_accept",{wide/128,1,1},128,
        {buffer("ple_normed"),*history,chunk,u(wide),u(c_.ple.conv_taps),u(c_.ple.ngram)}));
  }

  const uint32_t lows=rank+streams;
  // A connection's combine also norms the next connection's streams (hc_combine_norm_tile32) when that norm is the
  // next to read the residual: within a layer, and into the next layer unless it is the last or the engram's,
  // whose convolution adds into the residual first. That connection then skips its own norm.
  const auto follows=[&](uint32_t layer) { return layer>0 && layer<layers && layer!=c_.ple.layer; };
  const auto connect=[&](const std::string& prefix, bool normed, const std::string& next, auto&& block)->Status {
    ZERO_ASSIGN(norm,w_.plain(prefix+"_norm.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(down,w_.q8(prefix+"_down_inject.weight",lows,wide));
    ZERO_ASSIGN(up,w_.packed(prefix+"_up.weight",GgufType::Q6_K,wide,rank));
    // The norm writes the matrix engine's operands straight away: each normed value as FP16 value plus
    // FP16 rounding error (close to FP32), and the per-stream norms for the mix.
    if (!normed)
      ZERO_CHECK(add("hc_norm_f16_tile32",{streams*m,1,1},128,{buffer("residual"),*norm,buffer("wide16"),buffer("wide16lo"),
          buffer("norms"),u(hidden),f(c_.epsilon),u(streams),u(2)}));
    // Its store scales by 1/streams and puts the first `rank` rows through SiLU, as hc_down_q8 does for one token.
    ZERO_CHECK(add("dense_q8_f16_tile32",{(lows+15)/16,(m+7)/8,1},64,
        {buffer("wide16"),buffer("wide16lo"),*down.words,*down.scales,buffer("low"),u(m),u(wide),u(lows),u(rank),
         f(1.f/float(streams))}));
    // The register mixer owns all four streams per lane. The eight-token SLM
    // kernel splits the same 128 work-items across the four streams.
    const uint32_t full=m/16*16;
    if (full) ZERO_CHECK(add("hc_up_mix_batch16",{full/16,hidden/128,1},128,
        {buffer("low"),*up,buffer("residual"),*norm,buffer("norms"),buffer("mixed"),u(full),u(hidden),u(lows)},full==m));
    if (full<m) {
      const auto tail=[&](const char* name,uint32_t stride) { return ZeArg(buffer(name),size_t(full)*stride*4); };
      ZERO_CHECK(add("hc_up_mix_batch",{1,hidden/32,1},128,{tail("low",lows),*up,tail("residual",wide),
          *norm,tail("norms",streams),tail("mixed",hidden),u(8),u(hidden),u(lows)}));
    }
    if (taps_ && prefix.ends_with("hc_attn")) ZERO_CHECK(taps_->record(batch,i,buffer("mixed"),step_,m));
    ZERO_CHECK(block());
    const ZeArg inject(buffer("low"),size_t(rank)*4);
    if (next.empty())
      return add("hc_combine",{hidden/128,m*streams,1},128,{buffer("residual"),buffer("block"),inject,u(hidden),u(streams),u(lows)});
    if (hidden!=2048) return failure("Qwen4: hc_combine_norm_tile32 takes 2048 values per stream");
    ZERO_ASSIGN(following,w_.plain(next+"_norm.weight",GgufType::F32,1,wide));
    return add("hc_combine_norm_tile32",{streams*m,1,1},128,{buffer("residual"),buffer("block"),inject,*following,
        buffer("wide16"),buffer("wide16lo"),buffer("norms"),u(hidden),u(streams),u(lows),f(c_.epsilon)});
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
    // engine as FP16 value plus FP16 rounding error, both in one pass over the weights.
    // Eight-token tiles let each copy subgroup read both halves in two block reads.
    ZERO_CHECK(add("f16_pack_tiled",{m*hidden/256,1,1},128,
        {buffer("mixed"),buffer("x16"),buffer("x16lo"),u(m),u(hidden)}));
    const auto q5k=[&](const ZeArg& matrix, const ZeBuffer& y, uint32_t n, bool wait=true)->Status {
      // Work-groups of 64 tokens x 128 rows, at most 512 tokens a dispatch: each row group reads all of a
      // dispatch's activations again, so they must stay cached (FP16 values and errors, 4 MB).
      for (uint32_t at=0;at<m;at+=512) {
        const uint32_t slice=std::min(m-at,512u);
        const size_t x_at=size_t(at)*hidden*2;
        ZERO_CHECK(add("dense_q5k_f16_tiled",{(slice+63)/64,n/128,1},128,
            {ZeArg(buffer("x16"),x_at),ZeArg(buffer("x16lo"),x_at),matrix,ZeArg(y,size_t(at)*n*4),u(slice),u(hidden),u(n)},
            wait || at+slice<m));
      }
      return {};
    };
    ZERO_CHECK(q5k(*qkv,buffer("qkv"),channels,false));
    ZERO_CHECK(q5k(ZeArg(*qkv,gate_rows),buffer("z"),inner));
    if (kernels_.contains("gdn_rates")) {
      // Reuse the Q5_K input and its FP16 rounding error for both recurrent gates.
      ZERO_CHECK(add("gdn_rates",{4,m/8,1},64,
          {buffer("x16"),buffer("x16lo"),*rates.words,*rates.scales,buffer("beta"),buffer("alpha")}));
    } else {
      ZERO_CHECK(pack(buffer("mixed"),buffer("mixed"),input,chunk,m,hidden,5));
      ZERO_CHECK(xmx(input,*rates.words,*rates.scales,buffer("beta"),hidden,vh,false));
      ZERO_CHECK(xmx(input,ZeArg(*rates.words,size_t(vh)*hidden),ZeArg(*rates.scales,size_t(vh)*hidden/16),
          buffer("alpha"),hidden,vh));
    }
    ZERO_CHECK(add("conv",{heads,1,1},128,{buffer("qkv"),*conv,buffer("conv"),*history,chunk,u(heads),
        u(2*c_.key_heads),u(0)}));
    ZERO_CHECK(add("gdn",{state/16,vh,1},128,{buffer("conv"),*dt,*a,buffer("delta"),*memory,buffer("alpha"),
        buffer("beta"),buffer("qkv") /* deltas: unused */,chunk,u(vh),u(c_.key_heads),u(0)}));
    const auto& gated=precise_prefill_?projected:buffer("gated");
    ZERO_CHECK(add(precise_prefill_?"gdn_out_q16":"gdn_out_sigmoid",{(vh+15)/16,m,1},128,
        {buffer("delta"),*norm,buffer("z"),gated,chunk,u(vh)}));
    if (!precise_prefill_) ZERO_CHECK(pack(gated,gated,projected,chunk,m,inner,5));
    return xmx(projected,*out.words,*out.scales,buffer("block"),inner,hidden);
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
    ZERO_CHECK(pack(buffer("mixed"),buffer("mixed"),input,chunk,m,hidden,5));
    ZERO_CHECK(xmx(input,*wq.words,*wq.scales,buffer("qg"),hidden,2*d*heads,false));
    ZERO_CHECK(xmx(input,*wk.words,*wk.scales,buffer("k"),hidden,d*kv,false));
    ZERO_CHECK(xmx(input,*wv.words,*wv.scales,buffer("v"),hidden,d*kv,false));
    // The indexer (Qwen4ZeAttn) with its projections over the chunk: the sparse path behind sparse_gate_, attn_g8
    // behind dense_gate_.
    const uint32_t iw=qwen4_qsa_width, iq=qwen4_qsa_heads*iw, blocks=c_.indexer_top_k/c_.pool;
    ZERO_ASSIGN(index_q,w_.plain(p+"indexer.q_proj.weight",GgufType::BF16,iq,hidden));
    ZERO_ASSIGN(index_k,w_.plain(p+"indexer.k_proj.weight",GgufType::BF16,iw,hidden));
    ZERO_ASSIGN(index_qn,w_.plain(p+"indexer.q_norm.weight",GgufType::F32,1,iw));
    ZERO_ASSIGN(index_kn,w_.plain(p+"indexer.k_norm.weight",GgufType::F32,1,iw));
    ZERO_ASSIGN(raw,w_.cache(p+"index_keys"));
    ZERO_ASSIGN(pooled,w_.cache(p+"index_pooled"));
    ZERO_CHECK(project(buffer("mixed"),*index_k,buffer("index_k"),iw,false));
    batch.set_gate(&*sparse_gate_);
    ZERO_CHECK(project(buffer("mixed"),*index_q,buffer("index_q"),iq));
    batch.set_gate(nullptr);
    ZERO_CHECK(add("attn_prep",{heads+kv,m,1},128,{buffer("qg"),*qn,*kn,buffer("q"),buffer("k"),buffer("v"),*keys,
        *values,chunk,u(heads),u(kv),u(d),u(c_.rope_dims)},false));
    ZERO_CHECK(add("qsa_keys",{m,1,1},128,{buffer("index_q"),buffer("index_k"),*raw,*pooled,*index_qn,*index_kn,chunk,
        u(c_.rope_dims),u(blocks)}));
    // Every row uses its own visible prefix. Score tiles share keys across two E4M3 queries;
    // selection and attention still index each token's step entry following the chunk's.
    const uint32_t cells=qwen4_qsa_row(blocks);
    batch.set_gate(&*sparse_gate_);
    if(qsa_pair_)
      ZERO_CHECK(add("qsa_score",{8,1,(m+1)/2},128,{buffer("index_q"),*pooled,buffer("scores"),
          ZeArg(step_,16),u(blocks),u(stride_),u(m)}));
    else
      ZERO_CHECK(add("qsa_score",{qwen4_qsa_groups(stride_),1,m},128,{buffer("index_q"),*pooled,buffer("scores"),
          ZeArg(step_,16),u(blocks),u(stride_)}));
    ZERO_CHECK(add("qsa_select",{m,1,1},128,{buffer("scores"),buffer("cells"),ZeArg(step_,16),u(blocks),u(stride_),
        u(cells)}));
    // The segments' partial sums live only until attn_merge joins them: a slice of the chunk's tokens at a time,
    // so the buffer holds one slice.
    for (uint32_t at=0;at<m;at+=qwen4_attn_slice) {
      const uint32_t slice=std::min(m-at,qwen4_attn_slice);
      const ZeArg query(buffer("q"),size_t(at)*heads*d*4);
      batch.set_gate(&*sparse_gate_);
      ZERO_CHECK(add("attn_qsa",{kv,slice,segments},128,{query,buffer("partials"),*keys,*values,
          ZeArg(buffer("cells"),size_t(at)*cells*4),u(cells),u(kv)}));
      batch.set_gate(&*dense_gate_);
      ZERO_CHECK(add("attn_g8",{kv,slice,segments},128,{query,buffer("partials"),*keys,*values,
          ZeArg(step_,16+size_t(at)*16),u(kv)}));
      batch.set_gate(nullptr);
      const ZeArg gates(buffer("qg"),size_t(at)*heads*2*d*4);
      if (precise_prefill_) {
        // Partials are local to this slice. Store scales and DPAS tiles at their chunk offsets.
        // Every dense slot has the same Z count. When closed, Z is zero and QSA has the full stride.
        ZERO_CHECK(add("attn_merge_q16_compact",{heads,slice,1},64,
            {buffer("partials"),gates,projected,u(m),u(heads),u(at),dense_gate_->args}));
      } else {
        ZERO_CHECK(add("attn_merge_live",{heads,slice,1},128,{buffer("partials"),gates,
            ZeArg(buffer("attended"),size_t(at)*heads*d*4),chunk,u(heads),u(d),u(segments)}));
      }
    }
    if (!precise_prefill_) ZERO_CHECK(pack(buffer("attended"),buffer("attended"),projected,chunk,m,d*heads,5));
    return xmx(projected,*wo.words,*wo.scales,buffer("block"),d*heads,hidden);
  };

  const auto experts=[&]()->Status {
    const auto& logical=w_.expert_buffer(i,buffer("counts"));
    const uint32_t n=c_.experts, used=c_.experts_used, w=c_.expert_width, shared=c_.shared_width;
    ZERO_ASSIGN(router,w_.router(p+"ffn_gate_inp.weight",n,hidden));
    ZERO_ASSIGN(shared_row,w_.router(p+"ffn_gate_inp_shexp.weight",1,hidden));
    ZERO_ASSIGN(router_rows,qwen4_router_rows(*router,n,hidden));
    ZERO_ASSIGN(shared_rows,qwen4_router_rows(*shared_row,1,hidden));
    ZERO_ASSIGN(planes,w_.expert_planes(c_,i,false));
    const auto [gate,up,down]=planes;
    // moe_iq4xs_f16 and moe_q4k_f16 address each tensor with 32-bit offsets (stateful addressing).
    if (std::max({gate->size(),up->size(),down->size()})>UINT32_MAX)
      return failure("Qwen4: a layer's expert weights must stay under 4 GB for the stateful expert kernels");
    ZERO_ASSIGN(sg,w_.q8(p+"ffn_gate_shexp.weight",shared,hidden));
    ZERO_ASSIGN(su,w_.q8(p+"ffn_up_shexp.weight",shared,hidden));
    ZERO_ASSIGN(sd,w_.q8(p+"ffn_down_shexp.weight",hidden,shared));
    ZERO_CHECK(add("moe_router_batch",{(n+15)/16,m/8,1},128,
        {buffer("mixed"),*router,buffer("logits"),u(m),u(hidden),u(router_rows),u(n)},false));
    // One row; each token's value 16 floats apart, as moe_sum reads it.
    ZERO_CHECK(add("moe_router_batch",{1,m/8,1},128,
        {buffer("mixed"),*shared_row,buffer("gate_sum"),u(m),u(hidden),u(shared_rows),u(16)}));
    ZERO_CHECK(add("moe_top",{m,1,1},16,{buffer("logits"),buffer("routes"),u(n),u(used)}));
    const auto& counts=w_.experts()?layer_counts_[i]:logical;
    // One work-group, a work-item per expert: the lists and where each begins in the tiles; its SLM slot
    // words hold choices 0..15.
    ZERO_CHECK(add("moe_group",{1,1,1},n,{buffer("routes"),counts,buffer("order"),buffer("starts"),u(m),u(used),
        u(m)}));
    // Preserve logical IDs for activity reporting before expert_lists
    // moves cached counts into physical slot order.
    if (w_.experts() && w_.captures_experts())
      ZERO_CHECK(add("route_log",{(n+127)/128,1,1},128,{counts,logical,u(n),u(0)}));
    if (auto* cache=w_.experts()) ZERO_CHECK(cache->record(batch,i,counts,0));
    // Each list's FP16 activations in tiles of 8 entries: its tokens' rows of the layer input.
    const std::array<uint32_t,3> lists{n,(m+7)/8,1};
    ZERO_CHECK(add("moe_tile_f16",lists,64,{buffer("mixed"),buffer("mixed"),counts,buffer("order"),
        buffer("starts"),buffer("x16_tiles"),u(hidden),u(m),u(used),u(0)}));
    // Each pass writes the token/slot pairs from its own lists, with unchanged
    // tile indices and arithmetic. Cached weights stay in their device slots.
    auto project_lists=[&](ExpertPlanes weights,uint32_t bound,size_t offset)->Status {
      const ZeArg lengths(counts,offset),starts(buffer("starts"),offset),order(buffer("order"),offset*m);
      ZERO_CHECK(add("moe_iq4xs_joint",{(m+31)/32,w/64,bound},64,
          {buffer("x16_tiles"),*weights.gate,lengths,*weights.up,starts,buffer("slot_tiles"),u(hidden),u(w),u(m)}));
      return add("moe_q4k_f16",{(m+23)/24,hidden/128,bound},64,
          {buffer("slot_tiles"),*weights.down,lengths,order,starts,buffer("outputs"),u(w),u(hidden),u(m)});
    };
    auto* cache=w_.experts();
    if (cache) ZERO_CHECK(cache->split(batch,counts,buffer("starts"),buffer("order"),m));
    ZERO_CHECK(project_lists(planes,n,0));
    if (cache) ZERO_CHECK(project_lists(cache->planes(i,true),cache->capacity(),n*4));
    ZERO_CHECK(pack(buffer("mixed"),buffer("mixed"),input,chunk,m,hidden,5));
    ZERO_CHECK(xmx(input,*sg.words,*sg.scales,buffer("s_gate"),hidden,shared,false));
    ZERO_CHECK(xmx(input,*su.words,*su.scales,buffer("s_up"),hidden,shared));
    ZERO_CHECK(pack(buffer("s_gate"),buffer("s_up"),projected,chunk,m,shared,7));  // SiLU(gate) * up
    ZERO_CHECK(xmx(projected,*sd.words,*sd.scales,buffer("shared"),shared,hidden));
    return add("moe_sum",{(hidden+127)/128,m,1},128,{buffer("shared"),buffer("gate_sum"),buffer("outputs"),
        buffer("routes"),buffer("block"),u(hidden),u(used)});
  };

  ZERO_CHECK(connect(p+"hc_attn",follows(i),p+"hc_ffn",
      [&]()->Status { return c_.recurrent[i]?delta_net():attention(); }));
  return connect(p+"hc_ffn",true,follows(i+1)?"blk."+std::to_string(i+1)+".hc_attn":"",experts);
}
}
