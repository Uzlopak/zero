#pragma once
#include "core/status.hpp"

#include <cstdint>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

namespace zero::cli {
struct ConnectTarget {
  std::string url;      // server root, without /v1
  std::string key;      // empty when the server needs no API key
  std::string model;    // the model ID the server reports
  uint32_t context = 32768;  // zero serve's default
  bool vision = false;
};

struct RenderedFile {
  std::string path;     // may start with ~/
  std::string kind;     // json | toml | yaml | text
  bool merge = false;   // json only: merge into an existing file
  std::string text;
};

enum class AppKind { opencode, codex, claude_code, cline, omp, pi, hermes, openclaw };

struct Harness {
  AppKind kind;
  std::string_view id, title, speaks, tested, status;
  std::string_view wire; // chat | responses | messages
  std::string_view run, install;
  std::vector<std::string_view> aliases;
};

// The server root from an origin or /v1 URL, without a trailing /v1 or slash.
[[nodiscard]] Result<std::string> server_root(std::string_view url);
std::string base_url(const ConnectTarget& target);
const std::vector<Harness>& harnesses();
const Harness* find_harness(std::string_view name);
std::vector<RenderedFile> render_files(const Harness& harness, const ConnectTarget& target);
std::vector<std::pair<std::string, std::string>> render_env(const Harness& harness, const ConnectTarget& target);
std::vector<std::string> render_limits(const Harness& harness, const ConnectTarget& target);
std::string mask_key(std::string_view text, std::string_view key);
std::string expand_path(std::string_view path, std::string_view home);
}
