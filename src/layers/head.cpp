#include "layers/head.hpp"
#include "layers/dense.hpp"

namespace zero {
namespace {
constexpr uint32_t tile_logits=1024;  // the logits of one `partials` pair
}

Result<Qwen4ZeHead> Qwen4ZeHead::create(ZeContext& context, const std::string& directory) {
  constexpr const char* names[]={"embed_q5k","dense_q6k","dense_q6k_head","greedy","head_choice"};  // by Kernel
  static_assert(std::size(names)==count);
  ZERO_ASSIGN(kernels,qwen4_load_kernels(context,directory,names));
  return Qwen4ZeHead(std::move(kernels));
}

Status Qwen4ZeHead::embed(ZeBatch& batch, const ZeBuffer& ids, const ZeBuffer& table, const ZeBuffer& residual,
                          uint32_t hidden, uint32_t streams, uint32_t vocab) const {
  if (!hidden || hidden%256 || !streams || !vocab) return failure("Qwen4: unsupported embedding shape");
  ZERO_ASSIGN(block,qwen4_ze_block_bytes(GgufType::Q5_K));
  ZERO_CHECK(qwen4_ze_need("embedding",{{"table",table,qwen4_ze_bytes(vocab,hidden/256,block)},{"ids",ids,4},
      {"residual",residual,qwen4_ze_bytes(hidden,streams,4)}}));
  return batch.add("embedding",kernel(embedding),{hidden/32,1,1},{32,1,1},
      {ids,ZeArg(table).reads(table.size()/vocab),residual,ZeArg::u32(hidden),ZeArg::u32(streams),ZeArg::u32(vocab)});
}

Status Qwen4ZeHead::record(ZeBatch& batch, const Qwen4ZeHc& hc, const Qwen4ZeHcShape& s, const ZeBuffer& residual,
                           const Qwen4ZeHc::Weights& w, const Qwen4ZeHc::State& state, const Output& out,
                           uint32_t vocab) const {
  // The output matrix takes the mixer's width in blocks of 256.
  if (!vocab || s.width%256) return failure("Qwen4: unsupported head shape");
  const uint32_t tiles=(vocab-1)/tile_logits+1;
  ZERO_ASSIGN(block,qwen4_ze_block_bytes(GgufType::Q6_K));
  ZERO_CHECK(qwen4_ze_need("head",{{"output matrix",out.output,qwen4_ze_bytes(vocab,s.width/256,block)},
      {"logits",out.logits,uint64_t(vocab)*4},{"partials",out.partials,uint64_t(tiles)*8},{"token",out.token,4}}));
  // Before head_choice is recorded: the mixer must not be refused behind it.
  ZERO_CHECK(hc.check(s,residual,w,state,false));
  // Four pairs of Q6_K blocks per row, eight whole rows per group, with 32-bit surface offsets. Its threads raise one
  // best score, so the logits need no second read. The clear runs beside the mixer.
  if (s.width==2048 && vocab%8==0 && state.mixed.size()<=UINT32_MAX &&
      out.output.size()<=UINT32_MAX && out.logits.size()<=UINT32_MAX) {
    const auto choose=[&](uint32_t mode, bool wait) {
      return batch.add("head_choice",kernel(choice),{1,1,1},{8,1,1},{out.partials,out.token,ZeArg::u32(mode)},wait);
    };
    ZERO_CHECK(choose(0,false));
    ZERO_CHECK(hc.mix(batch,s,residual,w,state,false));
    ZERO_CHECK(batch.add("dense_q6k_head",kernel(paired),{vocab/8,1,1},{64,1,1},
        {state.mixed,out.output,out.logits,ZeArg::u32(s.width),ZeArg::u32(vocab),out.partials}));
    return choose(1,true);
  }
  ZERO_CHECK(hc.mix(batch,s,residual,w,state,false));
  ZERO_CHECK(qwen4_ze_dense(batch,kernel(dense),state.mixed,out.output,out.logits,s.width,vocab));
  const auto pass=[&](uint32_t mode, uint32_t groups) {
    return batch.add("greedy",kernel(greedy),{groups,1,1},{8,1,1},
        {out.logits,out.partials,out.token,ZeArg::u32(vocab),ZeArg::u32(mode),ZeArg::u32(tiles)});
  };
  ZERO_CHECK(pass(0,tiles));
  return pass(1,1);
}
}
