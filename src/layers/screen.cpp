#include "layers/screen.hpp"
#include "format/qwen4_decode.hpp"

#include <algorithm>
#include <thread>

namespace zero {
Result<Qwen4ScreenPack> qwen4_screen_pack(std::span<const uint8_t> raw, uint32_t rows, uint32_t width) {
  ZERO_ASSIGN(row_bytes,qwen4_row_bytes(GgufType::Q6_K,width));
  if (!rows || raw.size()!=size_t(rows)*row_bytes) return failure("Qwen4 screen: the matrix is not whole Q6_K rows");
  const uint32_t blocks=width/32, tiles=(rows+15)/16;
  Qwen4ScreenPack pack{std::vector<uint32_t>(size_t(tiles)*blocks*16*2),std::vector<uint16_t>(size_t(tiles)*blocks*16)};
  // Workers take stretches of rows; a failed decode is reported once they are done.
  const size_t workers=std::max(1u,std::thread::hardware_concurrency()), per=(rows+workers-1)/workers;
  std::vector<uint8_t> failed(workers,0);
  {
    std::vector<std::jthread> threads;
    for (size_t w=0;w<workers;++w)
      threads.emplace_back([&,w] {
        std::vector<float> values(width);
        for (size_t row=w*per;row<std::min<size_t>((w+1)*per,rows);++row) {
          if (!qwen4_decode_row(GgufType::Q6_K,raw.subspan(row*row_bytes,row_bytes),values)) { failed[w]=1; return; }
          for (uint32_t b=0;b<blocks;++b) {
            const auto fitted=screen_fit(std::span<const float,32>(values.data()+size_t(b)*32,32));
            if (!fitted) { failed[w]=1; return; }
            const size_t at=((row/16)*blocks+b)*16+row%16;
            pack.codes[2*at]=fitted->codes[0];
            pack.codes[2*at+1]=fitted->codes[1];
            pack.steps[at]=fitted->step;
          }
        }
      });
  }
  if (std::ranges::any_of(failed,[](uint8_t f) { return f!=0; })) return failure("Qwen4 screen: cannot decode or fit a row",ErrorCode::validation);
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
  ZERO_ASSIGN(screen_pack,Qwen4ZeKernel::load(context,directory,"screen_pack"));
  ZERO_ASSIGN(screen,Qwen4ZeKernel::load(context,directory,"screen"));
  ZERO_ASSIGN(choice,Qwen4ZeKernel::load(context,directory,"head_choice"));
  ZERO_ASSIGN(rescore,Qwen4ZeKernel::load(context,directory,"dense_q6k_screened"));
  Qwen4ZeScreen made(std::move(screen_pack),std::move(screen),std::move(choice),std::move(rescore));
  made.rows_=rows;
  made.width_=width;
  const auto device=[&](ZeBuffer& buffer, size_t bytes, const void* source)->Status {
    ZERO_ASSIGN(created,ZeBuffer::create(context,bytes,ZeMemory::device));
    buffer=std::move(created);
    return source?context.copy(buffer.mapped(),source,bytes):context.fill_zero(buffer.mapped(),bytes);
  };
  if (!shared) {
    ZERO_ASSIGN(pack,qwen4_screen_pack(raw,rows,width));
    auto table=std::make_shared<Table>(Table{&context,rows,width,{},{}});
    // The steps are read as 32-bit words, two halves each: an odd count gets a zero half.
    pack.steps.resize((pack.steps.size()+1)/2*2);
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
  ZERO_CHECK(batch.add("head_choice",choice_.kernel,{1,2,1},{8,1,1},{ZeArg(best_,kKeys),best_,ZeArg::u32(0)},false));
  // The screen reads a single vector with one activation scale per 32 channels.
  return batch.add("screen pack",pack_.kernel,{(width_/32+127)/128,1,1},{128,1,1},
      {x,activation_,ZeArg::u32(width_/32)});
}

Status Qwen4ZeScreen::record(ZeBatch& batch, const Buffers& b) const {
  const auto u=ZeArg::u32;
  const uint32_t tiles=(rows_+15)/16;
  ZERO_CHECK(pack(batch,b.x));
  // The approximate logits: two SIMD8 subgroups per tile of 16 rows, eight tiles per group.
  ZERO_CHECK(batch.add("screen",screen_.kernel,{(tiles+7)/8,1,1},{128,1,1},
      {activation_,table_->codes,table_->steps,scores_,u(width_),u(rows_),ZeArg(best_,kKeys)}));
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
       ZeArg(best_,kKeys),ZeArg(peer.best_,kKeys)});
}

Status Qwen4ZeScreen::choose(ZeBatch& batch,const ZeArg& key,const ZeBuffer& token) const {
  return batch.add("head_choice",choice_.kernel,{1,1,1},{8,1,1},{key,token,ZeArg::u32(1)});
}

Status Qwen4ZeScreen::finish(ZeBatch& batch,const Buffers& b) const {
  const auto u=ZeArg::u32;
  ZERO_CHECK(choose(batch,ZeArg(best_,kKeys),best_));
  // The rows near the screen's best, exactly; sixteen rows per group.
  ZERO_CHECK(batch.add("screen rescore",rescore_.kernel,{(rows_+15)/16,1,1},{128,1,1},
      {b.x,b.output,b.logits,scores_,best_,u(width_),u(rows_),ZeArg::f32(margin),ZeArg(best_,kKeys+8)}));
  return choose(batch,ZeArg(best_,kKeys+8),b.token);
}
}
