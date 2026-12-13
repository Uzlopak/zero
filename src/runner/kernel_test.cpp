// Loading one kernel with its module. Needs the GPU; argv[1] is the directory with add.bin.
#include "runner/kernel.hpp"
#include "core/test_support.hpp"

int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc==2,"usage: qwen4_ze_kernel_test KERNEL_DIR");
  auto ctx=test_value(ZeContext::create());
  for (const char* name:{static_cast<const char*>(nullptr),""}) {
    const auto unnamed=Qwen4ZeKernel::load(*ctx,argv[1],name);
    test_require(!unnamed && unnamed.error().code==ErrorCode::invalid_argument,"an unnamed kernel was accepted");
  }
  const auto absent=Qwen4ZeKernel::load(*ctx,argv[1],"no_such_kernel");
  test_require(!absent && absent.error().code==ErrorCode::io,"a missing module must be an I/O error");
  const auto add=test_value(Qwen4ZeKernel::load(*ctx,argv[1],"add"));
  test_require(add.kernel.handle() && add.kernel.info().name=="add","the kernel was not loaded");
  return 0;
}
