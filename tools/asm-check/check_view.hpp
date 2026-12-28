#pragma once
#include "check_finding.hpp"
#include <span>
#include <vector>

namespace zero {
// The backgrounds of a finding's line, of its second line, and the dimming of a marked one.
inline constexpr std::string_view kViewError="\x1b[41;97m", kViewWarning="\x1b[43;30m", kViewSpeed="\x1b[45;97m",
    kViewReport="\x1b[44;97m", kViewOther="\x1b[100;97m", kViewMarked="\x1b[2m";
struct ViewFile { std::string path; std::vector<std::string> lines; std::vector<Finding> findings; };
// Which finding of which file is current, the first line shown (from 0), and a note that replaces the message.
struct ViewState { size_t file=0, finding=0, top=0; std::string status; };
enum class ViewKey { next, previous, file, up, down, edit, quit, other };

// Scrolls so that the current finding is on the screen.
void view_jump(const ViewFile& file, ViewState& state, size_t rows);
[[nodiscard]] ViewState view_key(std::span<const ViewFile> files, ViewState state, ViewKey key, size_t rows);
// The screen, one string a row, `rows` of them or fewer.
[[nodiscard]] std::vector<std::string> render_view(std::span<const ViewFile> files, const ViewState& state, size_t rows, size_t cols);
}
