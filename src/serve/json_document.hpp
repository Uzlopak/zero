#pragma once
#include "core/status.hpp"
#include <memory>
#include <optional>

namespace zero::serve {
struct JsonTree;
struct FreeJsonTree { void operator()(JsonTree*) const noexcept; };
// Request-time schema extraction preserves decimal spellings and rejects duplicate members.
class JsonDocument {
 public:
  [[nodiscard]] static Result<JsonDocument> parse(std::string_view);
  [[nodiscard]] Result<std::optional<std::string>> member(std::string_view pointer) const;
 private:
  explicit JsonDocument(JsonTree* tree) : tree_(tree, FreeJsonTree{}) {}
  std::shared_ptr<JsonTree> tree_;
};
}
