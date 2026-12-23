#include "ze/module.hpp"
#include "core/file_read.hpp"
#include "ze/zebin_info.hpp"
#include <fstream>

namespace zero {
Result<ZeModule> ZeModule::load(ZeContext& ctx, const std::string& path) {
  std::ifstream file(path,std::ios::binary);
  if (!file) return failure("cannot open module "+path,ErrorCode::io);
  // read_text, not istreambuf_iterator: a failed read (of a directory) there ends the process.
  ZERO_ASSIGN(binary,read_text(file,"module "+path));
  if (binary.empty()) return failure("module is empty: "+path,ErrorCode::io);
  ze_module_desc_t description{ZE_STRUCTURE_TYPE_MODULE_DESC};
  description.format=ZE_MODULE_FORMAT_NATIVE;
  description.inputSize=binary.size();
  description.pInputModule=reinterpret_cast<const uint8_t*>(binary.data());
  ZeModule module;
  ze_module_build_log_handle_t log{};
  const ze_result_t result=zeModuleCreate(ctx.context(),ctx.device(),&description,&module.handle_,&log);
  if (result!=ZE_RESULT_SUCCESS) {
    std::string text;
    size_t bytes=0;
    if (log && zeModuleBuildLogGetString(log,&bytes,nullptr)==ZE_RESULT_SUCCESS && bytes) {
      text.resize(bytes);
      if (zeModuleBuildLogGetString(log,&bytes,text.data())!=ZE_RESULT_SUCCESS) text.clear();
      while (!text.empty() && (text.back()=='\0' || text.back()=='\n')) text.pop_back();  // the log ends in a NUL
    }
    if (log) zeModuleBuildLogDestroy(log);
    auto error=ze_check(result,"zeModuleCreate("+path+")");
    error.error().message+=text.empty() ? "" : ": "+text;
    return std::unexpected(std::move(error.error()));
  }
  if (log) zeModuleBuildLogDestroy(log);
  module.binary_=std::move(binary);
  return module;
}

ZeModule::~ZeModule() {
  if (handle_) ze_release(zeModuleDestroy,handle_);
}

Result<ZeKernel> ZeModule::kernel(std::string_view name) const {
  if (!handle_) return failure("module was moved from");
  const std::string text(name);
  ze_kernel_desc_t description{ZE_STRUCTURE_TYPE_KERNEL_DESC};
  description.pKernelName=text.c_str();
  ZeKernel kernel;
  const ze_result_t created=zeKernelCreate(handle_,&description,&kernel.handle_);
  if (created==ZE_RESULT_ERROR_INVALID_KERNEL_NAME) return failure("module has no kernel "+text);
  ZERO_CHECK(ze_check(created,"zeKernelCreate("+text+")"));
  ze_kernel_properties_t properties{ZE_STRUCTURE_TYPE_KERNEL_PROPERTIES};
  ZERO_CHECK(ze_check(zeKernelGetProperties(kernel.handle_,&properties),"zeKernelGetProperties"));
  kernel.info_={text,properties.numKernelArgs,properties.spillMemSize,uint32_t(properties.privateMemSize),
                properties.requiredSubgroupSize,
                properties.requiredSubgroupSize ? properties.requiredSubgroupSize : properties.maxSubgroupSize,
                properties.localMemSize,zebin_grf_count(binary_,text)};
  return kernel;
}
}

namespace zero {
ZeKernel::~ZeKernel() {
  if (handle_) ze_release(zeKernelDestroy,handle_);
}
}
