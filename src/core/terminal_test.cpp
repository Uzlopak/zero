// KeyInput and terminal_size on a terminal of their own.
#include "core/terminal.hpp"
#include "core/test_support.hpp"

#include <csignal>
#include <pty.h>
#include <sys/ioctl.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <termios.h>
#include <unistd.h>

namespace {
using namespace zero;

termios settings() {
  termios now{};
  test_require(!tcgetattr(STDIN_FILENO,&now),"terminal settings");
  return now;
}
bool cooked() { return (settings().c_lflag&(ICANON|ECHO))==(ICANON|ECHO); }

// Runs `job` in a child of the terminal's session leader and returns how it ended or stopped.
template<class Job> int run(Job job) {
  const pid_t child=fork();
  test_require(child>=0,"fork");
  if (!child) { job(); _exit(0); }
  int status=0;
  test_require(waitpid(child,&status,WUNTRACED)==child,"wait for a job");
  if (WIFSTOPPED(status)) {
    kill(child,SIGKILL);
    int ignored=0;
    waitpid(child,&ignored,0);
  }
  return status;
}
bool finished(int status) { return WIFEXITED(status) && !WEXITSTATUS(status); }

void keys_and_modes() {
  test_require(in_foreground(stdin) && cooked(),"a new terminal");
  {
    KeyInput keys;
    test_require(keys.active() && !cooked(),"raw while it lives");
    test_require(keys.read(2000)=="xy","keys arrive without Enter");
    // As a shell leaves the terminal after Ctrl+Z and `fg`.
    auto shell=settings();
    shell.c_lflag|=ICANON|ECHO;
    test_require(!tcsetattr(STDIN_FILENO,TCSANOW,&shell),"restore as a shell does");
    static_cast<void>(keys.read(0));
    test_require(!cooked(),"raw again after the job was stopped");
  }
  test_require(cooked(),"restored afterwards");
}

void background() {
  const auto before=settings();
  const int status=run([] {
    KeyInput keys;
    test_require(keys.active() && !setpgid(0,0) && !in_foreground(stdin),"move to the background");
    static_cast<void>(keys.read(0));
  });
  test_require(finished(status),"a background job ends without touching the terminal");
  test_require(!tcsetattr(STDIN_FILENO,TCSANOW,&before),"restore as a shell does");
}

void signals() {
  for (const int signal:{SIGQUIT,SIGHUP}) {
    const int status=run([signal] {
      const rlimit none{0,0};
      setrlimit(RLIMIT_CORE,&none);
      KeyInput keys;
      std::raise(signal);
    });
    test_require(WIFSIGNALED(status) && WTERMSIG(status)==signal && cooked(),"the signal ends a restored terminal");
  }
  // A signal the caller handles or ignores stays the caller's.
  test_require(finished(run([] {
    std::signal(SIGHUP,SIG_IGN);
    { KeyInput keys; std::raise(SIGHUP); }
    test_require(std::signal(SIGHUP,SIG_DFL)==SIG_IGN && std::signal(SIGQUIT,SIG_DFL)==SIG_DFL,"dispositions");
  })),"an ignored signal");
}

void sizes() {
  winsize window{};
  window.ws_row=24; window.ws_col=80;
  test_require(!ioctl(STDIN_FILENO,TIOCSWINSZ,&window),"set a size");
  const auto size=terminal_size(stdin);
  test_require(size && size->columns==80 && size->rows==24,"the terminal's size");
  window={};
  test_require(!ioctl(STDIN_FILENO,TIOCSWINSZ,&window) && !terminal_size(stdin),"a terminal with no size");
}
}

int main() {
  int master=-1;
  const pid_t session=forkpty(&master,nullptr,nullptr,nullptr);
  test_require(session>=0,"open a terminal");
  if (!session) {
    keys_and_modes();
    background();
    signals();
    sizes();
    _exit(0);
  }
  test_require(write(master,"xy",2)==2,"type");
  char buffer[512];
  for (ssize_t got;(got=read(master,buffer,sizeof buffer))>0;) std::cout.write(buffer,got);
  std::cout.flush();
  int status=0;
  test_require(waitpid(session,&status,0)==session && finished(status),"terminal checks");
}
