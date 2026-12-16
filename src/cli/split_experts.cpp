#include "cli/split_experts.hpp"
#include "core/experts.hpp"
#include "model/tensors.hpp"
#include "runner/expert_file.hpp"

#include <iostream>

namespace zero {
Result<int> run_split_experts(int argc,char** argv) {
  constexpr auto usage="usage: zero split-experts -m FILE [--verify] [--expert-cache-unpacked-path DIR] [--expert-cache-read-threads N]";
  std::string model,directory;
  bool verify=false,threads_set=false;
  uint32_t threads=default_expert_cache_read_threads;
  for (int i=2;i<argc;++i) {
    const std::string_view flag=argv[i];
    if (flag=="--help" || flag=="-h") {
      std::cout<<usage<<"\nPack routed experts in MODEL.experts/ beside the GGUF, or check an existing file with --verify.\n";
      return 0;
    }
    if (flag=="--verify" && !verify) verify=true;
    else if (flag=="--model" && model.empty() && i+1<argc) model=argv[++i];
    else if (flag=="--expert-cache-unpacked-path" && directory.empty() && i+1<argc && *argv[i+1]) directory=argv[++i];
    else if (flag=="--expert-cache-read-threads" && !threads_set && i+1<argc) {
      ZERO_ASSIGN(n,parse_number<uint32_t>(argv[++i],flag));
      ZERO_CHECK(check_expert_read_threads(n));
      threads=n;
      threads_set=true;
    } else return failure(usage);
  }
  if (model.empty()) return failure(usage);
  ZERO_ASSIGN(file,GgufFile::open(model));
  ZERO_ASSIGN(c,Qwen4Config::create(file));
  ZERO_CHECK(qwen4_check_tensors(file,c));
  if (directory.empty()) directory=default_expert_directory(model);
  const auto path=expert_file_path(model,directory);
  if (verify) {
    std::cerr<<"Verifying "<<uint64_t(c.layers)*c.experts<<" experts in "<<path<<'\n';
    ZERO_CHECK(verify_experts(file,c,path,threads));
    std::cerr<<"Verified "<<path<<'\n';
  } else {
    ZERO_CHECK(open_expert_directory(file,c,model,directory,threads,std::cerr));
  }
  return 0;
}
}
