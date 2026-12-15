#pragma once
#include "core/status.hpp"
#include <string>
#include <vector>

namespace zero::serve {
struct SchemaExample { std::string json; bool valid=false, generated=false; };
struct SchemaCase {
  std::string name, schema, compilation;
  std::vector<SchemaExample> examples;
};
[[nodiscard]] Result<std::vector<SchemaCase>> load_schema_cases(const std::string& path);
}
