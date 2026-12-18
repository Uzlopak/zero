#include "cli/schema.hpp"
#include "core/test_support.hpp"

#include <filesystem>
#include <fstream>
#include <unistd.h>

int main() {
  using namespace zero;
  std::error_code error;
  const auto dir = std::filesystem::temp_directory_path(error)/("zero-cli-schema-"+std::to_string(getpid()));
  test_require(!error && std::filesystem::create_directory(dir,error),"create schema fixture directory");
  const auto path=(dir/"reply.json").string();
  test_require(!test_value(load_cli_schema("")).program,"no schema by default");
  const auto missing=load_cli_schema(path);
  test_require(!missing && missing.error().code==ErrorCode::io,"missing schema file");
  const auto write=[&](std::string_view text) {
    std::ofstream file(path);
    test_require(bool(file<<text<<std::flush),"write schema fixture");
  };
  for (const auto* invalid:{"","{",R"({"type":"string","format":"email"})",R"({"$ref":"https://example.invalid/x"})"}) {
    write(invalid);
    const auto status=load_cli_schema(path);
    test_require(!status && status.error().message.contains(path),"reject invalid and unsupported files with the path");
  }
  write(R"({"type":"object","properties":{"answer":{"enum":["yes","no"]}},"required":["answer"],"additionalProperties":false})");
  const auto loaded=test_value(load_cli_schema(path));
  test_require(loaded.program && loaded.program->valid(),"compiled GPU byte grammar");
  test_ok(loaded.validate(R"({"answer":"yes"})"));
  test_require(!loaded.validate(R"({"answer":")") && !loaded.validate(R"({"answer":"maybe"})"),
               "only complete, schema-valid answers may be emitted");
  std::filesystem::remove_all(dir,error);
  test_require(!error,"remove schema fixture directory");
}
