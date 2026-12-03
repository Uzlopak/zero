#pragma once
#include "status.hpp"

namespace zero {
[[nodiscard]] Result<std::string> jinja_strftime_now(std::string_view format);
}
