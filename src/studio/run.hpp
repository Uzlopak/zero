#pragma once
#include "core/dispatch_trace.hpp"
#include "studio/accuracy.hpp"
#include "studio/code.hpp"
#include "studio/spec.hpp"
#include <cstdint>
#include <optional>
#include <string>
#include <vector>

namespace zero {
struct StudioOptions {
  std::string kernels="build/ze";      // the shipped binaries: the baseline
  std::string variants="build/studio"; // <variants>/<kernel>/<variant>/<kernel>.bin
  bool boundary=false;                 // only the shipped kernels, and again with their buffers across a 4 GiB address boundary
  uint32_t repeat=0;                   // 0: only check outputs, time nothing
  // N: time each chain N times back to back in the engine's plain list, by the host clock, instead of the timed
  // list, whose events write the GPU's caches back. A time is then the whole chain's per call, for every stage of it.
  uint32_t plain=0;
};
struct StudioResult {
  std::string kernel, variant;
  bool passed=false;
  bool exact=false;            // the reference's bits (without a reference: the shipped ones)
  bool same_as_shipped=false;
  std::string boundary;        // with StudioOptions::boundary: the buffers whose place changes the output
  double error=0;              // studio_error against the reference
  uint32_t registers=0, spill_bytes=0, subgroup=0;
  uint64_t bytes=0;        // the distinct buffers the stage names
  std::optional<StudioCode> code;  // empty when the assembled kernel's .asm is not beside it
  std::optional<StudioAccuracy> accuracy, cpu_accuracy;  // cases with truth: cpu_accuracy on the shipped row only
  std::vector<double> ms;  // one per round, in round order
  std::vector<DispatchCounters> counters;  // likewise; empty without ZET_ENABLE_METRICS
};
// The shipped chain first ("shipped"), then each variant of each stage with the other stages shipped.
[[nodiscard]] Result<std::vector<StudioResult>> run_studio_case(const StudioCase&, const StudioOptions&);
}
