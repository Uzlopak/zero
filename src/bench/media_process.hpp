#pragma once
#include "core/status.hpp"
#include <map>
#include <vector>

namespace zero::media {
struct Output {
  int code;
  std::string out, err;
};
[[nodiscard]] Result<Output> run(const std::vector<std::string>& args,
                                 const std::map<std::string, std::string>& env = {});
} // namespace zero::media
