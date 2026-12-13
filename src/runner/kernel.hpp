#pragma once
#include "core/startup_trace.hpp"
#include "ze/module.hpp"

#include <string>

namespace zero {
// One kernel with the module that owns it.
struct Qwen4ZeKernel {
  ZeModule module;
  ZeKernel kernel;
  [[nodiscard]] static Result<Qwen4ZeKernel> load(ZeContext& context, const std::string& directory,
                                                  const char* name) {
    StartupScope loading("Load kernel modules");
    loading.add({.kernels=1});
    ZERO_ASSIGN(module,ZeModule::load(context,directory+"/"+name+".bin"));
    ZERO_ASSIGN(kernel,module.kernel(name));
    return Qwen4ZeKernel{std::move(module),std::move(kernel)};
  }
};
}
