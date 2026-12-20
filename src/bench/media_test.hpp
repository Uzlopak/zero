#pragma once
#include "core/test_support.hpp"
#include <functional>
#include <vector>

namespace zero::media_test {
struct Output {
  int code;
  std::string out, err;
};
class TempDir {
public:
  TempDir();
  ~TempDir();
  TempDir(const TempDir&) = delete;
  TempDir& operator=(const TempDir&) = delete;
  std::string path;
};
using Feed = std::function<Status(int, const std::string&)>;
[[nodiscard]] Output run(std::vector<std::string> args, const Feed& feed = {});
void write(const std::string& path, std::string_view contents);
void wav(const std::string& path, uint32_t frames, uint32_t channels = 1);
} // namespace zero::media_test
