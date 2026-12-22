#include "studio/reference.hpp"

namespace zero {
Result<std::vector<char>> studio_reference(const StudioCase& spec, const StudioBytes& inputs) {
  if (spec.reference=="add") return studio_reference_add(spec,inputs);
  return failure("studio: no reference named "+spec.reference);
}
}
