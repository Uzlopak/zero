#pragma once
// The settings the menu offers for `zero serve`, their saved form and the command they make.
#include "core/status.hpp"

#include <array>
#include <string>
#include <string_view>
#include <vector>

namespace zero {
// In the order of the menu rows.
enum class LaunchKey { model, mmproj, think, draft, drafts, engram, context, parallel, kv, experts, cache, ramsize, disksize, port };
inline constexpr size_t launch_keys=size_t(LaunchKey::port)+1;

struct LaunchPaths {
  std::string model_dir, dflash2_dir, store;  // store: holds the prompt cache on disk
  std::string image_dir{};                  // the Qwen-Image files
};

class LaunchSettings {
 public:
  // `tables`: the engram tables to offer, at least one; the first is the default.
  [[nodiscard]] static Result<LaunchSettings> create(std::vector<std::string> tables);
  [[nodiscard]] std::string_view value(LaunchKey key) const { return choices_[size_t(key)][chosen_[size_t(key)]]; }
  // The next or previous choice, around the ends.
  void step(LaunchKey,int direction);
  [[nodiscard]] bool image() const { return value(LaunchKey::model)=="qwen-image"; }
  // Chat and pictures from one server.
  [[nodiscard]] bool both() const { return value(LaunchKey::model)=="qwen4 + qwen-image"; }
  // Qwen-Image takes only a port. Only the size of the chosen prompt cache has a row; without a cache it stays, disabled.
  [[nodiscard]] std::vector<LaunchKey> shown() const;
  [[nodiscard]] bool disabled(LaunchKey key) const {
    if (key==LaunchKey::drafts) return value(LaunchKey::draft)=="off" || value(LaunchKey::draft)=="ngram";
    return key==LaunchKey::ramsize && value(LaunchKey::cache)=="none";
  }
  // `key=value` lines. Unknown keys and values are ignored.
  void load(std::string_view text);
  [[nodiscard]] std::string save() const;
  // The model, drafting, cache and placement flags, as the Qwen4 command-line parser takes them.
  [[nodiscard]] std::vector<std::string> model_arguments(const LaunchPaths&) const;
  // Everything after `zero serve`.
  [[nodiscard]] std::vector<std::string> arguments(const LaunchPaths&) const;

 private:
  [[nodiscard]] bool choose(LaunchKey,std::string_view);
  // Image input works only without drafting or with MTP; the row changed last wins. The MTP block drafts at most 3.
  void reconcile(LaunchKey changed);
  [[nodiscard]] bool mtp() const { return value(LaunchKey::draft)=="mtp" || value(LaunchKey::draft)=="ngram+mtp"; }
  std::array<std::vector<std::string>,launch_keys> choices_;
  std::array<size_t,launch_keys> chosen_{};
};
}
