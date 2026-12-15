#pragma once
#include "core/status.hpp"

namespace zero {
// A view bounded by the ELF section table, never by YAML-looking bytes elsewhere.
[[nodiscard]] Result<std::string_view> zebin_ze_info(std::string_view binary);
}
