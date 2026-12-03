#pragma once
#include "status.hpp"
#include <cerrno>
#include <cstdlib>
#include <poll.h>
#include <sys/socket.h>
#include <unistd.h>
namespace zero {
// An inherited socket connects only the optional collector and this replay.
// START/ACK follows synchronized setup; END/ACK follows completed readback.
class MermaidOaWindow {
  int fd_=-1;
  explicit MermaidOaWindow(int fd):fd_(fd) {}
public:
  [[nodiscard]] static Result<MermaidOaWindow> create() {
    const char* text=std::getenv("ZERO_MERMAID_OA_FD");
    if (!text) return MermaidOaWindow(-1);
    ZERO_ASSIGN(fd,parse_number<int>(text,"OA socket descriptor"));
    if (fd<0) return failure("negative OA socket descriptor");
    return MermaidOaWindow(fd);
  }
  bool active() const { return fd_>=0; }
  [[nodiscard]] Status signal(char message) const {
    if (!active()) return {};
    if (send(fd_,&message,1,MSG_NOSIGNAL)!=1) return failure("OA collector disconnected",ErrorCode::io);
    pollfd ready{fd_,POLLIN,0};
    int result;
    do { result=poll(&ready,1,120000); } while(result<0 && errno==EINTR);
    char ack=0;
    if (result<=0 || recv(fd_,&ack,1,0)!=1 || ack!='A')
      return failure("OA collector acknowledgement failed or timed out",ErrorCode::io);
    return {};
  }
};
}
