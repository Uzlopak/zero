#pragma once
#include "core/status.hpp"
#include <map>
#include <string>
#include <string_view>
#include <vector>

namespace zero {
// One line of studio/<kernel>/results/*.jsonl: a variant's numbers from one run. Booleans are 0 or 1.
struct StudioRecord {
  std::string kernel, case_name, variant, label;
  std::map<std::string,double> values;
  double value(const std::string& key, double otherwise=0) const {
    const auto it=values.find(key);
    return it==values.end()?otherwise:it->second;
  }
  bool has(const std::string& key) const { return values.contains(key); }
};
// The latest state of one variant: its last timed run, the hardware counters of its last counter run
// (whose times are perturbed, so they are not mixed in), and every earlier speedup.
struct StudioEntry {
  StudioRecord timed, counters;
  std::vector<std::pair<std::string,double>> history;  // label, speedup
  // Right: matches its reference, or has the shipped kernel's bits.
  bool usable() const { return timed.value("correct")!=0 || timed.value("same_as_shipped")!=0; }
};
[[nodiscard]] Result<StudioRecord> parse_studio_record(std::string_view line);
// Entries in the order (kernel, case, variant), "shipped" first. A variant missing from the last timed
// run of its case is dropped. `records` are in the order they were appended.
[[nodiscard]] std::vector<StudioEntry> studio_entries(const std::vector<StudioRecord>& records);
[[nodiscard]] std::string studio_html(const std::vector<StudioEntry>& entries);
}
