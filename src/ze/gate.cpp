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
