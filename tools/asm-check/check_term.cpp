#include "check_term.hpp"
#include <algorithm>
#include <cerrno>
#include <csignal>
#include <cstdlib>
#include <sys/ioctl.h>
#include <sys/wait.h>
#include <termios.h>
#include <unistd.h>

namespace zero {
namespace {
Status put(std::string_view text) {
  while (!text.empty()) {
    const ssize_t written=write(STDOUT_FILENO,text.data(),text.size());
    if (written<0 && errno!=EINTR) return failure("cannot write to the terminal",ErrorCode::io);
    if (written>0) text.remove_prefix(size_t(written));
  }
  return {};
}

// Raw input on the other screen, undone when it leaves scope.
class Raw {
public:
  Raw()=default;
  Raw(const Raw&)=delete;
  Raw& operator=(const Raw&)=delete;
  ~Raw() { leave(); }
  Status enter() {
    if (tcgetattr(STDIN_FILENO,&before_)) return failure("cannot read the terminal settings",ErrorCode::io);
    auto raw=before_;
    raw.c_lflag&=~tcflag_t(ICANON|ECHO|ISIG|IEXTEN);
    raw.c_iflag&=~tcflag_t(IXON|ICRNL);
    raw.c_cc[VMIN]=1;
    raw.c_cc[VTIME]=0;
    if (tcsetattr(STDIN_FILENO,TCSAFLUSH,&raw)) return failure("cannot set the terminal",ErrorCode::io);
    entered_=true;
    return put("\x1b[?1049h\x1b[?25l");
  }
  void leave() {
    if (!entered_) return;
    entered_=false;
    static_cast<void>(put("\x1b[?25h\x1b[?1049l"));
    tcsetattr(STDIN_FILENO,TCSAFLUSH,&before_);
  }
private:
  termios before_{};
  bool entered_=false;
};

// A change of size only has to interrupt the read.
void resized(int) {}

// The editor in the foreground; keys such as Ctrl-C are its own.
Status edit(const std::vector<std::string>& command) {
  std::vector<char*> arguments;
  for (const auto& word:command) arguments.push_back(const_cast<char*>(word.c_str()));
  arguments.push_back(nullptr);
  const auto interrupt=std::signal(SIGINT,SIG_IGN), quit=std::signal(SIGQUIT,SIG_IGN);
  const pid_t child=fork();
  if (!child) {
    std::signal(SIGINT,SIG_DFL);
    std::signal(SIGQUIT,SIG_DFL);
    execvp(arguments[0],arguments.data());
    _exit(127);
  }
  int status=0;
  pid_t done=-1;
  while (child>0 && (done=waitpid(child,&status,0))<0 && errno==EINTR) {}
  std::signal(SIGINT,interrupt);
  std::signal(SIGQUIT,quit);
  if (done!=child || !WIFEXITED(status) || WEXITSTATUS(status)==127) return failure("cannot run "+command[0],ErrorCode::io);
  return {};
}
}

ViewKey term_key(std::string_view bytes) {
  if (bytes=="n") return ViewKey::next;
  if (bytes=="p") return ViewKey::previous;
  if (bytes=="f") return ViewKey::file;
  if (bytes=="e") return ViewKey::edit;
  if (bytes=="q" || bytes=="\x03") return ViewKey::quit;
  if (bytes=="j" || bytes=="\x1b[B") return ViewKey::down;
  if (bytes=="k" || bytes=="\x1b[A") return ViewKey::up;
  return ViewKey::other;
}

std::vector<std::string> editor_command(std::string_view editor, size_t line, const std::string& path) {
  std::vector<std::string> command;
  while (!editor.empty()) {
    const size_t end=std::min(editor.find(' '),editor.size());
    if (end) command.emplace_back(editor.substr(0,end));
    editor.remove_prefix(std::min(end+1,editor.size()));
  }
  if (command.empty()) return command;
  command.push_back("+"+std::to_string(line));
  command.push_back(path);
  return command;
}

bool term_available() { return isatty(STDIN_FILENO) && isatty(STDOUT_FILENO); }

Status run_viewer(std::vector<ViewFile> files, const ViewReload& reload) {
  if (files.empty()) return {};
  struct sigaction action{};
  action.sa_handler=resized;                 // without SA_RESTART
  sigaction(SIGWINCH,&action,nullptr);
  Raw raw;
  ZERO_CHECK(raw.enter());
  ViewState state;
  bool jump=true;
  while (true) {
    winsize size{};
    if (ioctl(STDOUT_FILENO,TIOCGWINSZ,&size) || !size.ws_row) size={24,80,0,0};
    if (jump) view_jump(files[state.file],state,size.ws_row);
    jump=false;
    std::string frame="\x1b[H";
    const auto rows=render_view(files,state,size.ws_row,size.ws_col);
    for (size_t i=0;i<rows.size();++i) frame+=rows[i]+"\x1b[K"+(i+1<rows.size() ? "\r\n" : "");
    ZERO_CHECK(put(frame+"\x1b[J"));
    char bytes[8];
    const ssize_t count=read(STDIN_FILENO,bytes,sizeof(bytes));
    if (count<0 && errno==EINTR) continue;
    if (count<=0) return failure("cannot read from the terminal",ErrorCode::io);
    const auto key=term_key({bytes,size_t(count)});
    if (key==ViewKey::quit) return {};
    if (key!=ViewKey::edit) { state=view_key(files,state,key,size.ws_row); continue; }
    auto& file=files[state.file];
    const size_t line=state.finding<file.findings.size() ? file.findings[state.finding].line : state.top+1;
    const char* editor=std::getenv("EDITOR");
    const auto command=editor_command(editor ? editor : "",line,file.path);
    if (command.empty()) { state.status=" set EDITOR to edit"; continue; }
    raw.leave();
    const auto edited=edit(command);
    ZERO_CHECK(raw.enter());
    state.status.clear();
    if (!edited) { state.status=" "+edited.error().message; continue; }
    auto again=reload(file.path);
    if (!again) { state.status=" "+again.error().message; continue; }
    file=std::move(*again);
    if (state.finding>=file.findings.size()) state.finding=file.findings.empty() ? 0 : file.findings.size()-1;
    jump=true;
  }
}
}
