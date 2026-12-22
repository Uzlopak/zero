#pragma once
// Styled terminal text that knows its on-screen width, for the framed overview panel.
#include <cstdint>
#include <deque>
#include <string>
#include <string_view>
#include <vector>

namespace zero::serve {
// heat0 to heat4 run from unused to most used, in 256-colour blues.
enum class Ink { plain, dim, bold, red, green, yellow, blue, magenta, cyan, heat0, heat1, heat2, heat3, heat4, cursor };

// A stretch of the screen that the mouse can point at.
struct Spot {
  enum class Kind { tab, moment, expert, cached };
  Kind kind = Kind::tab;
  size_t x = 0, width = 0, y = 0;
  size_t index = 0;  // the tab, or the layer
  size_t step = 1;   // screen columns per thing pointed at
};

// One row of single-column characters. Text beyond the room is cut at a character boundary.
class Row {
 public:
  Row(size_t room, bool color) : room_(room), color_(color) {}
  Row& add(std::string_view text, Ink ink = Ink::plain);
  // Fills with spaces up to `column`, so that what follows lines up.
  Row& to(size_t column);
  Row& repeat(std::string_view glyph, size_t count, Ink ink = Ink::plain);
  // A meter of `cells`, `share` of it from 0 to 1 filled.
  Row& bar(double share, size_t cells, Ink ink);
  // One column per value, scaled to the largest; the newest `cells` of them, newest at the right. `scale` is the
  // full height, the largest value if 0. NaN leaves a gap. A chart
  // `lines` rows high is drawn one `line` at a time, from the top.
  Row& spark(const std::deque<double>& values, size_t cells, Ink ink, size_t line = 0, size_t lines = 1, double scale = 0,
             size_t mark = SIZE_MAX);  // `mark`: the column under the pointer
  // Makes the columns from `x` on answer to the mouse.
  Row& spot(Spot::Kind kind, size_t x, size_t width, size_t index = 0, size_t step = 1);
  const std::vector<Spot>& spots() const { return spots_; }
  size_t width() const { return width_; }
  const std::string& text() const { return text_; }

 private:
  size_t room_, width_ = 0;
  bool color_;
  std::string text_;
  std::vector<Spot> spots_;
};

// The rows of a rounded frame `width` columns wide. Fill the content rows with room `width - 4`.
[[nodiscard]] std::string frame_top(std::string_view title, std::string_view right, size_t width, bool color);
[[nodiscard]] std::string frame_divider(std::string_view title, size_t width, bool color);
[[nodiscard]] std::string frame_row(const Row& row, size_t width, bool color);
[[nodiscard]] std::string frame_bottom(std::string_view title, size_t width, bool color);
}
