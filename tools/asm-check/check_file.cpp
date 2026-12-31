#include "check_file.hpp"
#include "check_ahead.hpp"
#include "check_baling.hpp"
#include "check_banks.hpp"
#include "check_barrier.hpp"
#include "check_bytes.hpp"
#include "check_carry.hpp"
#include "check_chain.hpp"
#include "check_code.hpp"
#include "check_cold.hpp"
#include "check_flags.hpp"
#include "check_contention.hpp"
#include "check_fill.hpp"
#include "check_forms.hpp"
#include "check_hoist.hpp"
#include "check_hints.hpp"
#include "check_kernel.hpp"
#include "check_latency.hpp"
#include "check_lines.hpp"
#include "check_loops.hpp"
#include "check_memory.hpp"
#include "check_merge.hpp"
#include "check_pairs.hpp"
#include "check_pitch.hpp"
#include "check_pointer.hpp"
#include "check_race.hpp"
#include "check_shared.hpp"
#include "check_shuffle.hpp"
#include "check_speed.hpp"
#include "check_tokens.hpp"
#include "check_add3.hpp"
#include "check_dead.hpp"
#include "check_entry.hpp"
#include "check_twice.hpp"
#include "check_unset.hpp"
#include "check_waits.hpp"
#include "check_widen.hpp"
#include "check_stall.hpp"
#include <algorithm>
#include <array>

namespace zero {
namespace {
struct Rule {
  std::string_view name;
  Result<std::vector<Finding>> (*check)(const AsmProgram&, const AsmInfo&);
};
constexpr std::array<Rule,57> kRules{{{"forms",check_forms},{"entry",check_entry},{"waits",check_waits},{"flags",check_flags},{"pointer",check_pointer},
    {"carry",check_carry},{"tokens",check_tokens},{"pairs",check_pairs},{"bytes",check_bytes},
    {"unset",check_unset},{"banks",check_banks},
    {"latency",check_latency},{"ahead",check_ahead},{"fusion",check_fusion},{"serial",check_serial},
    {"jumps",check_jumps},{"bfn",check_bfn},{"math",check_math},{"indirect",check_indirect},
    {"lanes",check_lanes},{"slmbank",check_slm_banks},{"atomics",check_atomics},{"merge",check_merge},
    {"reload",check_reload},{"registers",check_registers},{"spills",check_spills},{"slots",check_slots},
    {"prefetch",check_prefetch},{"shared",check_shared},{"widen",check_widen},{"unroll",check_unroll},
    {"barrier",check_barriers},{"edges",check_edges},{"diverge",check_diverge},{"stride",check_stride},
    {"cache",check_cache},{"exactmath",check_exact_math},{"matrix",check_matrix},{"fence",check_fences},{"skip",check_skip},{"pitch",check_pitch},{"passes",check_passes},{"fill",check_fill},{"tiny",check_tiny},{"baling",check_baling},{"hoist",check_hoist},{"twice",check_twice},{"dead",check_dead},{"add3",check_add3},{"chain",check_chain},{"stall",check_stall},{"race",check_race},{"contention",check_contention},{"lines",check_lines},{"align",check_align},{"cold",check_cold},{"shuffle",check_shuffle}}};
}

bool asm_rule(std::string_view name) { return std::ranges::contains(kRules,name,&Rule::name); }

Result<std::vector<Finding>> check_asm(const AsmProgram& program, const AsmInfo& info, const Selection& selection) {
  std::vector<Finding> findings;
  std::vector<std::string_view> ran;
  for (const auto& rule:kRules) {
    const bool named=std::ranges::contains(selection.only,rule.name);
    if (!selection.only.empty() && !named) continue;
    ZERO_ASSIGN(found,rule.check(program,info));
    ran.push_back(rule.name);
    std::ranges::move(found,std::back_inserter(findings));
  }
  std::vector<Finding> stale;
  for (const auto& mark:program.marks) {
    if (asm_rule(mark.rule) && !std::ranges::contains(ran,mark.rule)) continue;
    // A mark stands on the line of the finding or on the other line it names, so that one reason at a `send` covers
    // every line that touches its registers.
    bool met=false;
    for (auto& f:findings)
      if ((f.line==mark.line || (f.other && f.other==mark.line)) && f.rule==mark.rule) {
        met=true;
        if (f.level!=AsmLevel::error) f.marked=mark.reason;
      }
    if (!met) stale.push_back({mark.line,"mark",AsmLevel::error,"check-ok("+std::string(mark.rule)+") marks no finding",0,{}});
  }
  std::ranges::move(stale,std::back_inserter(findings));
  std::ranges::stable_sort(findings,{},&Finding::line);
  return findings;
}
}
