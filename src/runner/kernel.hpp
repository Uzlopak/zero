#pragma once
#include "core/startup_trace.hpp"
#include "ze/module.hpp"

#include <string>

namespace zero {
// One kernel with the module that owns it.
struct Qwen4ZeKernel {
  ZeModule module;  // before the kernel: members are destroyed in reverse, and the module must outlive it
  ZeKernel kernel;
  [[nodiscard]] static Result<Qwen4ZeKernel> load(ZeContext& context, const std::string& directory,
                                                  const char* name) {
    if (!name || !*name) return failure("a kernel needs a name");
    StartupScope loading("Load kernel modules");
    ZERO_ASSIGN(module,ZeModule::load(context,directory+"/"+name+".bin"));
    ZERO_ASSIGN(kernel,module.kernel(name));
    loading.add({.kernels=1});
    return Qwen4ZeKernel{std::move(module),std::move(kernel)};
  }
};
}
