#pragma once
// What the keys do to the view.
#include "serve/overview.hpp"

#include <span>
#include <string_view>

namespace zero::serve {
// Consumes the bytes typed at the terminal, mouse reports included, and leaves an unfinished escape
// sequence for the next read. `spots` is what the last frame offered to the mouse. True if the view changed.
[[nodiscard]] bool apply_keys(View&, std::string& bytes, const Overview&, const History&, std::span<const Spot> spots = {});
}
