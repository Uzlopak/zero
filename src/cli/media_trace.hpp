#pragma once
#include "cli/trace_report.hpp"
#include "core/dispatch_trace.hpp"
#include <chrono>
#include <filesystem>
#include <iostream>

namespace zero {
// A media phase owns its recorder only until the synchronous GPU work finishes.
// The text prefill and decode recorders start later and have independent totals.
struct MediaTrace {
  using Clock=std::chrono::steady_clock;
  DispatchTrace graph;
  Clock::time_point start=Clock::now();

  [[nodiscard]] Status finish(std::string_view phase,size_t count,std::string_view unit,
                              const std::string& directory,std::string detail) {
    const double seconds=std::chrono::duration<double>(Clock::now()-start).count();
    std::cerr<<trace_report(phase,graph.costs(),count,seconds,unit)<<detail<<'\n';
    if (directory.empty()) return {};
    std::error_code error;
    std::filesystem::create_directories(directory,error);
    if (error) return failure("--trace-graph: cannot create "+directory+": "+error.message(),ErrorCode::io);
    graph.annotate(std::move(detail));
    return write_graph(directory,phase,graph.mermaid(phase,count,seconds,std::string(unit)+"s"));
  }
};
}
