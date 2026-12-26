#pragma once
#include "core/startup_trace.hpp"
#include "ze/module.hpp"

#include <span>
#include <string>
#include <vector>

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
// The kernels of a layer that indexes them by an enum: `names` in the enum's order.
[[nodiscard]] inline Result<std::vector<Qwen4ZeKernel>> qwen4_load_kernels(ZeContext& context,
    const std::string& directory, std::span<const char* const> names) {
  std::vector<Qwen4ZeKernel> kernels;
  kernels.reserve(names.size());
  for (const char* name:names) {
    ZERO_ASSIGN(loaded,Qwen4ZeKernel::load(context,directory,name));
    kernels.push_back(std::move(loaded));
  }
  return kernels;
}
}
