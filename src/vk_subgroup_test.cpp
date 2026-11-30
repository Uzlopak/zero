#include "vk_subgroup.hpp"
#include "test_support.hpp"
#include <array>
#include <iostream>

namespace zero {
bool run_vk_subgroup_tests() {
  const ComputeSubgroupSupport supported{32,8,32,128,VK_SHADER_STAGE_COMPUTE_BIT,
      VK_SHADER_STAGE_COMPUTE_BIT,true,true};
  test_ok(require_kernel_subgroup(supported,16,true));
  auto caps=supported;
  // A default of 32 does not imply that an explicit size 16 is supported.
  caps.min_size=32;
  test_require(!require_kernel_subgroup(caps,16,false),"default width hid unsupported SIMD16");
  caps=supported; caps.default_size=8;
  test_ok(require_kernel_subgroup(caps,16,true));
  caps=supported; caps.max_size=8;
  test_require(!require_kernel_subgroup(caps,16,false),"size above supported range accepted");
  caps=supported; caps.size_control=false;
  test_require(!require_kernel_subgroup(caps,16,false),"disabled size control accepted");
  caps=supported; caps.required_size_stages=VK_SHADER_STAGE_FRAGMENT_BIT;
  test_require(!require_kernel_subgroup(caps,16,false),"compute required-size stage unavailable");
  caps=supported; caps.supported_stages=0;
  test_require(!require_kernel_subgroup(caps,16,false),"compute subgroup operations unavailable");
  caps=supported; caps.full_subgroups=false;
  test_ok(require_kernel_subgroup(caps,16,false));
  test_require(!require_kernel_subgroup(caps,16,true),"disabled full subgroups accepted");
  for (uint32_t width : {0u,8u,12u,32u})
    test_require(!require_kernel_subgroup(supported,width,false),"unported shader width accepted");

  std::array<VkPipelineExecutablePropertiesKHR,2> executables{};
  for (auto& e : executables) e.subgroupSize=16;
  test_ok(require_subgroup_executables(executables,16));
  executables[1].subgroupSize=8;
  test_require(!require_subgroup_executables(executables,16),"mixed executable widths accepted");
  executables[1].subgroupSize=0;
  test_require(!require_subgroup_executables(executables,16),"unknown executable width accepted");
  for (auto& e : executables) e.subgroupSize=8;
  test_require(!require_subgroup_executables(executables,16),"compiled SIMD8 accepted as SIMD16");
  test_require(!require_subgroup_executables({},16),"empty executable query accepted as proof");
  std::cout << "PASS explicit subgroup capability/ABI and executable-width validation\n";
  return true;
}
}
