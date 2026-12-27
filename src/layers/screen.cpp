#include "layers/screen.hpp"
#include "core/parallel.hpp"
#include "format/gguf_decode.hpp"
#include "layers/dense.hpp"
#include "layers/need.hpp"

#include <algorithm>

namespace zero {
Result<Qwen4ScreenPack> qwen4_screen_pack(std::span<const uint8_t> raw, uint32_t rows, uint32_t width) {
  ZERO_ASSIGN(row_bytes,gguf_row_bytes(GgufType::Q6_K,width));
  if (!rows || raw.size()!=size_t(rows)*row_bytes) return failure("Qwen4 screen: the matrix is not whole Q6_K rows");
  const uint32_t blocks=width/32, tiles=(rows+15)/16;
  Qwen4ScreenPack pack{std::vector<uint32_t>(size_t(tiles)*blocks*16*2),std::vector<uint16_t>(size_t(tiles)*blocks*16)};
  ZERO_CHECK(parallel_ranges(rows,1,[&](size_t first,size_t last)->Status {
    std::vector<float> values(width);
    for (size_t row=first;row<last;++row) {
      const auto failed=[&](const Error& error)->Status {
        return failure("Qwen4 screen: row "+std::to_string(row)+": "+error.message,error.code);
      };
      if (auto decoded=gguf_decode_row(GgufType::Q6_K,raw.subspan(row*row_bytes,row_bytes),values);!decoded)
        return failed(decoded.error());
      for (uint32_t b=0;b<blocks;++b) {
        const auto fitted=screen_fit(std::span<const float,32>(values.data()+size_t(b)*32,32));
        if (!fitted) return failed(fitted.error());
        const size_t at=((row/16)*blocks+b)*16+row%16;
        pack.codes[2*at]=fitted->codes[0];
        pack.codes[2*at+1]=fitted->codes[1];
        pack.steps[at]=fitted->step;
      }
    }
    return {};
  }));
  return pack;
}

struct Qwen4ZeScreen::Table {
  const ZeContext* context;
  uint32_t rows,width;
  ZeBuffer codes,steps;
};

size_t Qwen4ZeScreen::scratch_bytes(uint32_t rows,uint32_t width) {
  return (width/32+width/4)*4+size_t(rows)*4+kBestBytes;
}

size_t Qwen4ZeScreen::device_bytes(uint32_t rows, uint32_t width) {
  const size_t groups=size_t((rows+15)/16)*16*(width/32);
  return groups*10+scratch_bytes(rows,width);
}

Result<Qwen4ZeScreen> Qwen4ZeScreen::create(ZeContext& context, const std::string& directory,
                                            std::span<const uint8_t> raw, uint32_t rows, uint32_t width,
                                            std::shared_ptr<const Table> shared) {
  if (width%256) return failure("Qwen4 screen: the width must be whole Q6_K blocks");
  if (shared && (shared->context!=&context || shared->width!=width || shared->rows!=rows || !raw.empty()))
    return failure("Qwen4 screen: incompatible shared table");
  constexpr const char* names[]={"screen_pack","screen","head_choice","dense_q6k_screened"};  // by Kernel
  static_assert(std::size(names)==count);
  ZERO_ASSIGN(kernels,qwen4_load_kernels(context,directory,names));
  Qwen4ZeScreen made(std::move(kernels));
  made.rows_=rows;
  made.width_=width;
  const auto device=[&](ZeBuffer& buffer, size_t bytes, const void* source)->Status {
    ZERO_ASSIGN(created,ZeBuffer::create(context,bytes,ZeMemory::device));
    buffer=std::move(created);
    // A device buffer is zero-filled.
    return source?context.copy(buffer.mapped(),source,bytes):Status{};
  };
  if (!shared) {
    ZERO_ASSIGN(pack,qwen4_screen_pack(raw,rows,width));
    auto table=std::make_shared<Table>(Table{&context,rows,width,{},{}});
    // The steps are read as 32-bit words, two halves each: their count, whole tiles of 16, is even.
    ZERO_CHECK(device(table->codes,pack.codes.size()*4,pack.codes.data()));
    ZERO_CHECK(device(table->steps,pack.steps.size()*2,pack.steps.data()));
    shared=std::move(table);
  }
  made.table_=std::move(shared);
  ZERO_CHECK(device(made.activation_,size_t(width/32+width/4)*4,nullptr));
  ZERO_CHECK(device(made.scores_,size_t(rows)*4,nullptr));
  ZERO_CHECK(device(made.best_,kBestBytes,nullptr));
  return made;
}

Status Qwen4ZeScreen::pack(ZeBatch& batch,const ZeBuffer& x) const {
  ZERO_CHECK(qwen4_ze_need("screen",{{"x",x,uint64_t(width_)*4}}));
  ZERO_CHECK(batch.add("head_choice",kernel(choice),{1,2,1},{8,1,1},{ZeArg(best_,kScreenKey),best_,ZeArg::u32(0)},false));
  // The screen reads a single vector with one activation scale per 32 channels.
  return batch.add("screen pack",kernel(activations),{(width_/32+127)/128,1,1},{128,1,1},
      {x,activation_,ZeArg::u32(width_/32)});
}

Status Qwen4ZeScreen::record(ZeBatch& batch, const Buffers& b) const {
  const auto u=ZeArg::u32;
  const uint32_t tiles=(rows_+15)/16;
  ZERO_CHECK(check(b));
  ZERO_CHECK(pack(batch,b.x));
  // The approximate logits: two SIMD8 subgroups per tile of 16 rows, eight tiles per group.
  ZERO_CHECK(batch.add("screen",kernel(score),{(tiles+7)/8,1,1},{128,1,1},
      {activation_,table_->codes,table_->steps,scores_,u(width_),u(rows_),ZeArg(best_,kScreenKey)}));
  return finish(batch,b);
}

Status Qwen4ZeScreen::score_pair(ZeBatch& batch,const ZeKernel& kernel,const Qwen4ZeScreen& peer,
                                const ZeGate* left,const ZeGate* right) const {
  if (&peer==this || table_!=peer.table_ || bool(left)!=bool(right))
    return failure("incompatible MTP screens");
  const auto u=ZeArg::u32;
  // The first depth is unconditional. Later depths read each chain's
  // first indirect grid, which the preceding decision clears on stop.
  return batch.add("screen pair",kernel,{(rows_+127)/128,1,1},{128,1,1},
      {activation_,table_->codes,table_->steps,scores_,u(width_),u(rows_),peer.activation_,peer.scores_,
       left?left->args:activation_,right?right->args:peer.activation_,u(left!=nullptr),
       ZeArg(best_,kScreenKey),ZeArg(peer.best_,kScreenKey)});
}

Status Qwen4ZeScreen::choose(ZeBatch& batch,const ZeArg& key,const ZeBuffer& token) const {
  return batch.add("head_choice",kernel(choice),{1,1,1},{8,1,1},{key,token,ZeArg::u32(1)});
}

Status Qwen4ZeScreen::check(const Buffers& b) const {
  ZERO_ASSIGN(block,qwen4_ze_block_bytes(GgufType::Q6_K));
  return qwen4_ze_need("screen",{{"x",b.x,uint64_t(width_)*4},
      {"output matrix",b.output,qwen4_ze_bytes(rows_,width_/256,block)},{"logits",b.logits,uint64_t(rows_)*4},
      {"token",b.token,4}});
}

Status Qwen4ZeScreen::finish(ZeBatch& batch,const Buffers& b) const {
  const auto u=ZeArg::u32;
  ZERO_CHECK(check(b));
  ZERO_CHECK(choose(batch,ZeArg(best_,kScreenKey),best_));
  // The rows near the screen's best, exactly; eight rows a thread, 128 rows per group.
  ZERO_CHECK(batch.add("screen rescore",kernel(rescore),{(rows_+127)/128,1,1},{128,1,1},
      {b.x,b.output,b.logits,scores_,best_,u(width_),u(rows_),ZeArg::f32(margin),ZeArg(best_,kRescoreKey)}));
  return choose(batch,ZeArg(best_,kRescoreKey),b.token);
}
}
