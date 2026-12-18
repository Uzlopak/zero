#pragma once
#include "core/status.hpp"

namespace zero {
// The model and engram descriptors correspond to the mappings used by the
// runner. A renamed replacement must never be mistaken for either mapping.
[[nodiscard]] Result<uint64_t> checkpoint_source_identity(int model,int engram,const std::string& dflash2);
}
