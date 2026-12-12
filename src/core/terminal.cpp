#include "core/terminal.hpp"

#ifdef _WIN32
#include <io.h>
#include <windows.h>
#else
#include <unistd.h>
#endif

namespace zero {
bool is_terminal(std::FILE* stream) noexcept {
  if (!stream) return false;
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
