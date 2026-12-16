#pragma once
#include "serve/request.hpp"

#include <mutex>

namespace zero::serve {
// A single immutable catalog per server. Retain only tool definitions and
// compiled constraints, never the caller's messages or generation state.
class ToolConstraintCache {
 public:
  [[nodiscard]] bool restore(ApiRequest&,bool force) const;
  void remember(const ApiRequest&,bool force);
 private:
  struct Entry {
    std::string tools, format, followup;
    bool thinking, force;
    ToolSchemas schemas;
    ToolValidators validators;
    std::shared_ptr<const ByteGrammar> grammar;
    std::optional<JsonSchema> response;
  };
  mutable std::mutex mutex_;
  std::shared_ptr<const Entry> entry_;
};

[[nodiscard]] Status prepare_constraints(std::string_view body, ApiRequest&, const RequestDefaults&);
}
