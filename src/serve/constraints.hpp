#pragma once
#include "serve/request.hpp"

namespace zero::serve {
[[nodiscard]] Status prepare_constraints(std::string_view body, ApiRequest&, const RequestDefaults&);
}
