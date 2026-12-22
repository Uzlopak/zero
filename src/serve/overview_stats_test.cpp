// The console's derived figures, computed as web-ui/apps/console does.
#include "serve/overview_stats.hpp"
#include "core/test_support.hpp"

#include <cmath>

using namespace zero;
using namespace zero::serve;
namespace {
RequestRow finished(std::string id, std::string reason, double queue, double total) {
  RequestRow row;
  row.id = std::move(id);
  row.reason = std::move(reason);
  row.queue_ms = queue;
  row.duration_ms = total;
  for (const double at : {10., 100., 300.}) row.timing.observe(at);
  return row;
}
void latency() {
  const std::vector<RequestRow> rows{finished("c", "abort", 900, 900), finished("b", "stop", 2, 20),
                                     finished("a", "length", 4, 40)};
  const auto stats = latency_stats(rows, 100);
  test_require(stats.requests == 2 && stats.queue.values[0] == 2 && stats.queue.values[2] == 4 &&
               stats.total.values[1] == 40 && stats.first.values[0] == 10 && stats.intervals == 4, "successful replies only");
  test_require(latency_stats(rows, 2).requests == 1, "the range is the newest rows");
  const auto stalls = stall_stats(rows, 160, 100);
  test_require(stalls.count == 2 && stalls.affected == 2 && stalls.intervals == 4 && stalls.longest == 200.,
               "gaps above the limit");
}
void drafts() {
  const auto passes = verification({10, 6, 0}, {6, 3, 0});
  test_require(passes && passes->rounds == 10 && std::abs(passes->tokens - 1.9) < 1e-9 &&
               passes->lengths == std::vector<uint64_t>{4, 3, 3}, "accepted lengths from survival counts");
  test_require(!verification({}, {}), "no passes");
}
void samples() {
  Overview before, now;
  before.device.energy_joules = 100;
  now.device.energy_joules = 130;
  now.device.cpu_package_joules = 50;
  before.device.engines["ccs"] = {0, 0};
  now.device.engines["ccs"] = {50, 100};
  const auto sample = take_sample(now, &before, 2, 7);
  test_require(sample.gpu_power == 15. && std::isnan(sample.package_power) && sample.load == 50. &&
               std::isnan(sample.gpu_temperature) && sample.time == 7, "power from the energy counter");
  now.device.power_watts = 9;
  test_require(take_sample(now, &before, 2, 0).gpu_power == 9., "the driver's reading wins");
}
void requests() {
  Overview now;
  now.recent = {finished("done-1", "stop", 0, 1), finished("done-2", "error", 0, 1)};
  now.slots = {{0, true, "live-1", "thinking", 100, 10, 10, 0, 1, Start::fresh}, {1, true, "done-1", "prompt", 100, 0, 0, 0, 0, {}}};
  now.queue = {{"wait-1", 1, 5}, {"live-1", 2, 5}};
  const auto all = request_list(now, "", "");
  test_require(all.size() == 4 && all[0].id == "live-1" && all[1].id == "wait-1" && all[1].state == "queued" &&
               all[2].id == "done-1", "live rows first, each ID once");
  test_require(request_list(now, "live", "").size() == 2 && request_list(now, "error", "")[0].id == "done-2" &&
               request_list(now, "", "DONE").size() == 2, "outcome filter and search");
}
}
int main() {
  latency();
  drafts();
  samples();
  requests();
}
