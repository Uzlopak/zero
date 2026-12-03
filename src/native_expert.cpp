#include "native_expert.hpp"
#include "native_quant.hpp"
#include <cstring>

namespace zero {
Result<NativeExpertView> NativeExpertView::create(const SafeTensorsFile& file,std::string_view name) {
  NativeExpertView view;
  ZERO_ASSIGN(weight,file.find(name));view.weight_=weight;
  ZERO_ASSIGN(scale,file.find(std::string(name)+"_scale"));view.scale_=scale;
  view.nvfp4_=weight->dtype=="U8";
  if ((!view.nvfp4_ && weight->dtype!="F8_E4M3") ||
      scale->dtype!=(view.nvfp4_?"F8_E4M3":"U8") || weight->shape.size()!=3 || scale->shape.size()!=3)
    return failure("unsupported native expert dtype or rank",ErrorCode::validation);
  view.experts_=weight->shape[0];view.rows_=weight->shape[1];
  if (weight->shape[2]>UINT64_MAX/2) return failure("native expert columns overflow");
  view.columns_=weight->shape[2]*(view.nvfp4_?2u:1u);
  const uint64_t group=view.nvfp4_?16:32;
  // Infer physical scale groups from stored shape: HF's MXFP8 config says
  // [32,32], but the release stores separate scale bytes for every row / K32.
  if (!view.experts_ || !view.rows_ || !view.columns_ || view.columns_%group ||
      scale->shape!=std::vector<uint64_t>{view.experts_,view.rows_,view.columns_/group})
    return failure("unsupported native expert scale shape",ErrorCode::validation);
  if (view.nvfp4_) {
    ZERO_ASSIGN(amax,file.find(std::string(name)+"_amax"));view.amax_=amax;
    ZERO_ASSIGN(denominator,file.find(std::string(name)+"_outer_scale_denominator"));view.denominator_=denominator;
    if (amax->dtype!="F32" || amax->shape!=std::vector<uint64_t>{view.experts_} ||
        denominator->dtype!="F32" || denominator->shape!=std::vector<uint64_t>{1})
      return failure("invalid native expert outer scales",ErrorCode::validation);
  } else if (file.find(std::string(name)+"_amax") || file.find(std::string(name)+"_outer_scale_denominator"))
    return failure("MXFP8 projection has NVFP4 companions",ErrorCode::validation);
  return view;
}
Status NativeExpertView::decode_row(uint64_t expert,uint64_t row,std::span<float> output) const {
  if (expert>=experts_ || row>=rows_ || output.size()!=columns_)
    return failure("native expert row outside bounds",ErrorCode::validation);
  const size_t index=size_t(expert*rows_+row);
  const size_t weight_width=size_t(columns_/(nvfp4_?2u:1u));
  const size_t scale_width=size_t(columns_/(nvfp4_?16u:32u));
  const auto weights=weight_->bytes.subspan(index*weight_width,weight_width);
  const auto scales=scale_->bytes.subspan(index*scale_width,scale_width);
  if (!nvfp4_) return native_mxfp8_row(weights,scales,output);
  // FP32 sidecars can be unaligned in SafeTensors; preserve the reference order
  // (E2M1 * E4M3) * (amax / denominator), rather than narrowing the outer scale.
  float amax,denominator;
  std::memcpy(&amax,amax_->bytes.data()+expert*4,4);
  std::memcpy(&denominator,denominator_->bytes.data(),4);
  return native_nvfp4_row(weights,scales,amax,denominator,output);
}
}
