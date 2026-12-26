#include "timing.hpp"
#include <algorithm>
#include <array>

namespace zero::opcodes {
namespace {
// The group starts each loop together (a barrier), so its work is done when its slowest thread is. A median would not
// do: an EU serves its threads unevenly, and the favoured ones run as if alone.
int64_t slowest(std::span<const uint32_t> ticks, size_t slot) {
  uint32_t most=0;
  for (size_t at=0;at<ticks.size();at+=kThreadWords) most=std::max(most,ticks[at+slot]);
  return most;
}
}

std::span<const std::string_view> timed_ops() {
  static constexpr std::array<std::string_view,kTimedOps> names{
      "add:f","mul:f","mad:f","mad:f, bf src1","mov bf->f","add:d","add3:d","and:ud","bfn:ud","dp4a:d",
      "math.inv","math.rsqt","math.exp","math.invm","math.rsqtm","madm"};
  return names;
}

Result<double> clocks(std::span<const uint32_t> narrow, std::span<const uint32_t> wide, size_t slot, uint32_t sharing) {
  if (!slot || slot>=kSlots) return failure("no timed slot "+std::to_string(slot));
  if (!sharing) return failure("no thread shares the EU");
  if (narrow.empty() || narrow.size()%kThreadWords || wide.size()!=narrow.size())
    return failure("not the same whole threads of both kernels");
  return double(slowest(wide,slot)-slowest(narrow,slot))/(double(kIterations)*kPerIteration*sharing);
}
}
