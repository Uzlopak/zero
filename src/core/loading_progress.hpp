#pragma once
#include <chrono>
#include <cstdint>
#include <functional>
#include <optional>
#include <ostream>
#include <string>
#include <string_view>

namespace zero {
struct LoadingUpdate {
  uint64_t completed=0,total=0;
  std::string phase;
  bool ready=false;
  uint32_t percent() const;
};
// Optional observer on the startup thread. Engine code reports completed work;
// terminal rendering belongs to the CLI. Nested observers restore their parent.
class LoadingProgress {
 public:
  using Sink=std::function<void(const LoadingUpdate&)>;
  explicit LoadingProgress(Sink sink);
  ~LoadingProgress();
  LoadingProgress(const LoadingProgress&)=delete;
  LoadingProgress& operator=(const LoadingProgress&)=delete;
  static void begin(uint64_t bytes);
  static void advance(uint64_t bytes);
  static void stage(std::string_view);
  static void ready();
 private:
  void emit();
  static thread_local LoadingProgress* current_;
  LoadingProgress* previous_;
  Sink sink_;
  LoadingUpdate state_;
};
class LoadingBar {
 public:
  LoadingBar(std::ostream&,bool terminal);
  ~LoadingBar();
  LoadingBar(const LoadingBar&)=delete;
  LoadingBar& operator=(const LoadingBar&)=delete;
 private:
  void render(const LoadingUpdate&);
  std::ostream& output_;
  std::optional<LoadingProgress> observer_;
  std::chrono::steady_clock::time_point last_{};
  std::string phase_;
  size_t width_=0;
  bool drawn_=false,finished_=false;
};
}
