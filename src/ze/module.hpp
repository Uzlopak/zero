#pragma once
#include "ze/context.hpp"
#include <string>
#include <string_view>
#include <utility>

namespace zero {
struct ZeKernelInfo {
  std::string name;
  uint32_t argument_count{};
  uint32_t spill_bytes{};             // scratch the kernel spills registers to
  uint32_t private_bytes{};
  uint32_t required_subgroup_size{};  // 0 when the kernel does not pin one
  uint32_t subgroup_size{};           // the logical one it runs with
  uint32_t local_bytes{};             // shared local memory a workgroup
  uint32_t registers{};               // GRFs a thread; 0 when the binary does not say
};

// One kernel of a module. The module must outlive it.
class ZeKernel {
 public:
  ZeKernel() = default;
  ~ZeKernel();
  ZeKernel(const ZeKernel&) = delete;
  ZeKernel& operator=(const ZeKernel&) = delete;
  ZeKernel(ZeKernel&& other) noexcept { swap(other); }
  ZeKernel& operator=(ZeKernel&& other) noexcept {
    ZeKernel(std::move(other)).swap(*this);
    return *this;
  }
  ze_kernel_handle_t handle() const noexcept { return handle_; }
  const ZeKernelInfo& info() const noexcept { return info_; }

 private:
  friend class ZeModule;
  void swap(ZeKernel& other) noexcept {
    std::swap(handle_,other.handle_);
    std::swap(info_,other.info_);
  }
  ze_kernel_handle_t handle_{};
  ZeKernelInfo info_;
};

// A native Xe binary (the zebin `ocloc asm` writes), loaded as is: no compiler runs.
class ZeModule {
 public:
  [[nodiscard]] static Result<ZeModule> load(ZeContext&, const std::string& path);
  ~ZeModule();
  ZeModule(const ZeModule&) = delete;
  ZeModule& operator=(const ZeModule&) = delete;
  ZeModule(ZeModule&& other) noexcept { swap(other); }
  ZeModule& operator=(ZeModule&& other) noexcept {
    ZeModule(std::move(other)).swap(*this);
    return *this;
  }
  [[nodiscard]] Result<ZeKernel> kernel(std::string_view name) const;

 private:
  ZeModule() = default;
  void swap(ZeModule& other) noexcept { std::swap(handle_,other.handle_); binary_.swap(other.binary_); }
  ze_module_handle_t handle_{};
  std::string binary_;  // for what only the binary says of a kernel
};
}
