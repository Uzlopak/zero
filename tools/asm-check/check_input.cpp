#include "check_input.hpp"
#include <algorithm>
#include <filesystem>
#include <fstream>
#include <iterator>

namespace zero {
namespace {
bool kernel_file(std::string_view name) { return name.starts_with(".text.") && name.ends_with(".asm") && name.size()>10; }

Result<std::string> read(const std::filesystem::path& path) {
  std::error_code error;
  if (!std::filesystem::is_regular_file(path,error)) return failure(path.string()+": cannot be read",ErrorCode::io);
  std::ifstream file(path,std::ios::binary);
  std::string text{std::istreambuf_iterator<char>(file),{}};
  if (!file || text.empty()) return failure(path.string()+": cannot be read",ErrorCode::io);
  return text;
}
}

Result<std::vector<std::string>> asm_paths(const std::string& path) {
  std::error_code error;
  if (!std::filesystem::is_directory(path,error)) {
    if (!std::filesystem::exists(path,error)) return failure(path+": no such file or folder",ErrorCode::io);
    return std::vector<std::string>{path};
  }
  std::vector<std::string> found;
  for (std::filesystem::recursive_directory_iterator at(path,error), end;!error && at!=end;at.increment(error))
    if (kernel_file(at->path().filename().string())) found.push_back(at->path().string());
  if (error) return failure(path+": "+error.message(),ErrorCode::io);
  if (found.empty()) return failure(path+": no .text.<name>.asm in the folder or below it");
  std::ranges::sort(found);
  return found;
}

Result<AsmKernel> load_kernel(const std::string& path) {
  const std::filesystem::path file(path);
  const std::string name=file.filename().string();
  if (!kernel_file(name)) return failure(path+": not a kernel file named .text.<name>.asm");
  ZERO_ASSIGN(text,read(file));
  ZERO_ASSIGN(yaml,read(file.parent_path()/".ze_info"));
  auto info=parse_ze_info(yaml,std::string_view(name).substr(6,name.size()-10));
  if (!info) return failure(path+": "+info.error().message);
  return AsmKernel{std::move(text),*info};
}
}
