#include "core/terminal.hpp"

#include <cerrno>
#include <chrono>
#include <thread>
#ifdef _WIN32
#include <io.h>
#include <windows.h>
#else
#include <poll.h>
#include <sys/ioctl.h>
#include <termios.h>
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

std::optional<TerminalSize> terminal_size(std::FILE* stream) noexcept {
  if (!is_terminal(stream)) return std::nullopt;
  const int saved = errno;
#ifdef _WIN32
  CONSOLE_SCREEN_BUFFER_INFO info{};
  const auto handle = ::_get_osfhandle(::_fileno(stream));
  const bool known = ::GetConsoleScreenBufferInfo(reinterpret_cast<HANDLE>(handle), &info) != 0;
  const TerminalSize size{unsigned(info.srWindow.Right - info.srWindow.Left + 1), unsigned(info.srWindow.Bottom - info.srWindow.Top + 1)};
#else
  winsize window{};
  const bool known = ::ioctl(::fileno(stream), TIOCGWINSZ, &window) == 0;
  const TerminalSize size{window.ws_col, window.ws_row};
#endif
  errno = saved;
  if (!known || !size.columns || !size.rows) return std::nullopt;
  return size;
}

bool in_foreground(std::FILE* stream) noexcept {
#ifdef _WIN32
  return is_terminal(stream);
#else
  return is_terminal(stream) && ::tcgetpgrp(::fileno(stream)) == ::getpgrp();
#endif
}

struct KeyInput::State {
#ifndef _WIN32
  termios saved{};
#endif
};

KeyInput::KeyInput() noexcept {
#ifndef _WIN32
  if (!in_foreground(stdin)) return;
  auto state = std::make_unique<State>();
  if (::tcgetattr(STDIN_FILENO, &state->saved) != 0) return;
  auto raw = state->saved;
  raw.c_lflag &= ~tcflag_t(ICANON | ECHO);
  raw.c_cc[VMIN] = 0;
  raw.c_cc[VTIME] = 0;
  if (::tcsetattr(STDIN_FILENO, TCSANOW, &raw) == 0) state_ = std::move(state);
#endif
}

KeyInput::~KeyInput() {
#ifndef _WIN32
  if (state_) ::tcsetattr(STDIN_FILENO, TCSANOW, &state_->saved);
#endif
}

std::string KeyInput::read(int milliseconds) {
#ifndef _WIN32
  if (state_ && in_foreground(stdin)) {
    pollfd input{STDIN_FILENO, POLLIN, 0};
    if (::poll(&input, 1, milliseconds) <= 0) return {};
    char bytes[4096];  // mouse movement comes in bursts
    const auto got = ::read(STDIN_FILENO, bytes, sizeof bytes);
    if (got > 0) return {bytes, size_t(got)};
    // Readable with nothing to read is a closed input: fall through and wait.
  }
#endif
  std::this_thread::sleep_for(std::chrono::milliseconds(milliseconds));
  return {};
}
}
