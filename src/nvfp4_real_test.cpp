#include "nvfp4_real_data.hpp"
#include "gguf.hpp"
#include "native_expert.hpp"
#include "test_support.hpp"
#include <algorithm>
#include <array>
#include <cmath>
#include <filesystem>

namespace {
using namespace zero;
const GgufTensor& tensor(const GgufFile& file,std::string_view name,GgufType type) {
  const auto& tensors=file.tensors();
  const auto found=std::ranges::find(tensors,name,&GgufTensor::name);
  test_require(found!=tensors.end() && found->type==type,"missing real NVFP4 fixture tensor");
  return *found;
}
void real_row(const std::string& path) {
  auto file=test_value(GgufFile::open(path));
  auto native=test_value(SafeTensorsFile::open(
      (std::filesystem::path(path).parent_path()/"expert-rows.safetensors").string()));
  const auto view=test_value(NativeExpertView::create(native,"model.llm.layers.0.mlp.experts.w13_weight"));
  constexpr size_t width=2304;
  test_require(view.columns()==width,"unexpected real row width");
  std::array<float,width> expected{};test_ok(view.decode_row(0,0,expected));
  const auto& weights=tensor(file,"blk.0.ffn_gate_up_exps.weight",GgufType::NVFP4);
  const auto& scale=tensor(file,"blk.0.ffn_gate_up_exps.scale",GgufType::F32);
  test_require(weights.shape==std::vector<uint64_t>{width,1,1} && weights.byte_size==width/64*sizeof(BlockNVFP4),
      "real GGUF fixture row shape changed");
  float outer=0;
  test_ok(file.read_into(scale.byte_offset,{reinterpret_cast<uint8_t*>(&outer),sizeof(outer)}));
  test_require(std::isfinite(outer) && outer>0,"invalid captured outer scale");
  // The independent native checkpoint reader supplies the expected weights.
  // Basis dots exercise every real GGUF scale and nibble position through the
  // benchmark's production CPU function, without a test-local GGUF decoder.
  for(size_t block_index=0;block_index<width/64;++block_index) {
    BlockNVFP4 block{};
    test_ok(file.read_into(weights.byte_offset+block_index*sizeof(block),
        {reinterpret_cast<uint8_t*>(&block),sizeof(block)}));
    for(size_t lane=0;lane<64;++lane) {
      std::array<float,64> basis{};basis[lane]=1;
      const float actual=real_nvfp4_block_dot(block,basis)*outer;
      test_require(actual==expected[block_index*64+lane],
          "real GGUF benchmark block dot disagrees with native checkpoint coefficient");
    }
  }
}
void finite_scale_and_split_lanes() {
  for(uint32_t encoded=0;encoded<256;++encoded) {
    const uint32_t exponent=(encoded>>3u)&15u,mantissa=encoded&7u;
    const float expected=encoded==127u?0.0f:exponent==0u?std::ldexp(float(mantissa),-9):
        std::ldexp(1.0f+float(mantissa)/8.0f,int(exponent)-7);
    test_require(nvfp4_scale(uint8_t(encoded))==expected,"CPU NVFP4 256-code scale contract mismatch");
  }
  test_require(nvfp4_scale(255u)==480.0f,"0xff is a finite 480 scale");
  BlockNVFP4 block{{0x7e,0x08,0x38,0x00},{}};
  block.qs[0]=0x91;block.qs[8]=0x32;block.qs[16]=0xb5;
  const std::array<size_t,8> lanes{0,1,8,16,24,32,40,48};
  const std::array<float,8> values{224,0,-224,0.015625f,0.0234375f,3,-1.5f,0};
  for(size_t i=0;i<lanes.size();++i) {
    std::array<float,64> basis{};basis[lanes[i]]=1;
    test_require(real_nvfp4_block_dot(block,basis)==values[i],
        "finite UE4M3 scale or split nibble lanes decoded as synthetic E8M0/adjacent pairs");
  }
}
void asymmetric_router() {
  // GGUF dimension zero is the contiguous hidden dimension: two distinct rows.
  const std::array<float,6> raw{1,2,4,8,16,32};
  const auto router=test_value(real_nvfp4_router(raw,3,2));
  test_require(std::ranges::equal(router,raw),"real GGUF router rows were transposed");
  test_require(!real_nvfp4_router(std::span(raw).first(5),3,2),"short router tensor accepted");
  test_require(!real_nvfp4_router({},0,2) && !real_nvfp4_router({},3,0),"empty router dimensions accepted");
  test_require(!real_nvfp4_router(raw,UINT32_MAX,UINT32_MAX),"impossible router shape accepted");
}
}
int main(int argc,char** argv) {
  zero::test_require(argc<=3,"usage: nvfp4_real_layout [gguf-expert-rows.fixture [row|scales|router]]");
  const std::string_view selected=argc==3?argv[2]:"all";
  zero::test_require(selected=="all" || selected=="row" || selected=="scales" || selected=="router",
      "unknown real NVFP4 test mode");
  if(selected=="all" || selected=="scales")finite_scale_and_split_lanes();
  if(selected=="all" || selected=="router")asymmetric_router();
  if(selected=="all" || selected=="row")real_row(argc>=2?argv[1]:"evidence/native/gguf-expert-rows.fixture");
}
