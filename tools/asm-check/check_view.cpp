#include "check_view.hpp"
#include <algorithm>
#include <format>

namespace zero {
namespace {
// The head, a rule, two lines of message and the keys surround the source.
constexpr size_t kFrame=5;
size_t body(size_t rows) { return rows>kFrame ? rows-kFrame : 0; }

// At most `cols` characters, tabs as spaces, control characters as '?' so that a file cannot steer the terminal.
std::string shown(std::string_view text, size_t cols) {
  std::string out;
  size_t used=0;
  for (const char c:text) {
    const bool follows=(static_cast<unsigned char>(c)&0xC0)==0x80;
    if (!follows && used==cols) break;
    used+=!follows;
    out+=c=='\t' ? ' ' : (c>=0 && c<32) || c==127 ? '?' : c;
  }
  return out;
}

// The colour of a source line: the worst of its findings, a second line's grey, or nothing.
std::string_view colour(const ViewFile& file, size_t line) {
  const Finding* worst=nullptr;
  bool second=false;
  for (const auto& f:file.findings) {
    second=second || f.other==line;
    if (f.line!=line) continue;
    if (!worst || (!worst->marked.empty() && f.marked.empty()) || (worst->marked.empty()==f.marked.empty() && f.level<worst->level))
      worst=&f;
  }
  if (!worst) return second ? kViewOther : std::string_view{};
  if (!worst->marked.empty()) return kViewMarked;
  if (worst->level==AsmLevel::speed) return kViewSpeed;
  return worst->level==AsmLevel::error ? kViewError : worst->level==AsmLevel::warning ? kViewWarning : kViewReport;
}
}

void view_jump(const ViewFile& file, ViewState& state, size_t rows) {
  if (state.finding>=file.findings.size()) return;
  const size_t at=file.findings[state.finding].line-1, height=body(rows);
  if (at<state.top || at>=state.top+height) state.top=at>height/3 ? at-height/3 : 0;
}

ViewState view_key(std::span<const ViewFile> files, ViewState state, ViewKey key, size_t rows) {
  if (files.empty()) return state;
  state.status.clear();
  if (key==ViewKey::up) { if (state.top) --state.top; return state; }
  if (key==ViewKey::down) { if (state.top+1<files[state.file].lines.size()) ++state.top; return state; }
  const auto to=[&](size_t file, size_t finding) {
    if (file!=state.file) state.top=0;
    state.file=file;
    state.finding=finding;
    view_jump(files[file],state,rows);
  };
  const size_t count=files.size();
  if (key==ViewKey::file) to((state.file+1)%count,0);
  else if (key==ViewKey::next) {
    if (state.finding+1<files[state.file].findings.size()) to(state.file,state.finding+1);
    else to((state.file+1)%count,0);
  } else if (key==ViewKey::previous) {
    if (state.finding) to(state.file,state.finding-1);
    else {
      const size_t before=(state.file+count-1)%count;
      const size_t findings=files[before].findings.size();
      to(before,findings ? findings-1 : 0);
    }
  }
  return state;
}

std::vector<std::string> render_view(std::span<const ViewFile> files, const ViewState& state, size_t rows, size_t cols) {
  std::vector<std::string> screen;
  if (state.file>=files.size()) return screen;
  const auto& file=files[state.file];
  const Finding* current=state.finding<file.findings.size() ? &file.findings[state.finding] : nullptr;
  const std::string count=current ? std::format("finding {} of {}",state.finding+1,file.findings.size()) : "no findings";
  screen.push_back(shown(std::format(" {}  file {} of {}  {}",count,state.file+1,files.size(),file.path),cols));
  for (size_t row=0;row<body(rows);++row) {
    const size_t at=state.top+row;
    if (at>=file.lines.size()) { screen.emplace_back("~"); continue; }
    const auto tint=colour(file,at+1);
    std::string text=shown(std::format("{}{:5}  {}",current && current->line==at+1 ? '>' : ' ',at+1,file.lines[at]),cols);
    if (tint.empty()) { screen.push_back(std::move(text)); continue; }
    // Padded, so that the background runs across the whole row.
    const size_t width=size_t(std::ranges::count_if(text,[](char c) { return (static_cast<unsigned char>(c)&0xC0)!=0x80; }));
    text.append(cols>width ? cols-width : 0,' ');
    screen.push_back(std::string(tint)+text+"\x1b[0m");
  }
  std::string rule;
  for (size_t i=0;i<cols;++i) rule+="\xe2\x94\x80";
  screen.push_back(rule);
  std::string first=state.status, second;
  if (first.empty() && current) {
    first=std::format(" {}  {}: {}",asm_level_name(current->level),current->rule,current->message);
    if (!current->marked.empty()) second=" marked: "+current->marked;
  }
  // A long message runs into the second line.
  if (second.empty()) {
    const auto head=shown(first,cols);
    if (head.size()<first.size()) second=" "+first.substr(head.size());
  }
  screen.push_back(shown(first,cols));
  screen.push_back(shown(second,cols));
  screen.push_back(shown(" n next  p previous  f next file  j/k scroll  e edit  q quit",cols));
  if (screen.size()>rows) screen.resize(rows);
  return screen;
}
}
