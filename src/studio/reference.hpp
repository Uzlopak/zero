#pragma once
#include "studio/spec.hpp"
#include <map>
#include <vector>

namespace zero {
using StudioBytes=std::map<std::string,std::vector<char>>;
// One per kernel, in studio/<kernel>/reference/.
[[nodiscard]] Result<std::vector<char>> studio_reference_add(const StudioCase&, const StudioBytes& inputs);
// The bytes case.outputs must hold, in order, computed on the CPU from the filled inputs.
// Bytes past what the kernel should write stay zero, so writing too far is caught.
[[nodiscard]] Result<std::vector<char>> studio_reference(const StudioCase&, const StudioBytes& inputs);
}
