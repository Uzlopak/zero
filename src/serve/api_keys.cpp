#include "serve/api_keys.hpp"

#include <algorithm>
#include <fstream>

namespace zero::serve {
Result<std::vector<std::string>> read_api_keys(const std::string& path) {
  std::ifstream input(path);
  if (!input) return failure("cannot open API key file",ErrorCode::io);
  std::vector<std::string> keys;
  for (std::string line;std::getline(input,line);) {
    if (line.ends_with('\r')) line.pop_back();
    if (line.empty() || line.starts_with('#')) continue;
    if (std::ranges::any_of(line,[](char c){return c<33 || c>126;}))
      return failure("API keys must contain only printable ASCII without spaces");
    keys.push_back(std::move(line));
  }
  if (input.bad()) return failure("cannot read API key file",ErrorCode::io);
  if (keys.empty()) return failure("API key file contains no keys");
  return keys;
}
}
