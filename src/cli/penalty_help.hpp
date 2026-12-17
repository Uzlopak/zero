#pragma once

namespace zero {
inline constexpr char penalty_help[] =
    "        --repeat-penalty R     positive factor for seen tokens (default 1, above 1 discourages repeats)\n"
    "        --repeat-last-n N      input tokens to count, including the prompt (default 64, -1 all, 0 disables penalties)\n"
    "        --presence-penalty P   subtract once per seen token ID (default 0, range -2 to 2)\n"
    "        --frequency-penalty F  subtract per occurrence (default 0, range -2 to 2)\n";
}
