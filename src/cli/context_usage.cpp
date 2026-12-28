#include "cli/context_usage.hpp"
#include "text/tokenizer.hpp"

#include <algorithm>
#include <filesystem>
#include <format>
#include <limits>
#include <regex>
#include <string_view>

namespace zero {
namespace {
constexpr size_t bar_cells=40;
constexpr std::string_view filled="\xe2\x96\x88", empty="\xe2\x96\x91";

std::string tokens_text(size_t tokens) {
  return tokens<1000 ? std::to_string(tokens) : std::format("{:.1f}k",double(tokens)/1000);
}
std::string percent_text(size_t tokens, size_t context) {
  if (!context) return {};
  const double percent=100*double(tokens)/double(context);
  return tokens && percent<0.05 ? std::string("<0.1%") : std::format("{:.1f}%",percent);
}
}

std::string context_model_name(std::string_view path) {
  static const std::regex split("-[0-9]{5}-of-[0-9]{5}$");
  return std::regex_replace(std::filesystem::path(path).stem().string(),split,"");
}

Result<ContextMarks> context_marks(const Tokenizer& tokenizer) {
  const auto start=tokenizer.special_id("<|im_start|>");
  if (!start) return failure("tokenizer lacks <|im_start|>");
  const auto role=[&](std::string_view name) -> Result<uint32_t> {
    ZERO_ASSIGN(ids,tokenizer.encode(name));
    if (ids.empty()) return failure("tokenizer cannot encode a role name");
    return uint32_t(ids.front());
  };
  ZERO_ASSIGN(system,role("system"));
  ZERO_ASSIGN(user,role("user"));
  ZERO_ASSIGN(assistant,role("assistant"));
  // A text-only tokenizer has no image rows to find.
  const auto pad=tokenizer.special_id("<|image_pad|>");
  return ContextMarks{uint32_t(*start),system,user,assistant,
                      pad ? uint32_t(*pad) : std::numeric_limits<uint32_t>::max()};
}

ContextUsage count_context(std::span<const uint32_t> tokens, const ContextMarks& marks) {
  ContextUsage usage;
  size_t* turn=&usage.system;
  for (size_t i=0;i<tokens.size();++i) {
    if (tokens[i]==marks.im_start && i+1<tokens.size()) {
      const auto role=tokens[i+1];
      if (role==marks.system) turn=&usage.system;
      else if (role==marks.user) turn=&usage.user;
      else if (role==marks.assistant) turn=&usage.replies;
    }
    ++*(tokens[i]==marks.image_pad ? &usage.images : turn);
  }
  return usage;
}

std::string context_report(const ContextUsage& usage, bool color) {
  struct Part { std::string_view label, shade; size_t tokens; };
  const Part parts[]{{"System prompt","\x1b[33m",usage.system},{"Your messages","\x1b[34m",usage.user},
                     {"Replies","\x1b[32m",usage.replies},{"Images","\x1b[35m",usage.images}};
  const auto paint=[&](std::string_view shade, std::string_view text) {
    return color ? std::string(shade)+std::string(text)+"\x1b[0m" : std::string(text);
  };
  const auto row=[&](std::string_view mark, std::string_view label, size_t tokens) {
    return std::format("  {} {:<16}{:>8}{:>8}\n",mark,label,tokens_text(tokens),percent_text(tokens,usage.context));
  };

  std::string out="Context usage";
  if (!usage.model.empty()) out+="  "+usage.model;
  out+=std::format("\n{} / {} tokens ({})\n",tokens_text(usage.used()),tokens_text(usage.context),
                   percent_text(usage.used(),usage.context));
  std::string bar, rows;
  size_t cells=0;
  for (const auto& part:parts) {
    if (!part.tokens) continue;
    // A part that takes any room keeps a cell while the bar has one left.
    const size_t share=usage.context ? (part.tokens*bar_cells+usage.context/2)/usage.context : 0;
    for (size_t n=std::min(std::max<size_t>(share,1),bar_cells-cells);n;--n,++cells) bar+=paint(part.shade,filled);
    rows+=row(paint(part.shade,filled),part.label,part.tokens);
  }
  for (;cells<bar_cells;++cells) bar+=paint("\x1b[2m",empty);
  const size_t free=usage.context>usage.used() ? usage.context-usage.used() : 0;
  rows+=row(paint("\x1b[2m",empty),"Free space",free);
  out+=bar+std::format("\n\n    {:<16}{:>8}{:>8}\n","Category","Tokens","%")+rows;
  return out;
}
}
