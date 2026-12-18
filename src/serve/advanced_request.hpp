#pragma once
#include "core/filters.hpp"
#include <simdjson.h>

namespace zero::serve {
[[nodiscard]] Status parse_advanced(simdjson::dom::element,SamplingFilters&);
}
