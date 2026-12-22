#include "serve/panel_text.hpp"

#include <algorithm>
#include <array>
#include <cmath>

namespace zero::serve {
namespace {
constexpr std::array<std::string_view, 15> codes{"", "2", "1", "31", "32", "33", "34", "35", "36",
    "38;5;238", "38;5;24", "38;5;31", "38;5;39", "38;5;123", "1;93"};
constexpr Ink frame_ink = Ink::dim;
// Bytes of the UTF-8 character that starts with `lead`.
size_t length(unsigned char lead) { return lead < 0x80 ? 1 : lead < 0xe0 ? 2 : lead < 0xf0 ? 3 : 4; }
}

Row& Row::add(std::string_view text, Ink ink) {
  size_t bytes = 0, columns = 0;
  while (bytes < text.size() && width_ + columns < room_) {
    bytes += length(static_cast<unsigned char>(text[bytes]));
    ++columns;
  }
  if (!bytes) return *this;
  const bool styled = color_ && ink != Ink::plain;
  if (styled) text_.append("\x1b[").append(codes[size_t(ink)]).append("m");
  text_.append(text.substr(0, bytes));
  if (styled) text_.append("\x1b[0m");
  width_ += columns;
  return *this;
}

Row& Row::to(size_t column) {
  if (column > width_) add(std::string(column - width_, ' '));
  return *this;
}

Row& Row::repeat(std::string_view glyph, size_t count, Ink ink) {
  std::string text;
  for (size_t i = 0; i < count; ++i) text += glyph;
  return add(text, ink);
}

Row& Row::bar(double share, size_t cells, Ink ink) {
  const auto filled = size_t(std::lround(std::clamp(share, 0.0, 1.0) * double(cells)));
  repeat("█", filled, ink);
  return repeat("░", cells - filled, Ink::dim);
}

Row& Row::spark(const std::deque<double>& values, size_t cells, Ink ink, size_t line, size_t lines, double scale, size_t mark) {
  constexpr std::array<std::string_view, 8> blocks{"▁", "▂", "▃", "▄", "▅", "▆", "▇", "█"};
  const size_t shown = std::min(cells, values.size());
  double top = scale;
  if (!(top > 0))
    for (size_t i = values.size() - shown; i < values.size(); ++i)
      if (std::isfinite(values[i])) top = std::max(top, values[i]);
  const size_t blank = cells - shown;
  std::string text;
  // The pointer's column is drawn in its own colour, with a rule where there is nothing.
  const auto put = [&](size_t column, std::string_view glyph) {
    if (column != mark) {
      text += glyph;
      return;
    }
    add(text, ink);
    text.clear();
    add(glyph == " " ? "│" : glyph, Ink::cursor);
  };
  for (size_t column = 0; column < blank; ++column) put(column, " ");
  // Heights are in eighths of a row; zero still shows on the bottom one.
  const size_t below = (lines - 1 - line) * 8;
  for (size_t i = values.size() - shown; i < values.size(); ++i) {
    const size_t column = blank + i - (values.size() - shown);
    if (!std::isfinite(values[i])) {
      put(column, " ");
      continue;
    }
    const size_t height = 1 + (top > 0 ? size_t(std::lround(std::clamp(values[i] / top, 0.0, 1.0) * double(lines * 8 - 1))) : 0);
    put(column, height <= below ? std::string_view(" ") : blocks[std::min<size_t>(height - below, 8) - 1]);
  }
  return add(text, ink);
}

Row& Row::spot(Spot::Kind kind, size_t x, size_t width, size_t index, size_t step) {
  spots_.push_back({kind, x, width, 0, index, step});
  return *this;
}

namespace {
std::string edge(std::string_view left, std::string_view title, std::string_view note, std::string_view right,
                 size_t width, bool color, Ink title_ink) {
  const size_t end = width ? width - 1 : 0;
  Row row(end, color);
  row.add(left, frame_ink).add("─", frame_ink);
  if (!title.empty()) row.add(" ").add(title, title_ink).add(" ");
  Row tail(width, false);
  if (!note.empty()) tail.add(" ").add(note).add(" ─");
  if (!note.empty() && row.width() + tail.width() <= end) {
    row.repeat("─", end - tail.width() - row.width(), frame_ink);
    row.add(" ").add(note, Ink::dim).add(" ─", frame_ink);
  } else row.repeat("─", end - row.width(), frame_ink);
  Row corner(1, color);
  return row.text() + corner.add(right, frame_ink).text();
}
}

std::string frame_top(std::string_view title, std::string_view right, size_t width, bool color) {
  return edge("╭", title, right, "╮", width, color, Ink::bold);
}
std::string frame_divider(std::string_view title, size_t width, bool color) {
  return edge("├", title, "", "┤", width, color, Ink::cyan);
}
std::string frame_bottom(std::string_view title, size_t width, bool color) {
  return edge("╰", title, "", "╯", width, color, Ink::dim);
}

std::string frame_row(const Row& row, size_t width, bool color) {
  Row left(2, color), right(2, color);
  const size_t inner = width > 4 ? width - 4 : 0;
  return left.add("│", frame_ink).add(" ").text() + row.text() +
         std::string(inner > row.width() ? inner - row.width() : 0, ' ') + right.add(" ").add("│", frame_ink).text();
}
}
