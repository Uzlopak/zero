#include "cli/fit.hpp"
#include "cli/expert_options.hpp"
#include "cli/preset.hpp"
#include "core/memory.hpp"
#include "runner/fit.hpp"
#include "ze/conditional.hpp"

#include <algorithm>
#include <format>
#include <iostream>

namespace zero {
namespace {
constexpr uint64_t mib=1u<<20;
}

std::string shell_quote(std::string_view text) {
  if (!text.empty() && text.find_first_not_of("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_./,:+-")==text.npos)
    return std::string(text);
  std::string quoted="'";
  for (const auto c:text) {
    if (c=='\'') quoted+="'\\''";
    else quoted+=c;
  }
  return quoted+"'";
}

namespace {

[[nodiscard]] Status check_stream_driver() {
  ZERO_ASSIGN(context,ZeContext::create(false));
  ZERO_CHECK(ZeConditional::create(*context));
  return {};
}
}

std::string fit_command(std::span<const char* const> args,const CliOptions& o) {
  std::string line=args.empty()?"zero":shell_quote(args.front());
  // Preserve a value that looks like a fit flag, e.g. --alias --fit.
  for (size_t i=1;i<args.size();++i) {
    const std::string_view flag=args[i];
    if (flag=="--fit" || flag=="--fit-dry-run") continue;
    if (flag=="--fit-target" || expert_cache_flag(flag)=="--expert-cache-max-slots" ||
        flag=="--expert-cache-memory-reserve-mib") { ++i; continue; }
    line+=" "+shell_quote(flag);
    if ((i==1 && flag=="serve") || cli_toggle(flag) || i+1>=args.size()) continue;
    ++i;
    if (flag=="--api-key") line+=" \"${ZERO_API_KEY}\"";
    else if (flag=="--prompt" || flag=="-p") line+=" \"${ZERO_PROMPT}\"";
    else line+=" "+shell_quote(args[i]);
  }
  line+=" --expert-cache-max-slots "+std::to_string(o.max_expert_cache);
  if (o.max_expert_cache || o.explicit_reserve_mib)
    line+=" --expert-cache-memory-reserve-mib "+std::to_string(o.expert_cache_memory_reserve_mib);
  return line;
}

Result<bool> apply_memory_fit(CliOptions& o,uint32_t parallel,std::span<const char* const> argv) {
  if (!o.fit) return false;
  ZERO_ASSIGN(sizes,estimate_fit(o,parallel));
  ZERO_ASSIGN(memory,memory_budget());
  const uint64_t reserve=uint64_t(o.fit_target_mib)*mib;
  FitRequest request{.available=memory.available(),.reserve=reserve,.parallel=parallel,
                     .require_stream=!o.expert_cache_unpacked_path.empty()};
  if (o.expert_slots_explicit) request.slots=o.max_expert_cache;
  auto& report=o.fit_dry_run?std::cout:std::cerr;
  const auto size=[](uint64_t bytes){return std::format("{:.1f}",double(bytes)/mib);};
  report<<"Memory fit (MiB), "<<o.context<<" tokens per sequence, "<<parallel<<" sequence(s)\n"
        <<"  Host available "<<size(memory.host)<<", cgroup remaining "
        <<(memory.cgroup?size(*memory.cgroup):"unlimited or unavailable")<<", usable "<<size(request.available)
        <<", requested reserve "<<size(reserve)<<"\n"
        <<"  Shared weights "<<size(sizes.weights)<<", resident experts "<<size(sizes.experts)<<"\n"
        <<"  Sequence state at startup "<<size(sizes.state_start)<<", at full context "<<size(sizes.state_full)<<"\n"
        <<"  Prefill "<<size(sizes.prefill)<<", other workspaces "<<size(sizes.workspace)
        <<", draft buffers "<<size(sizes.draft)<<", temporary loading "<<size(sizes.loading)<<"\n"
        <<"  Checkpoint budget "<<size(sizes.checkpoints)<<", joint graphs "<<size(sizes.joint)<<"\n";
  ZERO_ASSIGN(plan,fit_memory(sizes,request));
  if (plan.slots) {
    // The runtime has a separate pressure target. Respect a higher explicit
    // target so that cache maintenance can actually retain the proposed size.
    request.reserve=std::max(reserve,uint64_t(o.explicit_reserve_mib.value_or(0))*mib);
    if (request.reserve>reserve) {
      report<<"  Disk-backed expert reserve "<<size(request.reserve)<<"\n";
      ZERO_ASSIGN(revised,fit_memory(sizes,request));
      plan=revised;
    }
    ZERO_CHECK(check_stream_driver());
    o.expert_cache_memory_reserve_mib=o.explicit_reserve_mib.value_or(o.fit_target_mib);
    report<<"  Disk-backed experts, "<<plan.slots<<" slots per layer, "<<size(plan.expert_bytes)
          <<" mapped when full\n  Expert overflow and staging "<<size(sizes.stream_fixed)
          <<", readers "<<size(sizes.reader)<<", temporary packing "<<size(sizes.stream_loading)<<"\n"
          <<"  Unmeasured streaming reserve "<<size(sizes.stream_reserve)<<"\n";
  } else {
    report<<"  All experts resident\n";
    if (sizes.adjacent_prefill) {
      o.expert_cache_memory_reserve_mib=std::max(o.expert_cache_memory_reserve_mib,o.fit_target_mib);
      report<<"  Optional adjacent prefill above the base estimate "<<size(sizes.adjacent_prefill)
            <<" MiB when free memory permits\n";
    }
  }
  o.max_expert_cache=plan.slots;
  if (plan.disk_staging) report<<"  Disk prompt cache staging "<<size(plan.disk_staging)<<"\n";
  report<<"  Estimated startup "<<size(plan.startup)<<", peak "<<size(plan.peak)
        <<", remaining at peak "<<size(request.available-plan.peak)<<"\n"
        <<"  Minimum available with reserve and runtime guards "<<size(plan.required)<<"\n"
        <<"  Reproduce with "<<fit_command(argv,o)<<"\n";
  return o.fit_dry_run;
}
}
