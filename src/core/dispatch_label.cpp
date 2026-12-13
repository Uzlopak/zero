#include "core/dispatch_label.hpp"

#include <algorithm>
#include <format>

namespace zero {
namespace {
// What the Arc 140T streams at most, measured on mains power (bytes per millisecond).
constexpr double kPeakBytesPerMs=69.5e6;
constexpr double kMemoryBound=70;   // percent of the peak
constexpr double kImplausible=110;  // above it, the counted weight bytes cannot all have been read
constexpr double kComputeBound=70;  // percent of the time the vector or matrix engines are busy

std::string count(uint32_t value) { return value ? std::to_string(value) : "N/A"; }
std::string dimensions(const std::array<uint32_t,3>& size) { return std::format("({},{},{})",size[0],size[1],size[2]); }
std::string bytes(uint32_t size) {
  return size<1024 ? std::format("{}B",size)
      : size%1024 ? std::format("{:.1f}KB",size/1024.0) : std::format("{}KB",size/1024);
}

// None for a node that is not a kernel launch.
std::string launch_lines(const DispatchLaunch& launch) {
  if (!launch.block[0]) return {};
  const std::string occupancy=launch.occupancy<0 ? "N/A"
      : launch.occupancy<1 ? "<1%" : std::format("{:.0f}%",launch.occupancy);
  const uint64_t lanes=uint64_t(launch.block[0])*launch.block[1]*launch.block[2];
  const uint64_t groups=uint64_t(launch.grid[0])*launch.grid[1]*launch.grid[2];
  const std::string threads=launch.indirect || !launch.subgroup ? ""
      : std::format(" threads={}",groups*((lanes+launch.subgroup-1)/launch.subgroup));
  std::string lines=std::format("<br/>grid={} block={}{}<br/>smem={} | regs={} | sg={} | occ={}",
      launch.indirect ? "N/A" : dimensions(launch.grid),dimensions(launch.block),threads,bytes(launch.slm_bytes),
      count(launch.registers),count(launch.subgroup),occupancy);
  if (launch.spill_bytes) lines+=" | spill="+bytes(launch.spill_bytes);
  return lines;
}

// Memory traffic over the counted time, percent of the peak; below 0: not counted.
double measured_bandwidth(const DispatchCounters& counters) {
  return counters.ns>0 ? 100*(counters.read_bytes+counters.write_bytes)/(counters.ns/1e6)/kPeakBytesPerMs : -1;
}

std::string counter_lines(const DispatchCounters& c) {
  if (!(c.ns>0)) return {};
  return std::format("<br/>compute={:.0f}% | stall={:.0f}% | achieved_occ={:.0f}%<br/>"
      "fpu={:.0f}% | xmx={:.0f}% | send={:.0f}% | ipc={:.2f} | {:.0f}MHz<br/>bw={:.1f}GB/s ({:.0f}%) rd={:.1f}MB wr={:.1f}MB",
      c.active,c.stall,c.occupancy,c.fpu,c.xmx,c.send,c.ipc,c.mhz,(c.read_bytes+c.write_bytes)/c.ns,
      measured_bandwidth(c),c.read_bytes/1e6,c.write_bytes/1e6);
}
}

std::string dispatch_label(const DispatchStats& stats, const DispatchLaunch& launch) {
  if (!stats.runs) return "skipped"+launch_lines(launch);
  // Weight traffic only: activations and KV are not counted. Below 0: not claimed.
  double bandwidth=stats.weight_bytes>0 && stats.ms>0 ? 100*stats.weight_bytes/stats.ms/kPeakBytesPerMs : -1;
  if (bandwidth>kImplausible) bandwidth=-1;
  // Counted traffic is all of it, so it decides where there is any.
  const double total=measured_bandwidth(stats.counters);
  std::string label;
  if ((total>=0 ? total : bandwidth)>=kMemoryBound) label="[MEM-BOUND]<br/>";
  else if (std::max(stats.counters.active,stats.counters.xmx)>=kComputeBound) label="[COMPUTE-BOUND]<br/>";
  else if (stats.gap_ms>=stats.ms) label="[LATENCY/LAUNCH-BOUND]<br/>";
  label+=std::format("{:.3f} ms x {} ({:.1f}%",stats.ms,stats.runs,stats.share);
  if (stats.weight_bytes>0) label+=std::format(", {:.1f} MB",stats.weight_bytes/1e6);
  label+=")";
  if (stats.max_ms-stats.min_ms>=0.0005) label+=std::format("<br/>min/max={:.3f}/{:.3f} ms",stats.min_ms,stats.max_ms);
  std::string traffic=stats.gap_ms<0 ? "" : std::format("gap={:.3f} ms",stats.gap_ms);
  if (bandwidth>=0) traffic+=std::format("{}weight_bw={:.0f}%",traffic.empty() ? "" : " | ",bandwidth);
  if (!traffic.empty()) label+="<br/>"+traffic;
  label+=launch_lines(launch)+counter_lines(stats.counters);
  if (launch.beside) label+="<br/>no counters: runs beside others";
  return label;
}

double occupancy_percent(const DispatchLaunch& launch, const DeviceThreads& device) {
  const uint64_t lanes=uint64_t(launch.block[0])*launch.block[1]*launch.block[2];
  const uint64_t groups=uint64_t(launch.grid[0])*launch.grid[1]*launch.grid[2];
  if (launch.indirect || !lanes || !launch.subgroup || !launch.registers || !device.cores) return -1;
  const uint64_t threads=uint64_t(device.threads_per_core)*128/launch.registers;
  const uint64_t each=(lanes+launch.subgroup-1)/launch.subgroup;
  uint64_t per_core=threads/each;
  if (launch.slm_bytes) per_core=std::min<uint64_t>(per_core,device.slm_bytes/launch.slm_bytes);
  if (!per_core) return -1;
  return 100.0*double(std::min(groups,per_core*device.cores)*each)/double(threads*device.cores);
}
}
