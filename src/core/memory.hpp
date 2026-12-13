#pragma once
#include "core/status.hpp"

namespace zero {
// Bytes of memory that can still be taken. The integrated GPU's memory is the system's: this is MemAvailable plus
// GPUReclaim, freed GPU pages the driver keeps pooled and gives back under pressure.
[[nodiscard]] Result<uint64_t> available_memory();
}
