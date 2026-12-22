#include "serve/stop_signals.hpp"

#include <cstdio>
#include <sys/wait.h>
#include <unistd.h>

using namespace zero::serve;

int main() {
  const pid_t child=fork();
  if (child<0) return 1;
  if (!child) {
    alarm(10);  // a failure must not leave the child behind
    catch_stop_signals();
    std::raise(SIGINT);
    if (!stop_requested()) _exit(2);
    begin_shutdown();
    std::raise(SIGINT);  // a teardown stuck in the driver: the second Ctrl+C ends it
    _exit(3);
  }
  int status=0;
  if (waitpid(child,&status,0)!=child || !WIFSIGNALED(status) || WTERMSIG(status)!=SIGINT) {
    std::fputs("a second Ctrl+C during shutdown must end the process\n",stderr);
    return 1;
  }
  return 0;
}
