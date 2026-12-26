#pragma once
// A file descriptor that closes with its owner.
#include <unistd.h>
#include <utility>

namespace zero {
class UniqueFd {
 public:
  UniqueFd() = default;
  explicit UniqueFd(int fd) : fd_(fd) {}
  ~UniqueFd() { reset(); }
  UniqueFd(UniqueFd&& other) noexcept : fd_(std::exchange(other.fd_,-1)) {}
  UniqueFd& operator=(UniqueFd&& other) noexcept {
    if (this!=&other) { reset(); fd_=std::exchange(other.fd_,-1); }
    return *this;
  }
  int get() const { return fd_; }
  // Gives the descriptor to the caller, who closes it.
  int release() { return std::exchange(fd_,-1); }

 private:
  void reset() noexcept { if (fd_>=0) ::close(fd_); fd_=-1; }
  int fd_=-1;
};
}
