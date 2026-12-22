#pragma once
// The full-screen overview. It takes the terminal's alternate screen; lines written to the log stream show in
// its log section and are printed to the ordinary screen when it closes.
#include "serve/overview.hpp"

#include <chrono>
#include <functional>
#include <memory>
#include <optional>
#include <ostream>
#include <string_view>

namespace zero::serve {
class Dashboard {
 public:
  // Takes over the buffer of `log` until destroyed.
  Dashboard(std::ostream& log, std::function<View()> view);  // `view` gives size and color
  ~Dashboard();
  Dashboard(const Dashboard&) = delete;
  Dashboard& operator=(const Dashboard&) = delete;
  void show(Overview sample, std::chrono::steady_clock::time_point now = std::chrono::steady_clock::now());
  // Bytes typed at the terminal, see overview_keys.hpp.
  void input(std::string_view bytes);

 private:
  class Screen;
  std::ostream& log_;
  std::unique_ptr<Screen> screen_;
  std::streambuf* original_ = nullptr;
  std::chrono::steady_clock::time_point started_, sampled_;
};
}
