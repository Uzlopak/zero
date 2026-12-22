#pragma once
#include "studio/run.hpp"

namespace zero {
// The table on stdout: output verdicts, then times and counters where measured.
void print_studio_results(const std::vector<StudioResult>&);
// Appends one JSON line per result; creates the file's folder.
[[nodiscard]] Status append_studio_results(const std::string& path, const std::string& case_name,
                                           const std::string& label, const std::vector<StudioResult>&);
}
