#include "mermaid_oa_window.hpp"
#include "test_support.hpp"
#define CHECK(expression) zero::test_require(bool(expression),#expression)
#include <cstdlib>
#include <sys/socket.h>
#include <sys/wait.h>
#include <unistd.h>
int main() {
  unsetenv("ZERO_MERMAID_OA_FD");
  auto absent=zero::MermaidOaWindow::create(); CHECK(absent);
  CHECK(absent->signal('S'));
  setenv("ZERO_MERMAID_OA_FD","invalid",1);
  CHECK(!zero::MermaidOaWindow::create());
  int fd[2]; CHECK(socketpair(AF_UNIX,SOCK_STREAM,0,fd)==0);
  auto child=fork(); CHECK(child>=0);
  if(child==0) {
    close(fd[0]);
    char message=0;
    if(read(fd[1],&message,1)!=1 || message!='S') _exit(1);
    if(write(fd[1],"A",1)!=1) _exit(2);
    if(read(fd[1],&message,1)!=1 || message!='E') _exit(3);
    if(write(fd[1],"A",1)!=1) _exit(4);
    _exit(0);
  }
  close(fd[1]);
  auto value=std::to_string(fd[0]); setenv("ZERO_MERMAID_OA_FD",value.c_str(),1);
  auto window=zero::MermaidOaWindow::create(); CHECK(window);
  CHECK(window->signal('S')); CHECK(window->signal('E'));
  int status=0; CHECK(waitpid(child,&status,0)==child && status==0);
  close(fd[0]);
  CHECK(!window->signal('S'));
  CHECK(socketpair(AF_UNIX,SOCK_STREAM,0,fd)==0);
  value=std::to_string(fd[0]); setenv("ZERO_MERMAID_OA_FD",value.c_str(),1);
  window=zero::MermaidOaWindow::create(); CHECK(window);
  CHECK(send(fd[1],"X",1,MSG_NOSIGNAL)==1);
  CHECK(!window->signal('S'));
  close(fd[0]); close(fd[1]);
  unsetenv("ZERO_MERMAID_OA_FD");
}
