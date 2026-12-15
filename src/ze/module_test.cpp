// Loading native modules and taking their kernels. Needs the GPU; argv[1] is shaders/common/add, assembled.
#include "ze/module.hpp"
#include "core/test_support.hpp"

#include <filesystem>
#include <fstream>
#include <utility>

int main(int argc, char** argv) {
  using namespace zero;
  test_require(argc==2,"usage: ze_module_test add.bin");
  auto ctx=test_value(ZeContext::create());
  const auto directory=std::filesystem::temp_directory_path()/"zero_module_test";
  std::filesystem::create_directories(directory);
  const auto written=[&](const char* name, std::string_view bytes) {
    const auto path=(directory/name).string();
    std::ofstream file(path,std::ios::binary|std::ios::trunc);
    file.write(bytes.data(),std::streamsize(bytes.size()));
    test_require(bool(file),"cannot write "+path);
    return path;
  };
  const auto refused=[&](const std::string& path, std::string_view says) {
    const auto module=ZeModule::load(*ctx,path);
    test_require(!module,"loaded "+path);
    test_require(module.error().message.find(says)!=std::string::npos,"wrong error: "+module.error().message);
    test_require(module.error().message.find('\0')==std::string::npos,"an error message holds a NUL byte");
  };
  refused("/nonexistent/module.bin","cannot open module");
  refused(directory.string(),"cannot read module");
  refused(written("empty.bin",""),"module is empty");
  refused(written("garbage.bin","this is not a zebin"),"zeModuleCreate");
  std::filesystem::remove_all(directory);

  auto module=test_value(ZeModule::load(*ctx,argv[1]));
  const auto unknown=module.kernel("no_such_kernel");
  test_require(!unknown && unknown.error().code==ErrorCode::invalid_argument,"an unknown kernel was found");
  auto add=test_value(module.kernel("add"));
  test_require(add.handle() && add.info().name=="add" && add.info().argument_count==3,"kernel metadata is wrong");
  test_require(add.info().spill_bytes==0 && add.info().required_subgroup_size==8,"add spills or is not SIMD8");
  test_require(add.info().registers==128,"add .ze_info register count");

  // Moves hand the handle and the metadata over.
  ZeKernel kernel;
  test_require(!kernel.handle(),"a default kernel has a handle");
  kernel=std::move(add);
  test_require(kernel.handle() && kernel.info().name=="add" && !add.handle(),"moving a kernel lost it");
  ZeModule moved=std::move(module);
  test_require(bool(moved.kernel("add")),"a moved module lost its kernels");
  test_require(!module.kernel("add"),"a moved-from module still has kernels");
  return 0;
}
