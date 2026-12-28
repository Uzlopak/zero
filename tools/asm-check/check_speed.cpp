#include "check_speed.hpp"
#include <algorithm>
#include <array>
#include <format>

namespace zero {
namespace {
// Short kernels gain nothing that can be timed; three in five is what no hand-tightened kernel reaches.
constexpr size_t kLong=200, kShare=60;

bool arithmetic(const AsmInstruction& in) {
  constexpr std::array<std::string_view,10> kOther{"send","sendc","sync","nop","jmpi","goto","join","while","break","cont"};
  return in.lanes && !std::ranges::contains(kOther,in.base);
}
}

Result<std::vector<Finding>> check_fusion(const AsmProgram& program, const AsmInfo& info) {
  std::vector<Finding> findings;
  if (info.eufusion_off && !program.code.empty())
    findings.push_back({program.code.front().line,"fusion",AsmLevel::speed,
        "EU fusion is off (.ze_info), about half the arithmetic rate; on needs every jump equal in a pair",0,{}});
  return findings;
}

Result<std::vector<Finding>> check_serial(const AsmProgram& program, const AsmInfo&) {
  size_t all=0, waiting=0, first=0;
  for (const auto& in:program.code) {
    if (!arithmetic(in)) continue;
    ++all;
    if (in.wait.unit!='A' || in.wait.distance!=1) continue;
    if (!waiting++) first=in.line;
  }
  std::vector<Finding> findings;
  if (all>=kLong && waiting*100>=all*kShare)
    findings.push_back({first,"serial",AsmLevel::speed,
        std::format("{} of {} instructions wait for all earlier work ({{A@1}})",waiting,all),0,{}});
  return findings;
}
}
