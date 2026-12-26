#include "core/terminal.hpp"

#include <cerrno>
#include <chrono>
#include <csignal>
#include <poll.h>
#include <sys/ioctl.h>
#include <termios.h>
#include <thread>
#include <unistd.h>

namespace zero {
namespace {
// What Ctrl+\ and a hangup put back before they end the process. One KeyInput lives at a time.
termios before_keys{};
constexpr int ending_signals[]{SIGQUIT, SIGHUP};

void restore_and_end(int signal) {
  if (::tcgetpgrp(STDIN_FILENO) == ::getpgrp()) ::tcsetattr(STDIN_FILENO, TCSANOW, &before_keys);
  std::signal(signal, SIG_DFL);
  std::raise(signal);
}
// A signal that the program handles or ignores stays the program's.
void replace_handler(int signal, void (*from)(int), void (*to)(int)) {
  struct sigaction now{};
  if (::sigaction(signal, nullptr, &now) == 0 && now.sa_handler == from) std::signal(signal, to);
}
[[nodiscard]] bool set_raw(termios settings) {
  settings.c_lflag &= ~tcflag_t(ICANON | ECHO);
  settings.c_cc[VMIN] = 0;
  settings.c_cc[VTIME] = 0;
  return ::tcsetattr(STDIN_FILENO, TCSANOW, &settings) == 0;
}
}

bool is_terminal(std::FILE* stream) noexcept {
  if (!stream) return false;
  // Asking must not disturb the errno of a failure the caller is about to report.
  struct KeepErrno {
    int value = errno;
    ~KeepErrno() { errno = value; }
  } const kept;
  const int fd = ::fileno(stream);
  return fd >= 0 && ::isatty(fd) != 0;
}

std::optional<TerminalSize> terminal_size(std::FILE* stream) noexcept {
  if (!is_terminal(stream)) return std::nullopt;
  const int saved = errno;
  winsize window{};
  const bool known = ::ioctl(::fileno(stream), TIOCGWINSZ, &window) == 0;
  errno = saved;
  if (!known || !window.ws_col || !window.ws_row) return std::nullopt;
  return TerminalSize{window.ws_col, window.ws_row};
}

bool in_foreground(std::FILE* stream) noexcept {
  return is_terminal(stream) && ::tcgetpgrp(::fileno(stream)) == ::getpgrp();
}

struct KeyInput::State {
  termios saved{};
};

KeyInput::KeyInput() noexcept {
  if (!in_foreground(stdin)) return;
  auto state = std::make_unique<State>();
  if (::tcgetattr(STDIN_FILENO, &state->saved) != 0 || !set_raw(state->saved)) return;
  before_keys = state->saved;
  for (const int signal : ending_signals) replace_handler(signal, SIG_DFL, restore_and_end);
  state_ = std::move(state);
}

KeyInput::~KeyInput() {
  if (!state_) return;
  for (const int signal : ending_signals) replace_handler(signal, restore_and_end, SIG_DFL);
  // In the background the terminal is the shell's, and tcsetattr would stop the process.
  if (in_foreground(stdin)) ::tcsetattr(STDIN_FILENO, TCSANOW, &state_->saved);
}

std::string KeyInput::read(int milliseconds) {
  if (state_ && in_foreground(stdin)) {
    // A shell sets its own modes while a job is stopped (Ctrl+Z), so after `fg` set ours again.
    termios now{};
    if (::tcgetattr(STDIN_FILENO, &now) == 0 && (now.c_lflag & (ICANON | ECHO))) static_cast<void>(set_raw(state_->saved));
    pollfd input{STDIN_FILENO, POLLIN, 0};
    if (::poll(&input, 1, milliseconds) <= 0) return {};
    char bytes[4096];  // mouse movement comes in bursts
    const auto got = ::read(STDIN_FILENO, bytes, sizeof bytes);
    if (got > 0) return {bytes, size_t(got)};
    // Readable with nothing to read is a closed input: fall through and wait.
  }
  std::this_thread::sleep_for(std::chrono::milliseconds(milliseconds));
  return {};
}
}
