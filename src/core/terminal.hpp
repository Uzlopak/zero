#pragma once
#include <cstdio>
#include <memory>
#include <optional>
#include <string>

namespace zero {
[[nodiscard]] bool is_terminal(std::FILE* stream) noexcept;
// Columns and rows of the terminal on `stream`, or nothing if it has none.
struct TerminalSize { unsigned columns = 0, rows = 0; };
[[nodiscard]] std::optional<TerminalSize> terminal_size(std::FILE* stream) noexcept;
// False for a background job, which must neither draw over the shell nor read from the terminal.
[[nodiscard]] bool in_foreground(std::FILE* stream) noexcept;
// While it lives, keys typed on a terminal stdin arrive one by one and unechoed; Ctrl+C still interrupts.
class KeyInput {
 public:
  KeyInput() noexcept;
  ~KeyInput();
  KeyInput(const KeyInput&) = delete;
  KeyInput& operator=(const KeyInput&) = delete;
  // False if stdin could not be set up: keys then arrive by the line, echoed, or not at all.
  [[nodiscard]] bool active() const noexcept { return state_ != nullptr; }
  // Waits up to `milliseconds` for keys; returns what was typed, empty if nothing.
  [[nodiscard]] std::string read(int milliseconds);

 private:
  struct State;
  std::unique_ptr<State> state_;
};
}
