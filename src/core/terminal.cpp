#include "core/terminal.hpp"

#include <cerrno>
#ifdef _WIN32
#include <io.h>
#include <windows.h>
#else
#include <unistd.h>
#endif

namespace zero {
bool is_terminal(std::FILE* stream) noexcept {
  if (!stream) return false;
  // Asking must not disturb the errno of a failure the caller is about to report.
  struct KeepErrno {
    int value = errno;
    ~KeepErrno() { errno = value; }
  } const kept;
#ifdef _WIN32
  const int fd = ::_fileno(stream);
  if (fd < 0) return false;
  const auto handle = ::_get_osfhandle(fd);
  DWORD mode{};
  return handle != -1 && ::GetConsoleMode(reinterpret_cast<HANDLE>(handle), &mode) != 0;
#else
  const int fd = ::fileno(stream);
  return fd >= 0 && ::isatty(fd) != 0;
#endif
}
}
