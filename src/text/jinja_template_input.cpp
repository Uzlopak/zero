#include "text/jinja_template_input.hpp"
#include "text/jinja_template_time.hpp"
#include "text/tokenizer.hpp"

#include <algorithm>
#include <deque>
#include <simdjson.h>

namespace zero {
namespace {
using Sink = void (*)(void*, const char*, size_t);
extern "C" uint8_t zero_jinja_render_request(const JinjaEnvironment*, const JinjaNode*, size_t, bool,
    bool, const uint64_t*, size_t, Sink, void (*)(void*, size_t, size_t), void (*)(void*, const uint64_t*, size_t), void*);
[[nodiscard]] Result<JinjaRender> render(const JinjaEnvironment* env, std::span<const JinjaNode> nodes, bool masked,
                                        const std::vector<uint64_t>* path = nullptr) {
  JinjaRender output;
  const auto receive = [](void* out, const char* text, size_t size) {
    static_cast<JinjaRender*>(out)->text.assign(text, size);
  };
  const auto span = [](void* out, size_t start, size_t end) {
    static_cast<JinjaRender*>(out)->spans.emplace_back(start, end);
  };
  const auto choices = [](void* out, const uint64_t* values, size_t size) {
    static_cast<JinjaRender*>(out)->decisions.assign(values, values + size);
  };
  if (const auto code = zero_jinja_render_request(env, nodes.data(), nodes.size(), masked, path != nullptr,
          path ? path->data() : nullptr, path ? path->size() : 0, receive, span, choices, &output)) {
    const bool rejected = code == 2;
    return failure("GGUF chat template: " + output.text, rejected ? ErrorCode::invalid_argument : ErrorCode::validation);
  }
  return output;
}
struct Marker {
  std::string text;
  std::string original;
};
struct Markers {
  std::string prefix;
  std::deque<std::string> storage;
  std::vector<Marker> entries;
  const std::string& add(std::string_view value) {
    for (const auto& entry : entries) if (entry.original == value) return entry.text;
    entries.push_back({prefix + std::to_string(entries.size()) + "_", std::string(value)});
    return entries.back().text;
  }
  void assign(JinjaNode& node, std::string value) {
    const auto& owned = storage.emplace_back(std::move(value));
    node.text = owned.data();
    node.size = owned.size();
  }
};
std::string prefix(std::span<const JinjaNode> nodes, std::string_view output, std::string name) {
  while (output.contains(name) || std::ranges::any_of(nodes, [&](const auto& n) {
    return n.kind == '"' && std::string_view(n.text, n.size).contains(name);
  })) name += '_';
  return name;
}

// Jinja strings are Unicode. Preserve malformed bytes in the interactive byte API
// separately; valid UTF-8 and embedded NUL always reach Jinja verbatim.
void encode_invalid(std::vector<JinjaNode>& nodes, Markers& markers) {
  for (auto& node : nodes) {
    if (node.kind != '"') continue;
    std::string_view value(node.text, node.size);
    if (simdjson::validate_utf8(value)) continue;
    std::string encoded;
    while (!value.empty()) {
      const auto lead = static_cast<uint8_t>(value.front());
      size_t width = lead < 0x80 ? 1 : lead < 0xe0 ? 2 : lead < 0xf0 ? 3 : 4;
      if (width > value.size() || !simdjson::validate_utf8(value.substr(0, width))) {
        encoded += markers.add(value.substr(0, 1));
        width = 1;
      } else encoded += value.substr(0, width);
      value.remove_prefix(width);
    }
    markers.assign(node, std::move(encoded));
  }
}

struct Occurrence { size_t start, end; std::string_view spelling; bool input; };
std::vector<Occurrence> occurrences(std::string_view text, const Tokenizer& tokenizer, const Markers& markers) {
  std::vector<Occurrence> result;
  std::string restored;
  std::vector<std::pair<size_t, size_t>> literals;
  if (!markers.entries.empty()) {
    while (!text.empty()) {
      const auto next = text.find(markers.prefix);
      restored.append(text.substr(0, next));
      if (next == text.npos) break;
      text.remove_prefix(next);
      const auto it = std::ranges::find_if(markers.entries, [&](const auto& m) { return text.starts_with(m.text); });
      if (it == markers.entries.end()) {
        restored += text.front();
        text.remove_prefix(1);
        continue;
      }
      const auto start = restored.size();
      restored += it->original;
      literals.emplace_back(start, restored.size());
      text.remove_prefix(it->text.size());
    }
    text = restored;
  }
  size_t literal = 0;
  for (size_t pos = 0; pos < text.size();) {
    const auto token = tokenizer.match_special(text.substr(pos));
    if (token.empty()) { ++pos; continue; }
    const auto end = pos + token.size();
    while (literal < literals.size() && literals[literal].second <= pos) ++literal;
    result.push_back({pos, end, token, literal < literals.size() && literals[literal].first < end});
    pos = end;
  }
  return result;
}
}

Status render_jinja_input(const JinjaEnvironment* env, const Tokenizer& tokenizer,
                          std::span<const JinjaNode> input, ChatRequest& result) {
  const JinjaRenderClock clock;
  std::vector<JinjaNode> nodes(input.begin(), input.end());
  Markers binary{prefix(nodes, {}, "ZJINJA_"), {}, {}};
  encode_invalid(nodes, binary);
  ZERO_ASSIGN(canonical, render(env, nodes, result.assistant_masks.has_value()));
  if (!binary.entries.empty()) {
    // Include the emitted template literals when choosing a byte placeholder.
    // They were not known when the first UTF-8 context was prepared.
    binary = {prefix(input, canonical.text, binary.prefix), {}, {}};
    nodes.assign(input.begin(), input.end());
    encode_invalid(nodes, binary);
    ZERO_ASSIGN(second, render(env, nodes, result.assistant_masks.has_value()));
    canonical = std::move(second);
  }
  for (const auto& m : binary.entries) {
    size_t pos = 0;
    while ((pos = canonical.text.find(m.text, pos)) != std::string::npos) {
      canonical.text.replace(pos, m.text.size(), m.original);
      pos += m.original.size();
    }
  }

  // Replay only for provenance. A suffix of one value can become a complete
  // special spelling at the next output boundary. Canonical bytes and generation
  // offsets always come from the first render.
  const auto original = occurrences(canonical.text, tokenizer, {});
  if (original.empty()) return tokenize_jinja(tokenizer, canonical, result);
  std::array<bool, 128> boundary{};
  for (const auto& token : original) {
    for (auto c : {token.spelling.front(), token.spelling.back()})
      if (static_cast<uint8_t>(c) < boundary.size()) boundary[static_cast<uint8_t>(c)] = true;
  }
  // Punctuation markers survive case-changing filters and JSON string quoting.
  Markers markers{prefix(nodes, canonical.text, "~!~"), {}, {}};
  for (auto& node : nodes) {
    if (node.kind != '"') continue;
    const std::string_view value(node.text, node.size);
    if (node.number && !value.empty() && std::ranges::any_of(original, [&](const auto& token) {
          return token.spelling.size() > value.size() && token.spelling.contains(value);
        })) {
      markers.assign(node, markers.add(value));
      continue;
    }
    std::string changed;
    size_t last = 0;
    for (size_t pos = 0; pos < value.size();) {
      const auto byte = static_cast<uint8_t>(value[pos]);
      const auto word = byte < boundary.size() && boundary[byte] ? value.substr(pos, 1)
                                                                 : tokenizer.match_special(value.substr(pos), true);
      if (word.empty()) { ++pos; continue; }
      changed.append(value.substr(last, pos - last));
      changed += markers.add(word);
      pos += word.size();
      last = pos;
    }
    if (last) {
      changed += value.substr(last);
      markers.assign(node, std::move(changed));
    }
  }
  if (!markers.entries.empty()) {
    ZERO_ASSIGN(trace, render(env, nodes, false, &canonical.decisions));
    const auto traced = occurrences(trace.text, tokenizer, markers);
    if (!std::ranges::equal(original, traced, {}, &Occurrence::spelling, &Occurrence::spelling))
      return failure("template changed its special-token sequence during literal provenance tracing");
    for (size_t i = 0; i < original.size(); ++i)
      if (traced[i].input) canonical.literals.emplace_back(original[i].start, original[i].end);
  }
  return tokenize_jinja(tokenizer, canonical, result);
}
}
