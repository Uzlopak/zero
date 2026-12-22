#pragma once
// Ctrl+C and SIGTERM for `zero serve`: the first asks for an orderly stop. Releasing GPU memory after a device
// failure can spin inside the driver for good, so from then on the next one ends the process.
#include <csignal>

namespace zero::serve {
inline volatile std::sig_atomic_t stop_flag=0;
inline void request_stop(int) { stop_flag=1; }
inline void catch_stop_signals() {
  std::signal(SIGINT,request_stop);
  std::signal(SIGTERM,request_stop);
}
inline bool stop_requested() { return stop_flag!=0; }
inline void begin_shutdown() {
  std::signal(SIGINT,SIG_DFL);
  std::signal(SIGTERM,SIG_DFL);
}
}
