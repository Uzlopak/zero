#pragma once
// What fills the chat context, part by part: the /context command.
#include "core/status.hpp"

#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <string_view>

namespace zero {
class Tokenizer;

// The token ids that frame a turn and mark an image's rows. A role id is the first token of its name.
struct ContextMarks { uint32_t im_start, system, user, assistant, image_pad; };

struct ContextUsage {
  size_t system=0, user=0, replies=0, images=0, context=0;
  std::string model{};
  size_t used() const { return system+user+replies+images; }
};

[[nodiscard]] Result<ContextMarks> context_marks(const Tokenizer&);
// A turn and its frame belong to the role named after <|im_start|>; image rows are counted apart.
ContextUsage count_context(std::span<const uint32_t> tokens, const ContextMarks&);
// The heading, one bar over the whole context and a row per part, the free space last.
std::string context_report(const ContextUsage&, bool color);
// The model file's name without its directory, extension and split number.
std::string context_model_name(std::string_view path);
}
