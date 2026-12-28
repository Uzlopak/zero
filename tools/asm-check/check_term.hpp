#pragma once
#include "check_view.hpp"
#include "core/status.hpp"
#include <functional>

namespace zero {
// The key that one read from a raw terminal stands for.
[[nodiscard]] ViewKey term_key(std::string_view bytes);
// `$EDITOR +line path` as arguments, without a shell; empty when EDITOR is.
[[nodiscard]] std::vector<std::string> editor_command(std::string_view editor, size_t line, const std::string& path);
[[nodiscard]] bool term_available();
// Reads and checks a file again after the editor has closed.
using ViewReload=std::function<Result<ViewFile>(const std::string& path)>;
// Shows the files on the terminal until `q`.
[[nodiscard]] Status run_viewer(std::vector<ViewFile> files, const ViewReload& reload);
}
