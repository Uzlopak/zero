// One layer of the batched prompt graph. The engram computes its pointwise stages over the chunk,
// then its causal convolution reads the prior history and the chunk's inputs before committing history.
#include "layers/attn_policy.hpp"
#include "layers/hc.hpp"
#include "runner/prefill.hpp"
#include "runner/hc_prefill.hpp"
#include "runner/prefill_scratch.hpp"
#include "speculation/gdn_pending.hpp"
#include "layers/moe.hpp"
#include "layers/dense.hpp"
#include <bit>

namespace zero {
Status Qwen4ZePrefill::record_layer(ZeBatch& batch, uint32_t i, uint32_t layers, Qwen4ZeVerify* pending,
                                    PrefillHalf* half) {
  const uint32_t live=pending?pending->width:half?adjacent_chunk:width;
  const bool defer_experts=half && i!=0;
  const bool joint=pending && !pending->segments_.empty();
  const auto& step=pending?pending->step_:half?half->step:step_;
  const auto& engram_rows=pending?pending->rows_:half?half->rows:rows_;
  const auto& activations=half?half->buffers:buffers_;
  auto& dense=pending?pending->dense_gate_:half?half->dense:dense_gate_;
  auto& sparse=pending?pending->sparse_gate_:half?half->sparse:sparse_gate_;
  batch.set_section("layer "+std::to_string(i));
  const auto p="blk."+std::to_string(i)+".";
  const uint32_t m=projection_width(live), hidden=c_.hidden, streams=c_.hc_count, wide=hidden*streams, rank=c_.hc_rank;
  const auto u=[](uint32_t v) { return ZeArg::u32(v); };
  const auto f=[](float v) { return ZeArg::f32(v); };
  const auto buffer=[&](const char* name)->const ZeBuffer& { return *activations.at(name); };
  const auto add=[&](const char* kernel, std::array<uint32_t,3> grid, uint32_t group,
                     std::initializer_list<ZeArg> args, bool wait=true) {
    return batch.add(kernel,kernels_.at(kernel).kernel,grid,{group,1,1},args,wait);
  };
  const ZeArg chunk(step,0);
  // Each dispatch whose grid grows with the tokens says how, for a graph that takes any number of them.
  const auto spread=[&](ZeGate::Spread next) { batch.spread(next); };
  // Only projection scratch is padded. State, taps and expert lists see live rows.
  // gdn_out_q16 also takes the row spacing of the tiles from it, which stays the width when a run is shorter.
  const ZeArg tile_step(step,live==m && !flexible_?0:(live+1)*16);
  // Pack once for projections that share an input. DeltaNet and attention
  // outputs write the same scratch tiles directly in their fused kernels.
  const auto& tiles=buffer("wide16");
  const uint32_t pack_rows=live==1?1:m;
  const auto pack=[&](const ZeBuffer& in, const ZeBuffer& up, uint32_t k, uint32_t flags, bool wait=true) {
    spread({.axis=0,.per=1024,.times=k});
    return add("q16_pack",{qwen4_pack_groups(pack_rows,k),1,1},128,{in,up,tiles,chunk,u(m),u(k),u(flags)},wait);
  };
  const auto xmx=[&](const ZeArg& words, const ZeArg& scales, const ZeArg& y, uint32_t k,
                     uint32_t n, bool wait=true)->Status {
    if (k%256 || n%8 || k>=65536) return failure("Qwen4: unsupported Q8_0 projection shape");
    // A thread of q8_xmx_row computes eight rows for this one shape and one row for all others.
    const uint32_t group_rows=k==512 && n==2048?32u:4u;
    if (live==1)
      return add("q8_xmx_row",{(n+group_rows-1)/group_rows,1,1},32,{tiles,words,scales,y,chunk,u(m),u(k),u(n)},wait);
    if (pending)
      return add("q8_xmx_verify",{(n+31)/32,1,1},32,{tiles,words,scales,y,chunk,u(live),u(k),u(n)},wait);
    // Tokens go in passes of 512 on the third axis: a pass's activations stay in the L2 while the rows read them.
    spread({.axis=0,.per=16,.rows=512});
    return add("q8_xmx_a16",{(std::min<uint32_t>(m,512)+15)/16,(n+511)/512,(m+511)/512},128,
        {tiles,words,scales,y,chunk,u(m),u(k),u(n)},wait);
  };

  constexpr uint32_t high_words=0x80000000u;
  // BF16 y = W x over the chunk, 64 rows by four tokens per group.
  // Its slices stay in order, so each keeps its activations cached; `wait` is for the last. In a recording that serves
  // any length the slices run from `from` live tokens on.
  const auto project=[&](const ZeArg& x, const ZeBuffer& weight, const ZeBuffer& y, uint32_t n, bool wait=true,
                         uint32_t from=0)->Status {
    // The compact router reads BF16 directly and matches the prompt kernel's SIMD16 reduction.
    if (live==1 && hidden%128==0)
      return add("moe_router_block",{(n+15)/16,1,1},128,{x,weight,y,u(hidden),u(n|high_words)},wait);
    if (hidden%64) return failure("Qwen4: dense_bf16_prefill needs a width that is a multiple of 64");
    // A slice's activations (FP32) and one row tile of the weights stay cached while the slice runs.
    for (uint32_t at=0;at<m;at+=512u) {
      const uint32_t slice=std::min<uint32_t>(m-at,512u);
      spread({.axis=0,.per=4,.at=at,.rows=512,.from=from});
      ZERO_CHECK(add("dense_bf16_prefill",{(slice+3)/4,(n+63)/64,1},64,{ZeArg(*x.buffer(),x.offset()+size_t(at)*hidden*4),weight,
          ZeArg(y,size_t(at)*n*4),u(slice),u(hidden),u(n)},wait || at+slice<m));
    }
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
    spread({.axis=1});
    ZERO_CHECK(add(ple_decoder_,{hidden/128,live,1},128,{engram_rows,buffer("embedding"),u(hidden)}));
    ZERO_CHECK(project(buffer("embedding"),*key,buffer("key"),wide,false));
    ZERO_CHECK(project(buffer("embedding"),*value,buffer("value"),hidden));
    // ple_normed shares the raw key's memory: a thread writes only the places it alone read.
    // From 32 tokens the gate with four threads a row is faster, with the same bits. A recording that serves any
    // length holds both kernels, and the live tokens start one of them.
    constexpr uint32_t long_gate_from=32;
    const auto gate=[&](const char* kernel, uint32_t group) {
      return add(kernel,{streams,m,1},group,{buffer("key"),buffer("residual"),buffer("value"),buffer("ple_gated"),
          buffer("ple_normed"),*nk,*nq,*nc,u(hidden),f(c_.epsilon),u(streams)});
    };
    if (live<long_gate_from || batch.follows_rows()) {
      spread({.axis=1,.below=long_gate_from});
      ZERO_CHECK(gate("ple_gate",64));
    }
    if (live>=long_gate_from) {
      spread({.axis=1,.from=long_gate_from});
      ZERO_CHECK(gate("ple_gate_prefill",32));
    }
    if (pair_.peer) {
      ZERO_ASSIGN(other,pair_.peer->state(p+"ple_history",history->size()));
      for (uint32_t slot:{0u,1u}) {
        const uint32_t first=slot?pair_.split:0,count=slot?width-first:pair_.split;
        const auto& state=slot?*other:*history;
        const ZeArg x(buffer("ple_normed"),size_t(first)*wide*4);
        ZERO_CHECK(add("ple_conv_batch",{wide/256,count,1},128,
            {x,ZeArg(buffer("ple_gated"),size_t(first)*wide*4),*conv,state,
             ZeArg(buffer("residual"),size_t(first)*wide*4),u(wide),u(c_.ple.conv_taps),u(c_.ple.ngram),u(count)}));
        ZERO_CHECK(add("ple_accept",{wide/128,1,1},128,
            {x,state,ZeArg(step,(width+2+slot)*16),u(wide),u(c_.ple.conv_taps),u(c_.ple.ngram)}));
      }
    } else if (joint) {
      ZERO_CHECK(pending->joint_ple(batch,p,*conv));
    } else {
      spread({.axis=1});
      ZERO_CHECK(add("ple_conv_batch",{wide/256,m,1},128,{buffer("ple_normed"),buffer("ple_gated"),*conv,*history,
          buffer("residual"),u(wide),u(c_.ple.conv_taps),u(c_.ple.ngram),u(m)}));
      if (pending) {
        ZERO_CHECK(pending->commit_->add("ple_accept",kernels_.at("ple_accept").kernel,{wide/128,1,1},{128,1,1},
            {buffer("ple_normed"),*history,pending->commit_step_,u(wide),u(c_.ple.conv_taps),u(c_.ple.ngram)},false));
      } else ZERO_CHECK(add("ple_accept",{wide/128,1,1},128,
          {buffer("ple_normed"),*history,chunk,u(wide),u(c_.ple.conv_taps),u(c_.ple.ngram)}));
    }
  }

  const uint32_t lows=rank+streams;
  // Only recurrent attention can consume both FP16 planes without a separate
  // FP32 reader. Verification can borrow this graph for a different row count.
  const bool fuse_pack=!pending && c_.recurrent[i] && fuse_mix_;
  // At one token the up-mix before the delta net packs row 0 of x16 and x16lo itself, the only row the block reads.
  const bool pack_in_mix=live==1 && !pending && c_.recurrent[i] && hidden==2048;
  // The verifier and single-row path need logical IDs and weights, even when
  // the grouped projections later rewrite their histograms in cache-slot order.
  const bool capture_routes=(pending || live==1) && w_.captures_experts();
  const auto& routes=capture_routes?w_.expert_buffer(i,buffer("routes")):buffer("routes");
  const HcPrefill hc{batch,kernels_,activations,live==1?1u:m,c_.epsilon,layers,c_.ple.layer};
  const auto connect=[&](const std::string& prefix, bool prepared, const std::string& next, auto&& block)->Status {
    ZERO_ASSIGN(norm,w_.plain(prefix+"_norm.weight",GgufType::F32,1,wide));
    ZERO_ASSIGN(down,w_.q8(prefix+"_down_inject.weight",lows,wide));
    ZERO_ASSIGN(up,w_.packed(prefix+"_up.weight",GgufType::Q6_K,wide,rank));
    const bool attention_block=prefix.ends_with("hc_attn");
    // The up projections read the rank rows in tiles of eight tokens, from a buffer that is idle until the block
    // runs: `mixed` for the fused kernel, whose output is elsewhere, else `block`. Eight tokens alone take the
    // SLM kernel, which is twice as fast there and reads `low`.
    const bool fused=attention_block && fuse_pack;
    const ZeBuffer* ranks=fused?&buffer("mixed"):m>8?&buffer("block"):nullptr;
    // Both single-row kernels preserve the prefill reduction order going into the router.
    if (live==1) {
      ZERO_CHECK(add("hc_down_decode",{qwen4_ze_hc_down_groups(lows,8),1,1},64,{buffer("residual"),*norm,*down.words,
          *down.scales,buffer("low"),buffer("norms"),u(hidden),u(lows),u(rank),f(1.f/float(streams)),f(c_.epsilon)}));
      // Packed, the mix also writes row 0 of x16 and x16lo.
      ZERO_CHECK(add("hc_up_mix_1",{1,hidden/16,1},64,
          {buffer("low"),*up,buffer("residual"),*norm,buffer("norms"),buffer("mixed"),u(live),u(hidden),u(lows),
           buffer("x16"),buffer("x16lo"),u(pack_in_mix && attention_block)}));
    } else ZERO_CHECK(hc.down(*norm,down,prepared,ranks));
    // A prompt piece takes 32 tokens a group. `packed` writes the two FP16 planes; else `out` is `mixed` and `lo`
    // is not written. The last argument is the live token count in the step header: a reused recording's `m` says
    // 1,024, and the kernel skips the sums of a short last group by the count. `from` rows and up: spread's rule.
    const auto mix=[&](const ZeBuffer& out, const ZeBuffer& lo, bool packed, uint32_t from=0) {
      spread({.axis=0,.per=32,.from=from});
      return add("hc_up_mix_32",{(m+31)/32,hidden/64,1},64,
          {*ranks,*up,buffer("residual"),*norm,buffer("norms"),out,lo,u(m),u(hidden),u(rank),u(packed),ZeArg(step,4)});
    };
    // Unpacked pieces below 49 tokens take hc_up_mix_16, 16 tokens a group: four times the threads, each a
    // quarter of the work, with the same bits.
    constexpr uint32_t short_mix_below=49;
    if (fused) ZERO_CHECK(mix(buffer("x16"),buffer("x16lo"),true));
    else if (ranks) {
      if (live<short_mix_below || batch.follows_rows()) {
        spread({.axis=0,.per=16,.below=short_mix_below});
        ZERO_CHECK(add("hc_up_mix_16",{(m+15)/16,hidden/32,1},128,
            {*ranks,*up,buffer("residual"),*norm,buffer("norms"),buffer("mixed"),u(m),u(hidden),u(rank)}));
      }
      if (live>=short_mix_below) ZERO_CHECK(mix(buffer("mixed"),buffer("mixed"),false,short_mix_below));
    } else if (live>1) ZERO_CHECK(add("hc_up_mix_8",{1,hidden/32,1},128,
        {buffer("low"),*up,buffer("residual"),*norm,buffer("norms"),buffer("mixed"),u(m),u(hidden),u(lows)}));
    if (attention_block) {
      if (joint) ZERO_CHECK(pending->joint_taps(batch,i));
      else if (taps_) ZERO_CHECK(taps_->record(batch,i,buffer("mixed"),step,live));
    }
    ZERO_CHECK(block());
    if (!attention_block) {
      if (defer_experts) return {};
      return hc.finish_experts(w_,next,live,c_.experts_used,routes);
    }
    return hc.combine(w_,live==1?"":next);
  };

  const auto delta_net=[&]()->Status {
    const uint32_t state=c_.state_size, vh=c_.value_heads, heads=2*c_.key_heads+vh;
    const uint32_t channels=heads*state, inner=c_.inner;
    ZERO_ASSIGN(qkv,w_.interleaved(p+"attn_qkv_gate.weight",channels+inner,hidden));
    ZERO_ASSIGN(rates,w_.q8_tiled(p+"ssm_beta_alpha.weight",2*vh,hidden));
    ZERO_ASSIGN(out,w_.q8_tiled(p+"ssm_out.weight",hidden,inner));
    ZERO_ASSIGN(conv,w_.plain(p+"ssm_conv1d.weight",GgufType::F32,channels,c_.conv_taps));
    ZERO_ASSIGN(dt,w_.plain(p+"ssm_dt.bias",GgufType::F32,1,vh));
    ZERO_ASSIGN(a,w_.plain(p+"ssm_a",GgufType::F32,1,vh));
    ZERO_ASSIGN(norm,w_.plain(p+"ssm_norm.weight",GgufType::F32,1,state));
    ZERO_ASSIGN(history,w_.state(p+"history",size_t(channels)*(c_.conv_taps-1)*4));
    ZERO_ASSIGN(memory,w_.state(p+"memory",size_t(vh)*state*state*4));
    // Verification keeps the convolution's input until the accepted prefix is known.
    const ZeBuffer *input=nullptr, *mixed=&buffer("conv"), *alpha=&buffer("alpha");
    if (pending) { ZERO_ASSIGN(kept,pending->scratch(p+"qkv",size_t(m)*channels)); input=kept; }
    else input=&buffer("qkv");
    // For one token the gate follows QKV in both the weight matrix and
    // the output row. Borrow the unused padded rows for its output.
    const bool joined=width==1 && !pending && size_t(channels)+inner<=input->size()/sizeof(float);
    const ZeArg z=joined?ZeArg(*input,size_t(channels)*sizeof(float)):ZeArg(buffer("z"));
    ZERO_ASSIGN(block_bytes,qwen4_ze_block_bytes(GgufType::Q5_K));
    const size_t gate_rows=size_t(channels)*(hidden/256)*block_bytes;
    // The recurrent state amplifies FP16 rounding of these activations, so each goes to the matrix
    // engine as FP16 value plus FP16 rounding error, both in one pass over the weights.
    // Eight-token tiles let each copy subgroup read both halves in two block reads.
    if (!fuse_pack && !pack_in_mix) {
      spread({.axis=0,.per=1024,.times=hidden});
      ZERO_CHECK(add("f16_pack_tiled",{qwen4_pack_groups(pack_rows,hidden),1,1},128,
          {buffer("mixed"),buffer("x16"),buffer("x16lo"),u(m),u(hidden)}));
    }
    const auto q5k=[&](const ZeArg& matrix, const ZeBuffer& y, uint32_t n, bool wait=true)->Status {
      if (live==1 && hidden==2048 && n%32==0)
        return add("dense_q5k_row",{n/32,1,1},32,{buffer("x16"),buffer("x16lo"),matrix,y},wait);
      if (pending && hidden==2048 && n%32==0)
        return add("dense_q5k_verify",{n/32,1,1},32,{buffer("x16"),buffer("x16lo"),matrix,y,u(n),u(live)},wait);
      // Each work-group covers 64 tokens x 256 rows. Limit each dispatch to 512 tokens so its
      // FP16 values and errors (4 MB) stay cached across row groups.
      for (uint32_t at=0;at<m;at+=512) {
        const uint32_t slice=std::min(m-at,512u);
        const size_t x_at=size_t(at)*hidden*2;
        spread({.axis=0,.per=64,.at=at,.rows=512});
        ZERO_CHECK(add("dense_q5k_prefill",{(slice+63)/64,(n+255)/256,1},128,
            {ZeArg(buffer("x16"),x_at),ZeArg(buffer("x16lo"),x_at),matrix,ZeArg(y,size_t(at)*n*4),u(slice),u(hidden),u(n)},
            wait || at+slice<m));
      }
      return {};
    };
    const bool wait=live!=1 || !kernels_.contains("gdn_rates");
    if (joined) {
      ZERO_CHECK(q5k(*qkv,*input,channels+inner,wait));
    } else {
      ZERO_CHECK(q5k(ZeArg(*qkv).reads(gate_rows),*input,channels,false));
      ZERO_CHECK(q5k(ZeArg(*qkv,gate_rows),buffer("z"),inner,wait));
    }
    if (kernels_.contains("gdn_rates")) {
      // Reuse the Q5_K input and its FP16 rounding error for both recurrent gates.
      spread({.axis=1,.per=8});
      // The same gates from either: one live token is faster with EU fusion off, prompts with it on.
      const char* gates=live==1 && kernels_.contains("gdn_rates_decode")?"gdn_rates_decode":"gdn_rates";
      ZERO_CHECK(add(gates,{4,m/8,1},64,
          {buffer("x16"),buffer("x16lo"),*rates.words,*rates.scales,buffer("beta"),*alpha}));
    } else {
      ZERO_CHECK(pack(buffer("mixed"),buffer("mixed"),hidden,5));
      ZERO_CHECK(xmx(*rates.words,*rates.scales,buffer("beta"),hidden,vh,false));
      ZERO_CHECK(xmx(ZeArg(*rates.words,size_t(vh)*hidden),ZeArg(*rates.scales,size_t(vh)*hidden/16),
          *alpha,hidden,vh));
    }
    if (pair_.peer) {
      ZERO_ASSIGN(peer_history,pair_.peer->state(p+"history",history->size()));
      ZERO_ASSIGN(peer_memory,pair_.peer->state(p+"memory",memory->size()));
      for (uint32_t slot:{0u,1u}) {
        const size_t first=slot?pair_.split:0;
        const ZeArg header(step,(width+2+slot)*16),x(*mixed,first*channels*4),raw(*input,first*channels*4);
        const ZeBuffer& past=slot?*peer_history:*history;
        const bool fused=kernels_.contains("gdn_conv_prefill");
        ZERO_CHECK(add("conv",{fused?2*c_.key_heads:heads,1,1},128,{raw,*conv,x,past,header,u(heads),u(2*c_.key_heads),u(0)}));
        const ZeArg delta(buffer("delta"),first*inner*4),rows(*alpha,first*vh*4),gates(buffer("beta"),first*vh*4);
        const ZeBuffer& kept=slot?*peer_memory:*memory;
        if (fused) ZERO_CHECK(add("gdn_conv_prefill",{1,vh,1},128,{x,*dt,*a,delta,kept,rows,gates,header,raw,*conv,past}));
        else ZERO_CHECK(add("gdn_prefill",{1,vh,1},128,{x,*dt,*a,delta,kept,rows,gates,header}));
      }
    } else if (joint) {
      ZERO_CHECK(pending->joint_gdn(batch,p,*input,*mixed,*alpha,*conv,*dt,*a));
    } else {
      const auto scan=gdn_dispatch(half?adjacent_chunk:width);
      // gdn_conv_prefill convolves the value heads itself, so conv then takes the key and query heads alone.
      const bool fused=!pending && !gdn_lazy_ && std::string_view(scan.kernel)=="gdn_prefill" &&
                       kernels_.contains("gdn_conv_prefill");
      ZERO_CHECK(add("conv",{fused?2*c_.key_heads:heads,1,1},128,{*input,*conv,*mixed,*history,chunk,u(heads),
          u(2*c_.key_heads),u(pending?2:0)}));
      if (pending) {
        ZERO_CHECK(pending->defer_gdn(batch,p,*input,*mixed,*alpha,*history,*memory,*dt,*a));
      } else if (gdn_lazy_) {
        ZERO_ASSIGN(lazy,gdn_lazy_->lazy(p,{dt,a,memory}));
        ZERO_CHECK(add(gdn_dispatch(1).kernel,{gdn_dispatch(1).groups_per_head,vh,1},128,{*mixed,*dt,*a,buffer("delta"),
            *memory,*alpha,buffer("beta"),chunk,lazy.log,lazy.pending}));
      } else if (fused) {
        ZERO_CHECK(add("gdn_conv_prefill",{scan.groups_per_head,vh,1},128,{*mixed,*dt,*a,buffer("delta"),*memory,
            *alpha,buffer("beta"),chunk,*input,*conv,*history}));
      } else if (kernels_.contains(scan.kernel)) {
        ZERO_CHECK(add(scan.kernel,{scan.groups_per_head,vh,1},128,{*mixed,*dt,*a,buffer("delta"),*memory,
            *alpha,buffer("beta"),chunk}));
      } else {
        ZERO_CHECK(add("gdn",{state/64,vh,1},128,{*mixed,*dt,*a,buffer("delta"),*memory,*alpha,
            buffer("beta"),chunk,u(vh),u(c_.key_heads)}));
      }
    }
    // From 40 tokens two tokens a thread fill whole cache lines; below that one token a thread is faster. A recording
    // that serves any length holds both kernels, and the live tokens start one of them.
    constexpr uint32_t paired_from=40;
    if (live<paired_from || batch.follows_rows()) {
      spread({.axis=1,.below=paired_from});
      ZERO_CHECK(add("gdn_out_q16",{(vh+15)/16,live,1},128,
          {buffer("delta"),*norm,z,tiles,tile_step,u(vh)}));
    }
    if (live>=paired_from) {
      spread({.axis=1,.per=2,.from=paired_from});
      ZERO_CHECK(add("gdn_out_prefill",{(vh+15)/16,(live+1)/2,1},128,
          {buffer("delta"),*norm,z,tiles,tile_step,u(vh)}));
    }
    return xmx(*out.words,*out.scales,buffer("block"),inner,hidden);
  };

  const auto attention=[&]()->Status {
    const uint32_t d=c_.head_dim, heads=c_.heads, kv=c_.kv_heads, segments=qwen4_attn_segments;
    ZERO_ASSIGN(wq,w_.q8_tiled(p+"attn_q.weight",2*d*heads,hidden));
    ZERO_ASSIGN(wk,w_.q8_tiled(p+"attn_k.weight",d*kv,hidden));
    ZERO_ASSIGN(wv,w_.q8_tiled(p+"attn_v.weight",d*kv,hidden));
    ZERO_ASSIGN(wo,w_.q8_tiled(p+"attn_output.weight",hidden,d*heads));
    ZERO_ASSIGN(qn,w_.plain(p+"attn_q_norm.weight",GgufType::F32,1,d));
    ZERO_ASSIGN(kn,w_.plain(p+"attn_k_norm.weight",GgufType::F32,1,d));
    ZERO_ASSIGN(keys,w_.cache(p+"keys"));
    ZERO_ASSIGN(values,w_.cache(p+"values"));
    ZERO_CHECK(pack(buffer("mixed"),buffer("mixed"),hidden,5));
    ZERO_CHECK(xmx(*wq.words,*wq.scales,buffer("qg"),hidden,2*d*heads,false));
    ZERO_CHECK(xmx(*wk.words,*wk.scales,buffer("k"),hidden,d*kv,false));
    ZERO_CHECK(xmx(*wv.words,*wv.scales,buffer("v"),hidden,d*kv,false));
    // The indexer (Qwen4ZeAttn) with its projections over the chunk: the sparse path behind sparse, attn_g8
    // behind dense.
    const uint32_t iw=qwen4_qsa_width, iq=qwen4_qsa_heads*iw, blocks=c_.indexer_top_k/c_.pool;
    ZERO_ASSIGN(index_q,w_.plain(p+"indexer.q_proj.weight",GgufType::BF16,iq,hidden));
    ZERO_ASSIGN(index_k,w_.plain(p+"indexer.k_proj.weight",GgufType::BF16,iw,hidden));
    ZERO_ASSIGN(index_qn,w_.plain(p+"indexer.q_norm.weight",GgufType::F32,1,iw));
    ZERO_ASSIGN(index_kn,w_.plain(p+"indexer.k_norm.weight",GgufType::F32,1,iw));
    ZERO_ASSIGN(raw,w_.cache(p+"index_keys"));
    ZERO_ASSIGN(pooled,w_.cache(p+"index_pooled"));
    ZERO_CHECK(project(buffer("mixed"),*index_k,buffer("index_k"),iw,false));
    batch.set_gate(&*sparse);
    ZERO_CHECK(project(buffer("mixed"),*index_q,buffer("index_q"),iq));
    batch.set_gate(nullptr);
    if (pair_.peer) {
      ZERO_CHECK(pair_attention(batch,p,*qn,*kn,*index_qn,*index_kn));
      return xmx(*wo.words,*wo.scales,buffer("block"),d*heads,hidden);
    }
    if (joint) {
      ZERO_CHECK(pending->joint_attn(batch,p,*qn,*kn,*index_qn,*index_kn));
      // Segment gates use the full 32-run stride for both dense and sparse
      // attention. Merge into the shared eight-row tile at each segment offset.
      for (const auto& s:pending->segments_) {
        const ZeArg partials(buffer("partials"),size_t(s.first)*heads*segments*(d+2)*4);
        const ZeArg gates(buffer("qg"),size_t(s.first)*heads*2*d*4);
        ZERO_CHECK(add("attn_merge_q16_compact",{heads,s.count,1},64,
            {partials,gates,tiles,u(m),u(heads),u(s.first),s.dense.args},s.first+s.count==live));
      }
      return xmx(*wo.words,*wo.scales,buffer("block"),d*heads,hidden);
    }
    std::optional<KvBinding> split;
    if (w_.prefix()) {
      ZERO_ASSIGN(binding,w_.bind_prefix(batch,p,*keys,*values,kv));
      split=binding;
    }
    if (vision_) {
      ZERO_CHECK(add("attn_prep",{heads+kv,live,1},128,{buffer("qg"),*qn,*kn,buffer("q"),buffer("k"),buffer("v"),*keys,
          *values,chunk,u(heads),u(kv),u(d),u(c_.rope_dims),vision_->positions},false));
      ZERO_CHECK(add("qsa_keys",{live,1,1},128,{buffer("index_q"),buffer("index_k"),*raw,*pooled,*index_qn,*index_kn,chunk,
          u(c_.rope_dims),u(blocks),vision_->positions}));
    } else {
      spread({.axis=1});
      if (split) ZERO_CHECK(split->append(batch,live,c_.rope_dims,buffer("qg"),*qn,*kn,buffer("q"),buffer("k"),
                                            buffer("v"),chunk,false));
      else ZERO_CHECK(add("attn_prep",{heads+kv,live,1},128,{buffer("qg"),*qn,*kn,buffer("q"),buffer("k"),buffer("v"),*keys,
          *values,chunk,u(heads),u(kv),u(d),u(c_.rope_dims)},false));
      spread({.axis=0});
      ZERO_CHECK(add("qsa_keys",{live,1,1},128,{buffer("index_q"),buffer("index_k"),*raw,*pooled,*index_qn,*index_kn,chunk,
          u(c_.rope_dims),u(blocks)}));
    }
    // Every row uses its own visible prefix. Score tiles share keys across two E4M3 queries;
    // selection and attention still index each token's step entry following the chunk's.
    const uint32_t cells=qwen4_qsa_row(blocks);
    batch.set_gate(&*sparse);
    // Vision projection padding has no corresponding position or query.
    spread({.axis=2,.per=qsa_pair_?2u:1u});
    if(qsa_pair_)
      ZERO_CHECK(add("qsa_score",{8,1,(live+1)/2},128,{buffer("index_q"),*pooled,buffer("scores"),
          ZeArg(step,16),u(blocks),u(stride_),u(live)}));
    else
      ZERO_CHECK(add("qsa_score",{qwen4_qsa_groups(stride_),1,live},128,{buffer("index_q"),*pooled,buffer("scores"),
          ZeArg(step,16),u(blocks),u(stride_)}));
    // Prompt kernels that merge, gate and pack themselves. The full one is recorded beside the dense and the sparse path, and the
    // gates let one of the three run; the sparse one takes the place of attn_qsa. Either way the merge needs its own gate.
    const bool fused=!split && !pending && kernels_.contains("attn_full_prefill_nvfp4");
    const bool fused_sparse=!split && !pending && kernels_.contains("attn_qsa_prefill_nvfp4");
    auto& full=half?half->full:full_gate_;
    auto& merge=half?half->merge:merge_gate_;
    // qsa_select lists every position for a token that does not select, whatever the scores hold.
    auto& list=fused_sparse?(half?half->list:list_gate_):sparse;
    batch.set_gate(&*list);
    spread({.axis=0});
    // The same cell lists from either: one token has its own kernel, which keeps the keys in registers.
    const char* select=live==1 && kernels_.contains("qsa_select_decode")?"qsa_select_decode":"qsa_select";
    ZERO_CHECK(add(select,{live,1,1},128,{buffer("scores"),buffer("cells"),ZeArg(step,16),u(blocks),u(stride_),
        u(cells)}));
    // The segments' partial sums live only until attn_merge joins them: a slice of the chunk's tokens at a time,
    // so the buffer holds one slice.
    for (uint32_t at=0;at<live;at+=qwen4_attn_slice) {
      const uint32_t slice=std::min(live-at,qwen4_attn_slice);
      const ZeArg query(buffer("q"),size_t(at)*heads*d*4);
      batch.set_gate(&*list);
      const ZeArg selected(buffer("cells"),size_t(at)*cells*4), gates(buffer("qg"),size_t(at)*heads*2*d*4);
      spread({.axis=1,.at=at,.rows=qwen4_attn_slice});
      if (fused_sparse) ZERO_CHECK(add("attn_qsa_prefill_nvfp4",{kv,slice,1},128,{query,gates,*keys,*values,selected,
          buffer("partials"),tiles,u(cells),u(kv),u(m),u(at)}));
      else if (split) ZERO_CHECK(split->attend(batch,slice,segments,query,buffer("partials"),selected,cells));
      else ZERO_CHECK(add("attn_qsa",{kv,slice,segments},128,{query,buffer("partials"),*keys,*values,
          selected,u(cells),u(kv)}));
      batch.set_gate(&*dense);
      const ZeArg causal(step,16+size_t(at)*16);
      spread({.axis=1,.at=at,.rows=qwen4_attn_slice});
      if (split) ZERO_CHECK(split->attend(batch,slice,segments,query,buffer("partials"),causal,0));
      else ZERO_CHECK(add("attn_g8",{kv,slice,segments},128,{query,buffer("partials"),*keys,*values,causal,u(kv)}));
      if (fused) {
        batch.set_gate(&*full);
        spread({.axis=1,.per=8,.at=at,.rows=qwen4_attn_slice});
        ZERO_CHECK(add("attn_full_prefill_nvfp4",{kv,slice/8,1},128,{query,gates,*keys,*values,causal,buffer("partials"),tiles,
            u(kv),u(m),u(at)}));
      }
      batch.set_gate(fused || fused_sparse?&*merge:nullptr);
      // Partials are local to this slice. Store scales and DPAS tiles at their chunk offsets.
      // Every slot of a gate holds the same grid. A closed dense gate selects the full QSA stride.
      spread({.axis=1,.at=at,.rows=qwen4_attn_slice});
      ZERO_CHECK(add("attn_merge_q16_compact",{heads,slice,1},64,
          {buffer("partials"),gates,tiles,u(m),u(heads),u(at),dense->args}));
      batch.set_gate(nullptr);
    }
    return xmx(*wo.words,*wo.scales,buffer("block"),d*heads,hidden);
  };

  const auto experts=[&]()->Status {
    const auto index=half && !i && half==&adjacent_->halves[1]?layers:i;
    const auto& logical=capture_routes?buffer("counts"):w_.expert_buffer(index,buffer("counts"));
    const uint32_t n=c_.experts, used=c_.experts_used, w=c_.expert_width, shared=c_.shared_width;
    ZERO_ASSIGN(router,w_.router(p+"ffn_gate_inp.weight",n,hidden));
    ZERO_ASSIGN(shared_row,w_.router(p+"ffn_gate_inp_shexp.weight",1,hidden));
    ZERO_ASSIGN(router_rows,qwen4_router_rows(*router,n,hidden));
    ZERO_ASSIGN(shared_rows,qwen4_router_rows(*shared_row,1,hidden));
    auto* cache=w_.experts();
    const bool direct=live==1 && i!=0 && w==512;
    ZERO_ASSIGN(planes,w_.expert_planes(c_,i,direct));
    const auto [gate,up,down]=planes;
    // Both joint gate/up variants and the down kernel use 32-bit surface offsets.
    if (std::max({gate->size(),up->size(),down->size()})>UINT32_MAX)
      return failure("Qwen4: a layer's expert weights must stay under 4 GB for the stateful expert kernels");
    ZERO_ASSIGN(sg,w_.q8_tiled(p+"ffn_gate_shexp.weight",shared,hidden));
    ZERO_ASSIGN(su,w_.q8_tiled(p+"ffn_up_shexp.weight",shared,hidden));
    ZERO_ASSIGN(sd,w_.q8_tiled(p+"ffn_down_shexp.weight",hidden,shared));
    // 256 router rows and the shared row, all BF16: moe_router_decode computes both, with the bits of the pair below.
    const bool compact=hidden==2048 && router_rows==(high_words|256u) && shared_rows==(high_words|1u);
    const bool routed=live==1 && compact;
    const bool picks=routed && kernels_.contains("moe_route_decode");
    if (picks) {
      // moe_router_decode and moe_top in one launch: the last row to store its logit picks the experts.
      ZERO_CHECK(add("moe_route_decode",{17,1,1},128,{buffer("mixed"),*router,*shared_row,buffer("logits"),
          buffer("gate_sum"),buffer("router_count"),routes,u(used)},!direct || cache));
    } else if (routed) {
      // The seventeenth group computes the shared gate with the same reduction as prefill.
      ZERO_CHECK(add("moe_router_decode",{17,1,1},128,
          {buffer("mixed"),*router,*shared_row,buffer("logits"),buffer("gate_sum")}));
    } else {
      // On 16-bit router rows the prompt projection adds in moe_router_batch's order. From 16 tokens it is the faster
      // one, about twice from 64. A recording that serves any length holds both, and the live tokens start one of them.
      constexpr uint32_t dense_router_from=16;
      const bool dense_router=(router_rows&high_words) && hidden%64==0;
      // Below it, short pieces and MTP checks take one launch for both: a row is 16 groups of experts and one for the gate.
      // Studio, 8 rows: 33 us a layer, against 38 us for moe_router_batch's router and 36 us for its one-row gate.
      const bool few=compact && kernels_.contains("moe_router_decode");
      if (few && (live<dense_router_from || batch.follows_rows())) {
        spread({.axis=1,.below=dense_router_from});
        ZERO_CHECK(add("moe_router_decode",{17,std::min(live,dense_router_from-1),1},128,
            {buffer("mixed"),*router,*shared_row,buffer("logits"),buffer("gate_sum")}));
      }
      if (!few && (!dense_router || (live>1 && live<dense_router_from) || batch.follows_rows())) {
        spread({.axis=1,.per=8,.below=dense_router?dense_router_from:UINT32_MAX});
        ZERO_CHECK(add("moe_router_batch",{(n+15)/16,m/8,1},128,
            {buffer("mixed"),*router,buffer("logits"),u(m),u(hidden),u(router_rows),u(n)},false));
      }
      if (dense_router && (live==1 || live>=dense_router_from))
        ZERO_CHECK(project(buffer("mixed"),*router,buffer("logits"),n,false,dense_router_from));
      // One row per token with a stride of 16 floats, as moe_sum reads it.
      if (!few || live>=dense_router_from || batch.follows_rows()) {
        spread({.axis=1,.per=8,.from=few?dense_router_from:0});
        ZERO_CHECK(add("moe_router_batch",{1,m/8,1},128,
            {buffer("mixed"),*shared_row,buffer("gate_sum"),u(m),u(hidden),u(shared_rows),u(16)}));
      }
    }
    if (!picks) {
      spread({.axis=0});
      ZERO_CHECK(add("moe_top",{live,1,1},16,{buffer("logits"),routes,u(n),u(used)},!direct || cache));
    }
    if (pending && pending->route_log_)
      ZERO_CHECK(batch.add("route_log",pending->kernels_.at("route_log").kernel,
          {(live*2*used+127)/128,1,1},{128,1,1},{routes,*pending->route_log_,u(live*2*used),u(i*live*2*used)},false));
    const auto shared_expert=[&]()->Status {
      ZERO_CHECK(xmx(*sg.words,*sg.scales,buffer("s_gate"),hidden,shared,false));
      ZERO_CHECK(xmx(*su.words,*su.scales,buffer("s_up"),hidden,shared));
      ZERO_CHECK(pack(buffer("s_gate"),buffer("s_up"),shared,7));  // SiLU(gate) * up
      return xmx(*sd.words,*sd.scales,buffer("shared"),shared,hidden);
    };
    if (direct) {
      // One launch packs the row for both expert projections: INT16 tiles for Q8_0, FP16 words for IQ4_XS.
      const auto pack_row=[&]()->Status {
        if (hidden==2048 && kernels_.contains("pack_decode"))
          return add("pack_decode",{hidden/512,1,1},128,
              {buffer("mixed"),tiles,buffer("x16_tiles"),u(hidden/32),u(m)});
        ZERO_CHECK(pack(buffer("mixed"),buffer("mixed"),hidden,5,false));
        return add("f16_pack",{hidden/256,1,1},128,
            {buffer("mixed"),buffer("mixed"),buffer("x16_tiles"),buffer("x16lo"),u(0)});
      };
      // Group Z writes in route order, independently of the shared expert and of the other routes.
      const auto routed_experts=[&](const ZeArg& ids,bool wait)->Status {
        ZERO_CHECK(add("moe_iq4xs_row",{1,w/32,used},64,{buffer("x16_tiles"),*gate,ids,*up,buffer("slot_tiles")}));
        return add("moe_q4k_row",{hidden/32,1,used},32,{buffer("slot_tiles"),*down,ids,buffer("outputs")},wait);
      };
      // One row always fits in the cache. Its physical slots look up the weights; the logical routes stay as
      // they are for moe_sum. While missing experts are read, the cached routes and the shared expert run.
      if (cache)
        return cache->record(batch,i,routes,1,nullptr,
            [&]()->Status {
              ZERO_CHECK(pack_row());
              ZERO_CHECK(routed_experts(cache->cached(),false));
              return shared_expert();
            },
            [&]{ return routed_experts(cache->missed(),true); });
      ZERO_CHECK(pack_row());
      ZERO_CHECK(routed_experts(routes,false));
    } else if (defer_experts) {
      ZERO_CHECK(pack(buffer("mixed"),buffer("mixed"),hidden,5));
    } else {
      const auto& counts=layer_counts_.empty()?logical:layer_counts_[index];
      // One work-group, a work-item per expert: the lists and where each begins in the tiles; its SLM slot
      // words hold choices 0..15.
      ZERO_CHECK(add("moe_group",{1,1,1},n,{routes,counts,buffer("order"),buffer("starts"),ZeArg(step,4),u(used),
          u(m)}));
      const auto* plan=cache && w_.captures_experts() && !capture_routes?&logical:nullptr;
      // moe_iq4xs_joint_rows reads each entry's row through the lists, so one FP16 copy of the rows takes the place of
      // the token/slot tiles. Layer zero and the MTP check of resident experts keep the tiles.
      const bool by_rows=i!=0 && used==8 && !(pending && !w_.experts()) && kernels_.contains("moe_iq4xs_joint_rows");
      const auto tile=[&]()->Status {
        // Reuse the shared expert pack for layer zero. Rounding this input to FP16 can
        // change the top-eight cutoff in later layers. Both paths write the same down tiles.
        ZERO_CHECK(pack(buffer("mixed"),buffer("mixed"),hidden,5));
        if (by_rows) {
          spread({.axis=0,.times=hidden/256});
          return add("f16_pack",{m*(hidden/256),1,1},128,
              {buffer("mixed"),buffer("mixed"),buffer("x16_tiles"),buffer("x16lo"),u(0)});
        }
        const std::array<uint32_t,3> lists{n,(m+7)/8,1};
        spread({.axis=1,.per=8});
        if (i==0)
          return add("moe_tile_a16",lists,64,{tiles,counts,buffer("order"),buffer("starts"),
              buffer("x16_tiles"),u(hidden),u(m),u(used)});
        return add("moe_tile_f16",lists,64,{buffer("mixed"),buffer("mixed"),counts,buffer("order"),
            buffer("starts"),buffer("x16_tiles"),u(hidden),u(m),u(used),u(0)});
      };
      // Each pass writes the token/slot pairs from its own lists, with unchanged
      // tile indices and arithmetic. Cached weights stay in their device slots.
      // `which` is the array of counts with the lengths (expert_lists): 0 the lists by expert, else one of the
      // cached ones, whose starts and order are in the second half.
      auto gate_up=[&](ExpertPlanes weights,uint32_t bound,uint32_t which)->Status {
        const size_t offset=which?n*4:0;
        const ZeArg lengths(counts,size_t(which)*n*4),starts(buffer("starts"),offset),order(buffer("order"),offset*m);
        const uint32_t entries=i==0?32:64, rows=i==0?64:32;
        // For resident weights a route directly names the expert. Its first occurrence
        // processes the entire eight-entry tile, including any repeated routes.
        if (pending && i!=0 && used==8 && !w_.experts()) {
          ZERO_CHECK(add("moe_iq4xs_verify",{1,w/32,live*used},32,
              {buffer("x16_tiles"),*weights.gate,routes,*weights.up,starts,buffer("slot_tiles"),
               u(hidden),u(w),u(m),order}));
        } else {
          spread({.axis=0,.per=entries});
          const char* kernel=i==0?"moe_iq4xs_a16":by_rows?"moe_iq4xs_joint_rows":"moe_iq4xs_joint";
          const std::string name=std::string(kernel)+expert_list_suffix[which];
          const std::array<uint32_t,3> grid{(m+entries-1)/entries,w/rows,bound}, group{rows,1,1};
          if (by_rows) {
            ZERO_CHECK(batch.add(name,kernels_.at(kernel).kernel,grid,group,{buffer("x16_tiles"),*weights.gate,lengths,
                *weights.up,starts,buffer("slot_tiles"),u(hidden),u(w),u(m),order}));
          } else {
            ZERO_CHECK(batch.add(name,kernels_.at(kernel).kernel,grid,group,{buffer("x16_tiles"),*weights.gate,lengths,
                *weights.up,starts,buffer("slot_tiles"),u(hidden),u(w),u(m)}));
          }
        }
        return Status{};
      };
      auto down_lists=[&](ExpertPlanes weights,uint32_t bound,uint32_t which)->Status {
        const size_t offset=which?n*4:0;
        const ZeArg lengths(counts,size_t(which)*n*4),starts(buffer("starts"),offset),order(buffer("order"),offset*m);
        spread({.axis=0,.per=32,.rows=64});
        return batch.add(std::string("moe_q4k_f16")+expert_list_suffix[which],kernels_.at("moe_q4k_f16").kernel,
            {qwen4_q4k_f16_groups(live),hidden/256,bound},{64,1,1},
            {buffer("slot_tiles"),*weights.down,lengths,order,starts,buffer("outputs"),u(w),u(hidden),u(m)});
      };
      if (!cache) {
        ZERO_CHECK(tile());
        ZERO_CHECK(gate_up(planes,n,0));
        ZERO_CHECK(down_lists(planes,n,0));
        return shared_expert();
      }
      // The last text rows predict the next experts better than frequency
      // across image patches. Only the planner sees scores. Reuse the dead
      // router logits so packing, activity and split keep the true counts.
      const bool recent=vision_ && kernels_.contains("vision_expert_rank");
      if (recent) ZERO_CHECK(add("vision_expert_rank",{n,1,1},8,
          {counts,buffer("order"),buffer("logits"),u(m),u(uint32_t(std::countr_zero(used)))}));
      // Reclaim keeps at least 'used' slots per layer. For one live row all
      // selected experts fit, so split leaves every overflow list empty.
      const bool overflow=live>1;
      const auto held=cache->planes(i,true);
      const uint32_t bound=cache->list_bound();
      // While the missing experts are read, those in their slots and the shared expert compute. A paired chunk's
      // tiles share memory with its outputs, so there every list's gate and up run before any down.
      ZERO_CHECK(cache->record(batch,i,recent?buffer("logits"):counts,0,plan,
          [&]()->Status {
            ZERO_CHECK(tile());
            ZERO_CHECK(cache->split(batch,counts,buffer("starts"),buffer("order"),m,plan));
            ZERO_CHECK(gate_up(held,bound,2));
            if (!half) ZERO_CHECK(down_lists(held,bound,2));
            return shared_expert();
          }));
      // The passes for the missed experts are not recorded as record()'s `after`, which is jumped over without a
      // miss: these kernels leave another register mode than the one before the jump. Their lists are empty then.
      ZERO_CHECK(gate_up(held,bound,3));
      if (!half) ZERO_CHECK(down_lists(held,bound,3));
      if (overflow) {
        ZERO_CHECK(gate_up(planes,n,0));
        ZERO_CHECK(down_lists(planes,n,0));
      }
      return half?down_lists(held,bound,1):Status{};
    }
    return shared_expert();
  };

  ZERO_CHECK(connect(p+"hc_attn",hc.prepared(i),p+"hc_ffn",
      [&]()->Status { return c_.recurrent[i]?delta_net():attention(); }));
  return connect(p+"hc_ffn",true,hc.next_attention(i),experts);
}
}
