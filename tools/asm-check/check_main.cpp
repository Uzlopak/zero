#include "check_banks.hpp"
#include "check_file.hpp"
#include "check_input.hpp"
#include "check_map.hpp"
#include "check_renamed.hpp"
#include "check_stall.hpp"
#include "check_term.hpp"
#include <algorithm>
#include <format>
#include <iostream>
#include <tuple>

// asm-check [--only RULE,...] [--view] [PATH...]   One line on stdout for each finding of every level that nobody has
// marked, or with --view the findings in a terminal viewer. Exit status 0 when no finding is of level error (the other
// levels are only printed), 1 when one is, 2 when a file cannot be read or understood.
// --map, --renamed and --order are no rules: they answer what is asked while a kernel is changed by hand.
namespace zero {
namespace {
constexpr std::string_view kUsage="usage: asm-check [--only RULE,...] [--view] [PATH...]\n"
    "       asm-check --map FIRST-LAST PATH\n"
    "       asm-check --renamed BEFORE PATH\n"
    "       asm-check --order LINE PATH\n"
    "  PATH     a .text.<name>.asm with its .ze_info beside it, or a folder: every kernel in it and below it.\n"
    "            Without one: ./shaders\n"
    "  RULE      forms waits pointer carry tokens pairs bytes unset banks\n"
    "  --view    show the findings in the file; needs a terminal\n"
    "  --map     what each register holds on those lines, and which are free\n"
    "  --renamed whether every message and jump in PATH gets the values it gets in BEFORE, however they are computed\n"
    "  --order   the lines of the straight stretch around LINE in the order a stall finding speaks of\n";

struct Options { Selection selection; std::vector<std::string> paths; bool view=false; std::string map, before, order; };

Result<Options> options_of(int argc, char** argv) {
  Options options;
  for (int i=1;i<argc;++i) {
    const std::string_view word=argv[i];
    if (word=="--view") options.view=true;
    else if (word=="--map" && i+1<argc) options.map=argv[++i];
    else if (word=="--renamed" && i+1<argc) options.before=argv[++i];
    else if (word=="--order" && i+1<argc) options.order=argv[++i];
    else if (word=="--only" && i+1<argc) {
      for (std::string_view names=argv[++i];!names.empty();) {
        const size_t comma=std::min(names.find(','),names.size());
        const auto name=names.substr(0,comma);
        names.remove_prefix(std::min(comma+1,names.size()));
        if (!asm_rule(name)) return failure("no rule named "+std::string(name));
        options.selection.only.push_back(name);
      }
    } else if (word.starts_with("-")) return failure("unknown option "+std::string(word));
    else options.paths.emplace_back(word);
  }
  // --map, --renamed and --order take one kernel, which has to be named.
  if (options.paths.empty()) {
    if (!options.map.empty() || !options.before.empty() || !options.order.empty()) return failure("no PATH");
    options.paths.emplace_back("./shaders");
  }
  return options;
}

// One file, its lines and its findings.
Result<ViewFile> check(const std::string& path, const Selection& selection) {
  ZERO_ASSIGN(kernel,load_kernel(path));
  auto program=parse_asm(kernel.text);
  if (!program) return failure(path+": "+program.error().message);
  auto findings=check_asm(*program,kernel.info,selection);
  if (!findings) return failure(path+": "+findings.error().message);
  return ViewFile{path,{program->lines.begin(),program->lines.end()},std::move(*findings)};
}

// The one kernel a path names, parsed. `kernel` holds the text the program points into.
Result<std::string> one_path(const std::string& named) {
  ZERO_ASSIGN(paths,asm_paths(named));
  if (paths.size()!=1) return failure(named+": one kernel expected");
  return paths[0];
}

Result<bool> map_lines(const Options& options) {
  const std::string_view range=options.map;
  const size_t dash=range.find('-');
  if (dash==range.npos) return failure("--map takes FIRST-LAST");
  ZERO_ASSIGN(first,parse_number<uint32_t>(range.substr(0,dash),"first line"));
  ZERO_ASSIGN(last,parse_number<uint32_t>(range.substr(dash+1),"last line"));
  ZERO_ASSIGN(path,one_path(options.paths[0]));
  ZERO_ASSIGN(kernel,load_kernel(path));
  auto program=parse_asm(kernel.text);
  if (!program) return failure(path+": "+program.error().message);
  ZERO_ASSIGN(map,register_map(*program,kernel.info.grf,first,last));
  std::cout<<describe_map(map);
  return false;
}

Result<bool> print_order(const Options& options) {
  ZERO_ASSIGN(line,parse_number<uint32_t>(options.order,"line"));
  ZERO_ASSIGN(path,one_path(options.paths[0]));
  ZERO_ASSIGN(kernel,load_kernel(path));
  auto program=parse_asm(kernel.text);
  if (!program) return failure(path+": "+program.error().message);
  auto order=stall_order(*program,line);
  if (!order) return failure(path+": "+order.error().message);
  std::cout<<std::format("{}: lines {}-{}: {} clocks a thread as written, {} in this order. The sync lines between are "
      "left out and the waits have to be written anew.\n",path,order->first,order->last,order->written,order->moved);
  for (const size_t at:order->lines) std::cout<<std::format("{:6}  {}\n",at,program->lines[at-1]);
  return false;
}

Result<bool> compare_renamed(const Options& options) {
  ZERO_ASSIGN(old_path,one_path(options.before));
  ZERO_ASSIGN(path,one_path(options.paths[0]));
  ZERO_ASSIGN(old_kernel,load_kernel(old_path));
  ZERO_ASSIGN(kernel,load_kernel(path));
  auto before=parse_asm(old_kernel.text);
  if (!before) return failure(old_path+": "+before.error().message);
  auto after=parse_asm(kernel.text);
  if (!after) return failure(path+": "+after.error().message);
  auto report=check_renamed(*before,*after);
  if (!report) return failure(path+": "+report.error().message);
  size_t errors=0;
  for (const auto& f:report->findings) {
    std::cout<<path<<':'<<f.line<<": "<<f.rule<<": "<<asm_level_name(f.level)<<": "<<f.message<<'\n';
    errors+=asm_fails(f);
  }
  std::cout<<std::format("{}: renamed: {} sources of {} messages, jumps and other effects compared with {}, "
      "plain copies {} before and {} now; {} differ. Waits are not compared: run the rules too.\n",path,report->compared,
      report->effects,old_path,report->copies_before,report->copies_after,errors);
  return errors>0;
}

// What one file loses to register banks, for the summary that ends a report.
struct Banks { std::string path; BankReport report; };

void print_banks(std::vector<Banks>& files) {
  std::ranges::stable_sort(files,std::greater{},[](const Banks& f) { return std::tuple(f.report.lost_in_loops,f.report.lost_outside); });
  for (const auto& [path,report]:files)
    std::cout<<std::format("{}: banks: {} float add/mul/mad/sel/csel/cmp, {} collide, {} of one parity; clocks lost: {:.0f} in loops, {:.0f} outside\n",
        path,report.instructions,report.collisions,report.one_parity,report.lost_in_loops/100.0,report.lost_outside/100.0);
}

// Whether a finding fails, over all files.
Result<bool> run(const Options& options) {
  if (!options.map.empty() || !options.before.empty() || !options.order.empty()) {
    if (options.paths.size()!=1) return failure("--map, --renamed and --order take one PATH");
    if (!options.order.empty()) return print_order(options);
    return options.map.empty() ? compare_renamed(options) : map_lines(options);
  }
  bool failed=false;
  std::vector<ViewFile> shown;
  std::vector<Banks> banks;
  for (const auto& named:options.paths) {
    ZERO_ASSIGN(paths,asm_paths(named));
    for (const auto& path:paths) {
      ZERO_ASSIGN(file,check(path,options.selection));
      failed=failed || std::ranges::any_of(file.findings,asm_fails);
      if (options.view) {
        if (!file.findings.empty()) shown.push_back(std::move(file));
        continue;
      }
      for (const auto& f:file.findings)
        if (f.marked.empty()) std::cout<<path<<':'<<f.line<<": "<<f.rule<<": "<<asm_level_name(f.level)<<": "<<f.message<<'\n';
      if (std::ranges::none_of(file.findings,[](const Finding& f) { return f.rule=="banks"; })) continue;
      std::string text;
      for (const auto& line:file.lines) text+=line+'\n';
      ZERO_ASSIGN(program,parse_asm(text));
      ZERO_ASSIGN(report,find_bank_reads(program));
      banks.push_back({path,std::move(report)});
    }
  }
  if (!options.view) { print_banks(banks); return failed; }
  if (shown.empty()) std::cout<<"no findings\n";
  ZERO_CHECK(run_viewer(std::move(shown),[&](const std::string& path) { return check(path,options.selection); }));
  return failed;
}
}
}

int main(int argc, char** argv) {
  const auto options=zero::options_of(argc,argv);
  if (!options) { std::cerr<<options.error().message<<'\n'<<zero::kUsage; return 2; }
  if (options->view && !zero::term_available()) { std::cerr<<"--view needs a terminal\n"; return 2; }
  const auto failed=zero::run(*options);
  if (!failed) { std::cerr<<failed.error().message<<'\n'; return 2; }
  return *failed;
}
