#include "check_banks.hpp"
#include "check_file.hpp"
#include "check_input.hpp"
#include "check_term.hpp"
#include <algorithm>
#include <format>
#include <iostream>
#include <tuple>

// asm-check [--only RULE,...] [--report] [--view] PATH...   One line for each finding that nobody has marked, or with
// --view the findings in a terminal viewer. Exit status 0 when no finding is of level error (warnings and speed findings
// are only printed), 1 when one is, 2 when a file cannot be read or understood.
namespace zero {
namespace {
constexpr std::string_view kUsage="usage: asm-check [--only RULE,...] [--report] [--view] PATH...\n"
    "  PATH      a kernel folder or a .text.<name>.asm with its .ze_info beside it\n"
    "  RULE      forms waits pointer carry tokens pairs bytes unset banks\n"
    "  --report  also the findings of level report\n"
    "  --view    show the findings in the file; needs a terminal\n";

struct Options { Selection selection; std::vector<std::string> paths; bool view=false; };

Result<Options> options_of(int argc, char** argv) {
  Options options;
  for (int i=1;i<argc;++i) {
    const std::string_view word=argv[i];
    if (word=="--report") options.selection.report=true;
    else if (word=="--view") options.view=true;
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
  if (options.paths.empty()) return failure("no PATH");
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

// What one file loses to register banks, for the summary that ends a report.
struct Banks { std::string path; BankReport report; };

void print_banks(std::vector<Banks>& files) {
  std::ranges::stable_sort(files,std::greater{},[](const Banks& f) { return std::tuple(f.report.lost_in_loops,f.report.lost_outside); });
  for (const auto& [path,report]:files)
    std::cout<<std::format("{}: banks: {} float add/mul/mad, {} collide, {} of one parity; clocks lost: {:.0f} in loops, {:.0f} outside\n",
        path,report.instructions,report.collisions,report.one_parity,report.lost_in_loops/100.0,report.lost_outside/100.0);
}

// Whether a finding fails, over all files.
Result<bool> run(const Options& options) {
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
