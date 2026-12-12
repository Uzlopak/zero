#pragma once
#include "core/status.hpp"
#include <simdjson.h>

namespace zero {
[[nodiscard]] Status validate_jinja_arguments(simdjson::dom::element arguments);
}
