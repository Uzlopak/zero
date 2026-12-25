#include "ze/batch.hpp"
#include <algorithm>
#include <cstring>
#include <limits>

namespace zero {
Result<ZeGate> ZeGate::create(ZeContext& ctx, bool on_gpu, uint32_t slots) {
  if (!slots || (on_gpu && slots!=kSlots)) return failure("unsupported gate size");
  ZeGate gate;
  gate.on_gpu=on_gpu;
  gate.slots=slots;
  ZERO_ASSIGN(args,ZeBuffer::create(ctx,size_t(slots)*kStrideBytes,on_gpu?ZeMemory::device:ZeMemory::shared));
  ZERO_ASSIGN(grids,ZeBuffer::create(ctx,size_t(slots)*kStrideBytes));
  gate.args=std::move(args);
  gate.grids=std::move(grids);
  return gate;
}
void ZeGate::resize(uint32_t rows) const {
  for (const auto& [slot,spread,grid]:followers) {
    const uint64_t here=std::min(rows>spread.at?rows-spread.at:0u,spread.rows);
    std::array<uint32_t,3> now=grid;
    now[spread.axis]=uint32_t((here*spread.times+spread.per-1)/spread.per);
    if (!now[spread.axis] || rows<spread.from || rows>=spread.below) now={};
    std::memcpy(static_cast<char*>(grids.mapped())+size_t(slot)*kStrideBytes,now.data(),sizeof now);
  }
}
Status ZeGate::open() const {
  if (on_gpu) return failure("the host cannot open a GPU gate");
  if (!args.mapped() || args.size()!=grids.size()) return failure("invalid or moved-from gate");
  std::memcpy(args.mapped(),grids.mapped(),args.size());
  return {};
}
Status ZeGate::close() const {
  if (on_gpu) return failure("the host cannot close a GPU gate");
  if (!args.mapped() || args.size()!=grids.size()) return failure("invalid or moved-from gate");
  std::memset(args.mapped(),0,args.size());
  return {};
}
}
