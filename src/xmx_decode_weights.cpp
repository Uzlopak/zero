#include "xmx_decode_weights.hpp"
#include "model_moe_pack.hpp"
#include "non_moe_gpu.hpp"
#include "weight_repack.hpp"
#include <vector>

namespace zero {
Result<Buffer> upload_xmx_decode_weights(VkDeviceContext& ctx,std::span<const uint8_t> raw,
                                        uint32_t experts,bool device_local) {
  constexpr uint32_t h=2304,n=1152;
  if (!experts || raw.size()!=uint64_t(experts)*2*n*(h/64)*36)
    return failure("invalid NVFP4 M1 weight fixture extent");
  if (device_local) {
    ZERO_ASSIGN(weights,Buffer::device_local(ctx,raw.size(),VK_BUFFER_USAGE_STORAGE_BUFFER_BIT));
    // Use the production GPU repacker and bounded staging. Keep the CPU source
    // intact for the independent oracle; preparation is outside timing.
    ZERO_ASSIGN(repack,WeightRepack::create(ctx,raw.data(),raw.size(),
        {.discard_source=false,.staging_bytes=4ull<<20,.reclaim_below=0}));
    ZERO_CHECK(repack->xmx(raw,weights,n,h/64,experts,true,false,true));
    return weights;
  }
  std::vector<uint8_t> packed(raw.size());
  pack_xmx_nvfp4(raw,packed.data(),n,h/64,experts,true);
  return kernel_upload<uint8_t>(ctx,packed);
}
}
