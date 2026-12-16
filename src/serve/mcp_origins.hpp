#pragma once
#include "core/status.hpp"
#include <string>
#include <string_view>

namespace zero::serve {
// Only validated origins can be appended to the chat document's connect-src.
class McpOrigins {
 public:
  [[nodiscard]] Status add(std::string_view origin);
  std::string_view sources() const { return sources_; }
 private:
  std::string sources_;
};
}
