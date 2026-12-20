#include <level_zero/ze_api.h>

namespace { unsigned modules=0; }
unsigned vision_module_loads() { return modules; }

extern "C" {
decltype(zeModuleCreate) __real_zeModuleCreate;
ze_result_t ZE_APICALL __wrap_zeModuleCreate(ze_context_handle_t context,ze_device_handle_t device,
    const ze_module_desc_t* desc,ze_module_handle_t* module,ze_module_build_log_handle_t* log) {
  ++modules;
  return __real_zeModuleCreate(context,device,desc,module,log);
}
}
