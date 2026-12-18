#include <mtmd-helper.h>
#include <level_zero/ze_api.h>
#include "core/test_support.hpp"

namespace { unsigned decodes=0,projections=0,modules=0; }
unsigned vision_module_loads() { return modules; }

extern "C" {
decltype(zeModuleCreate) __real_zeModuleCreate;
ze_result_t ZE_APICALL __wrap_zeModuleCreate(ze_context_handle_t context,ze_device_handle_t device,
    const ze_module_desc_t* desc,ze_module_handle_t* module,ze_module_build_log_handle_t* log) {
  ++modules;
  return __real_zeModuleCreate(context,device,desc,module,log);
}
decltype(mtmd_helper_bitmap_init_from_buf) __real_mtmd_helper_bitmap_init_from_buf;
decltype(mtmd_encode_chunk) __real_mtmd_encode_chunk;

mtmd_helper_bitmap_wrapper __wrap_mtmd_helper_bitmap_init_from_buf(
    const mtmd_context* ctx, const unsigned char* data, size_t size,
    bool placeholder, mtmd_helper_init_opt options) {
  ++decodes;
  return __real_mtmd_helper_bitmap_init_from_buf(ctx,data,size,placeholder,options);
}
int32_t __wrap_mtmd_encode_chunk(mtmd_context* ctx,const mtmd_input_chunk* chunk) {
  ++projections;
  return __real_mtmd_encode_chunk(ctx,chunk);
}
}

void check_vision_calls(const char* label,unsigned expected_decodes,unsigned expected_projections) {
  std::cout<<label<<" bitmap_decodes="<<decodes<<" vision_encodes="<<projections<<std::endl;
  zero::test_require(decodes==expected_decodes && projections==expected_projections,label);
  decodes=projections=0;
}
