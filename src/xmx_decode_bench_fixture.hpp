#pragma once
#include "xmx_decode_record.hpp"
#include "xmx_decode_real_weights.hpp"
#include "model_moe_capture.hpp"
#include <memory>
#include <optional>
namespace zero {
struct XmxBenchFixture {
  std::vector<uint8_t> raw;
  std::vector<float> host_input;
  std::vector<Buffer> buffers;
  std::optional<KernelBatch> control,candidate;
  [[nodiscard]] static Result<std::unique_ptr<XmxBenchFixture>> create(VkDeviceContext&,bool fallback,
      uint32_t k_splits=1,uint32_t workgroup=32,uint32_t output_tiles=1,uint32_t control_workgroup=0,
      bool global=false,bool route_pack=false,uint32_t bank_experts=8,bool device_local=false,
      const XmxDecodeRealWeights* real=nullptr,const ModelMoeCapture* capture=nullptr);
};
}
