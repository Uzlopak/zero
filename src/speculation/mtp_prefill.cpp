#include "speculation/mtp_prefill.hpp"

#include <bit>
#include <cstring>

namespace zero {
Result<std::unique_ptr<Qwen4ZeMtpPrefill>> Qwen4ZeMtpPrefill::create(ZeContext& context,
    const ZeBuffer& residuals,uint32_t width,uint32_t row_floats,uint32_t positions,const Recorder& record,
    float epsilon,float rope_base,uint32_t tile) {
  if(width<3 || width>1024 || positions<width || !row_floats || !record ||
      uint64_t(width)*row_floats*4>residuals.size() || (tile!=8 && tile!=16))
    return failure("Qwen4: invalid MTP prefill window");
  auto p=std::unique_ptr<Qwen4ZeMtpPrefill>(new Qwen4ZeMtpPrefill(width,positions,tile));
  const uint32_t count=width-2;
  const uint32_t groups=(count+tile-1)/tile;
  ZERO_ASSIGN(ids,ZeBuffer::create(context,size_t(count)*4)); p->ids_=std::move(ids);
  ZERO_ASSIGN(steps,ZeBuffer::create(context,size_t(groups)*16)); p->steps_=std::move(steps);
  ZERO_ASSIGN(batch,ZeBatch::create(context,groups*32)); p->batch_.emplace(std::move(batch));
  p->batch_->set_section("mtp prefill cache");
  for(uint32_t t=0;t<count;t+=tile) {
    const uint32_t take=std::min(tile,count-t);
    uint32_t* step=p->steps_.data<uint32_t>()+size_t(t/tile)*4;
    step[1]=take; step[2]=std::bit_cast<uint32_t>(epsilon); step[3]=std::bit_cast<uint32_t>(rope_base);
    ZERO_ASSIGN(id,ZeBuffer::view(p->ids_,size_t(t)*4,size_t(take)*4)); p->views_.push_back(std::move(id));
    const auto& id_view=p->views_.back();
    ZERO_ASSIGN(position,ZeBuffer::view(p->steps_,size_t(t/tile)*16,16)); p->views_.push_back(std::move(position));
    const auto& position_view=p->views_.back();
    ZERO_ASSIGN(input,ZeBuffer::view(residuals,size_t(t)*row_floats*4,size_t(take)*row_floats*4));
    p->views_.push_back(std::move(input));
    ZERO_CHECK(record(*p->batch_,id_view,position_view,p->views_.back(),take));
  }
  ZERO_CHECK(p->batch_->prepare());
  return p;
}

Status Qwen4ZeMtpPrefill::run(std::span<const uint32_t> tokens,uint32_t position,ZeProfile* profile) {
  if(tokens.size()!=width_ || position>positions_-width_) return failure("Qwen4: invalid MTP prefill run");
  std::memcpy(ids_.mapped(),tokens.data()+1,size_t(width_-2)*4);
  for(uint32_t t=0;t<width_-2;t+=tile_) steps_.data<uint32_t>()[size_t(t/tile_)*4]=position+t;
  ZERO_CHECK(batch_->run(profile!=nullptr));
  if(!profile) return {};
  ZERO_ASSIGN(times,batch_->timings());
  for(size_t i=0;i<times.dispatch_ms.size();++i) {
    auto& cost=(*profile)["draft cache "+batch_->name(i)];
    cost.ms+=times.dispatch_ms[i]; cost.weight_bytes+=times.dispatch_weight_bytes[i];
  }
  return {};
}
}
