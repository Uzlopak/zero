#include "qwen4_cli.hpp"
#include "qwen4_engram.hpp"

#include <iostream>
#include <string>

namespace zero {
namespace {
std::string value(int argc, const char* const* argv, std::string_view flag) {
  for (int i=1;i+1<argc;++i)
    if (std::string_view(argv[i])==flag) return argv[i+1];
  return {};
}
[[nodiscard]] Status check(int argc, const char* const* argv) {
  const auto engram=value(argc,argv,"--ple");
  if (engram.empty()) return failure("Qwen4 needs the engram table: --ple FILE");
  ZERO_ASSIGN(file,GgufFile::open(value(argc,argv,"--model")));
  ZERO_ASSIGN(config,Qwen4Config::create(file));
  ZERO_CHECK(qwen4_check_tensors(file,config));
  ZERO_ASSIGN(table,Qwen4Engram::open(engram,config));
  std::cerr<<"Qwen4: "<<config.layers<<" layers; engram "<<table.rows()<<" rows\n";
  return failure("Qwen4 inference is not implemented yet",ErrorCode::unsupported);
}
}

bool is_qwen4_command(int argc, const char* const* argv) {
  const auto file=GgufFile::open(value(argc,argv,"--model"));
  if (!file) return false;
  const auto found=file->metadata().find("general.architecture");
  return found!=file->metadata().end() && found->second.text=="qwen4exp";
}

int run_qwen4_cli(int argc, char** argv) {
  const auto status=check(argc,argv);
  if (status) return 0;
  std::cerr<<"zero: "<<status.error().message<<'\n';
  return 1;
}
}
