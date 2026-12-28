#include "core/test_support.hpp"
#include "check_view.hpp"
#include <string>
using namespace zero;

namespace {
ViewFile file(const std::string& path, size_t lines, std::vector<Finding> findings) {
  ViewFile f{path,{},std::move(findings)};
  for (size_t i=1;i<=lines;++i) f.lines.push_back("line "+std::to_string(i));
  return f;
}
Finding finding(size_t line, AsmLevel level, std::string message, size_t other=0, std::string marked={}) {
  return {line,"forms",level,std::move(message),other,std::move(marked)};
}
bool has(std::string_view row, std::string_view what) { return row.find(what)!=row.npos; }
// The body row that shows source line `n`.
std::string row_of(const std::vector<std::string>& screen, size_t n) {
  for (size_t i=1;i<screen.size();++i)
    if (has(screen[i],"line "+std::to_string(n)+" ") || has(screen[i],"line "+std::to_string(n)+"\x1b")) return screen[i];
  return {};
}
}

int main() {
  std::vector<ViewFile> files{file("a.asm",40,{finding(2,AsmLevel::error,"first"),finding(30,AsmLevel::warning,"second",29),
      finding(31,AsmLevel::report,"third"),finding(32,AsmLevel::warning,"fourth",0,"equal in a pair")}),
      file("b.asm",5,{finding(1,AsmLevel::error,"elsewhere"),finding(3,AsmLevel::speed,"slow")})};
  ViewState state;
  view_jump(files[0],state,15);
  auto screen=render_view(files,state,15,60);
  test_require(screen.size()==15,"a row for each line of the terminal");
  test_require(has(screen[0],"a.asm") && has(screen[0],"finding 1 of 4") && has(screen[0],"file 1 of 2"),"the head");
  test_require(has(row_of(screen,2),kViewError) && has(row_of(screen,2),">") && !has(row_of(screen,3),"\x1b["),"an error is red");
  test_require(has(screen[11],"\xe2\x94\x80") && has(screen[12],"error") && has(screen[12],"forms: first") && has(screen[14],"n next") && has(screen[14],"q quit"),
      "the message bar and the keys");
  state=view_key(files,state,ViewKey::next,15);
  screen=render_view(files,state,15,60);
  test_require(state.finding==1 && has(row_of(screen,30),kViewWarning) && has(row_of(screen,29),kViewOther),
      "a warning is yellow and its second line is marked too");
  test_require(has(row_of(screen,31),kViewReport),"a report is blue");
  test_require(has(row_of(screen,32),kViewMarked),"a marked finding is dimmed");
  state=view_key(files,view_key(files,state,ViewKey::next,15),ViewKey::next,15);
  screen=render_view(files,state,15,60);
  test_require(state.finding==3 && has(screen[12],"fourth") && has(screen[13],"marked: equal in a pair"),"the reason of a mark");
  state=view_key(files,state,ViewKey::next,15);
  test_require(state.file==1 && state.finding==0,"after the last finding comes the next file");
  test_require(has(row_of(render_view(files,state,15,60),3),kViewSpeed),"a speed finding has its own colour");
  state=view_key(files,state,ViewKey::previous,15);
  test_require(state.file==0 && state.finding==3,"and back");
  state=view_key(files,state,ViewKey::file,15);
  test_require(state.file==1 && state.finding==0 && state.top==0,"f goes to the next file");
  state=view_key(files,state,ViewKey::file,15);
  test_require(state.file==0 && state.finding==0,"and around");
  state=view_key(files,state,ViewKey::down,15);
  test_require(state.top==1,"scrolling");
  state=view_key(files,view_key(files,state,ViewKey::up,15),ViewKey::up,15);
  test_require(state.top==0,"not above the first line");
  // Long lines are cut, control characters do not reach the terminal.
  files[1].lines[0]="\x1b[2J\t"+std::string(100,'x');
  state={1,0,0,{}};
  screen=render_view(files,state,8,20);
  test_require(!has(screen[1],"\x1b[2J") && has(screen[1],"?[2J ") && !has(screen[1],std::string(16,'x')),"escaped and cut");
  files[1].lines[0]="// \xe2\x86\x92\xe2\x86\x92\xe2\x86\x92\xe2\x86\x92";
  screen=render_view(files,state,8,13);
  test_require(has(screen[1],"// \xe2\x86\x92\xe2\x86\x92"),"cut between characters, not bytes");
  // A file without findings, as after an edit that fixed them all.
  files[1].findings.clear();
  screen=render_view(files,state,8,40);
  test_require(has(screen[0],"no findings"),"no findings");
  state.status="EDITOR is not set";
  test_require(has(render_view(files,state,8,40)[5],"EDITOR is not set"),"a status in the message bar");
  test_require(render_view(files,state,2,40).size()<=2,"a tiny terminal");
  return 0;
}
