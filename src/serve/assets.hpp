#pragma once
#include <span>
#include <string_view>

namespace zero::serve {
struct Asset {
  std::string_view path, gzip, digest;
  size_t size;
};
std::span<const Asset> embedded_assets();
}
