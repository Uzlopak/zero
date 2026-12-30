#include "core/test_support.hpp"
#include "check_input.hpp"
#include <filesystem>
#include <fstream>
using namespace zero;

namespace {
void write(const std::filesystem::path& path, std::string_view text) {
  std::ofstream file(path,std::ios::binary);
  file<<text;
  test_require(bool(file),"writing a fixture");
}
const std::string yaml="kernels:\n  - name:            k\n    execution_env:\n      simd_size:       8\n"
    "  - name:            other\n    execution_env:\n      simd_size:       16\n";
}

int main(int argc, char** argv) {
  test_require(argc==2,"usage: check_input_test WORK_DIR");
  const std::filesystem::path work=argv[1], dir=work/"kernel";
  std::error_code error;
  std::filesystem::remove_all(work,error);
  std::filesystem::create_directories(dir,error);
  test_require(!error,"a work folder");
  write(dir/".text.k.asm","nop\n");
  write(dir/".text.other.asm","illegal\n");
  write(dir/"notes.asm","x\n");
  write(dir/".ze_info",yaml);
  const auto folder=test_value(asm_paths(dir.string()));
  test_require(folder.size()==2 && folder[0]==(dir/".text.k.asm").string(),"a folder gives its kernel files, sorted");
  test_require(test_value(asm_paths(folder[1])).size()==1,"a file gives itself");
  const auto k=test_value(load_kernel(folder[0])), other=test_value(load_kernel(folder[1]));
  test_require(k.text=="nop\n" && k.info.simd==8 && other.info.simd==16,"the text and its own entry of .ze_info");
  test_require(!load_kernel((dir/"notes.asm").string()),"a file that is no kernel");
  test_require(!load_kernel((dir/".text.missing.asm").string()),"a file that is not there");
  std::filesystem::remove(dir/".ze_info",error);
  test_require(!load_kernel(folder[0]),"no .ze_info beside it");
  test_require(!asm_paths((work/"none").string()),"a path that is not there");
  std::filesystem::create_directories(work/"empty",error);
  test_require(!asm_paths((work/"empty").string()),"a folder without a kernel file");

  const std::filesystem::path tree=work/"tree";
  std::filesystem::create_directories(tree/"b"/"deep",error);
  std::filesystem::create_directories(tree/"a",error);
  write(tree/"b"/"deep"/".text.j.asm","nop\n");
  write(tree/"a"/".text.k.asm","nop\n");
  write(tree/"a"/"notes.asm","x\n");
  const auto below=test_value(asm_paths(tree.string()));
  test_require(below.size()==2 && below[0]==(tree/"a"/".text.k.asm").string() && below[1]==(tree/"b"/"deep"/".text.j.asm").string(),
      "every kernel file below the folder, sorted");
  return 0;
}
