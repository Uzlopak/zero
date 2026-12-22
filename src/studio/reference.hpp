#pragma once
#include "studio/spec.hpp"
#include <map>
#include <vector>

namespace zero {
using StudioBytes=std::map<std::string,std::vector<char>>;
// Floats within `tolerance` * expected + `absolute`; an expected zero, and both allowances 0, ask equal bits.
[[nodiscard]] bool studio_matches(const std::vector<char>& got, const std::vector<char>& want, float tolerance, float absolute=0);
// Largest difference of any element of type `as` (StudioBuffer::as): relative to the expected value where
// that exceeds 1, else absolute.
[[nodiscard]] double studio_error(const std::vector<char>& got, const std::vector<char>& want, std::string_view as={});
// The same over the outputs of a case laid end to end, each read as its own type.
[[nodiscard]] double studio_case_error(const StudioCase&, const std::vector<char>& got, const std::vector<char>& want);
// The bytes case.outputs must hold, in order, computed on the CPU from the filled inputs.
// Bytes past what the kernel should write stay zero, so writing too far is caught.
[[nodiscard]] Result<std::vector<char>> studio_reference(const StudioCase&, const StudioBytes& inputs);
}
