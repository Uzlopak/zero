#include "spirv_geometry.hpp"
#include "test_support.hpp"
#include <spirv/unified1/spirv.hpp>
#include <vector>

int main() {
  using namespace zero;
  std::vector<uint32_t> code{spv::MagicNumber,0x00010600,0,32,0,
    (5u<<16)|spv::OpEntryPoint,spv::ExecutionModelGLCompute,1,0x6e69616d,0,
    (6u<<16)|spv::OpExecutionModeId,1,spv::ExecutionModeLocalSizeId,10,11,12,
    (4u<<16)|spv::OpDecorate,10,spv::DecorationSpecId,3,
    (4u<<16)|spv::OpSpecConstant,2,10,16,
    (4u<<16)|spv::OpConstant,2,11,2,
    (4u<<16)|spv::OpConstant,2,12,1};
  const std::array spec{std::pair{3u,64u}};
  test_require(test_value(spirv_workgroup_size(code,spec)) == std::array{64u,2u,1u},"unresolved local size IDs");
  code.pop_back(); test_require(!spirv_workgroup_size(code,spec),"truncated instruction accepted");
  std::vector<uint32_t> literal{spv::MagicNumber,0x00010300,0,8,0,
    (5u<<16)|spv::OpEntryPoint,spv::ExecutionModelGLCompute,1,0x6e69616d,0,
    (6u<<16)|spv::OpExecutionMode,1,spv::ExecutionModeLocalSize,128,1,1};
  test_require(test_value(spirv_workgroup_size(literal,{})) == std::array{128u,1u,1u},"literal local size lost");
  literal.resize(10);
  test_require(!test_value(spirv_workgroup_size(literal,{})),"unknown local size fabricated");
  literal.push_back((4u<<16)|spv::OpDecorate); literal.insert(literal.end(),{13,spv::DecorationBuiltIn,spv::BuiltInWorkgroupSize});
  literal.insert(literal.end(),{(6u<<16)|spv::OpSpecConstantComposite,2,13,10,11,12,
    (4u<<16)|spv::OpSpecConstant,2,10,32,(4u<<16)|spv::OpConstant,2,11,1,(4u<<16)|spv::OpConstant,2,12,1,
    (4u<<16)|spv::OpDecorate,10,spv::DecorationSpecId,3});
  test_require(test_value(spirv_workgroup_size(literal,spec)) == std::array{64u,1u,1u},"WorkgroupSize specialization lost");
}
